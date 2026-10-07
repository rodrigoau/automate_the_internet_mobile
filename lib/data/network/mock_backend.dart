import 'dart:math';

import 'package:flutter/foundation.dart';

import 'api_models.dart';

/// In-memory fake server. Every request waits a simulated network latency and
/// returns a JSON response with a real-looking status code, so the app can be
/// used fully offline while still exercising loading, error and retry states.
///
/// Test accounts (password `Test1234!`):
/// - `tester@automation.com`  -> logs in normally
/// - `locked@automation.com`  -> 423 account locked
/// - `slow@automation.com`    -> logs in after an extra 5 seconds
/// - `mfa@automation.com`     -> requires the OTP `123456`
class MockBackend extends ChangeNotifier {
  MockBackend({Random? random}) : _random = random ?? Random();

  static const otpCode = '123456';
  static const defaultPassword = 'Test1234!';

  final Random _random;
  final List<ApiLogEntry> _log = [];

  int _baseLatencyMs = 1200;
  bool _randomLatency = false;
  bool _forceServerError = false;
  bool _offline = false;

  final Map<String, _Account> _accounts = {
    'tester@automation.com': _Account('Standard Tester', defaultPassword),
    'locked@automation.com': _Account(
      'Locked User',
      defaultPassword,
      locked: true,
    ),
    'slow@automation.com': _Account(
      'Slow User',
      defaultPassword,
      extraDelay: const Duration(seconds: 5),
    ),
    'mfa@automation.com': _Account('MFA User', defaultPassword, mfa: true),
  };

  final Map<String, Map<String, dynamic>> _pendingPayments = {};

  List<ApiLogEntry> get log => List.unmodifiable(_log.reversed);

  int get baseLatencyMs => _baseLatencyMs;
  set baseLatencyMs(int value) => _update(() => _baseLatencyMs = value);

  bool get randomLatency => _randomLatency;
  set randomLatency(bool value) => _update(() => _randomLatency = value);

  bool get forceServerError => _forceServerError;
  set forceServerError(bool value) => _update(() => _forceServerError = value);

  bool get offline => _offline;
  set offline(bool value) => _update(() => _offline = value);

  void clearLog() => _update(_log.clear);

  void _update(VoidCallback change) {
    change();
    notifyListeners();
  }

  Future<ApiResponse> send(ApiRequest request) async {
    final stopwatch = Stopwatch()..start();
    final latency = _randomLatency
        ? Duration(milliseconds: 500 + _random.nextInt(4500))
        : Duration(milliseconds: _baseLatencyMs);
    await Future<void>.delayed(latency);

    final ApiResponse response;
    if (_offline) {
      response = const ApiResponse(0, {'error': 'No internet connection'});
    } else if (_forceServerError) {
      response = const ApiResponse(500, {
        'error': 'Something went wrong on our side. Please try again.',
      });
    } else {
      response = await _route(request);
    }

    final timed = response.withLatency(stopwatch.elapsed);
    _log.add(
      ApiLogEntry(request: request, response: timed, timestamp: DateTime.now()),
    );
    notifyListeners();
    return timed;
  }

  Future<ApiResponse> _route(ApiRequest request) async {
    final segments = request.path
        .split('/')
        .where((s) => s.isNotEmpty)
        .toList();
    final body = request.body ?? const <String, dynamic>{};

    return switch ((request.method, segments)) {
      (HttpMethod.post, ['auth', 'login']) => await _login(body),
      (HttpMethod.post, ['auth', 'signup']) => _signup(body),
      (HttpMethod.post, ['auth', 'forgot-password']) => _forgotPassword(body),
      (HttpMethod.post, ['auth', 'verify-otp']) => _verifyOtp(body),
      (HttpMethod.post, ['auth', 'reset-password']) => _resetPassword(body),
      (HttpMethod.get, ['users']) => _users(request.query),
      (HttpMethod.get, ['users', final id]) => _user(id),
      (HttpMethod.delete, ['users', final id]) => _deleteUser(id),
      (HttpMethod.get, ['products']) => _products(),
      (HttpMethod.post, ['payments']) => await _createPayment(body),
      (HttpMethod.post, ['payments', final id, 'confirm']) =>
        await _confirmPayment(id, body),
      (HttpMethod.post, ['echo']) => ApiResponse(200, {'echo': body}),
      (HttpMethod.get, ['status', final code]) => _status(code),
      (HttpMethod.get, ['delay', final seconds]) => await _delay(seconds),
      _ => ApiResponse(404, {'error': 'Route ${request.url} not found'}),
    };
  }

  // ---------------------------------------------------------------- auth

  Future<ApiResponse> _login(Map<String, dynamic> body) async {
    final email = (body['email'] as String? ?? '').trim().toLowerCase();
    final password = body['password'] as String? ?? '';
    if (email.isEmpty || password.isEmpty) {
      return const ApiResponse(400, {
        'error': 'Email and password are required',
      });
    }
    final account = _accounts[email];
    if (account == null || account.password != password) {
      return const ApiResponse(401, {'error': 'Invalid email or password'});
    }
    if (account.locked) {
      return const ApiResponse(423, {
        'error': 'This account has been locked. Contact support.',
      });
    }
    if (account.extraDelay != null) {
      await Future<void>.delayed(account.extraDelay!);
    }
    if (account.mfa) {
      return ApiResponse(200, {
        'mfaRequired': true,
        'email': email,
        'hint': 'Use code $otpCode',
      });
    }
    return ApiResponse(200, _session(email, account));
  }

  ApiResponse _signup(Map<String, dynamic> body) {
    final name = (body['name'] as String? ?? '').trim();
    final email = (body['email'] as String? ?? '').trim().toLowerCase();
    final password = body['password'] as String? ?? '';
    if (name.isEmpty || email.isEmpty || password.isEmpty) {
      return const ApiResponse(400, {'error': 'All fields are required'});
    }
    if (_accounts.containsKey(email)) {
      return const ApiResponse(409, {
        'error': 'An account with this email already exists',
      });
    }
    if (password.length < 8) {
      return const ApiResponse(422, {'error': 'Password is too weak'});
    }
    final account = _Account(name, password);
    _accounts[email] = account;
    return ApiResponse(201, {
      'message': 'Account created',
      'user': _userJson(email, account),
    });
  }

  ApiResponse _forgotPassword(Map<String, dynamic> body) {
    final email = (body['email'] as String? ?? '').trim().toLowerCase();
    if (email.isEmpty) {
      return const ApiResponse(400, {'error': 'Email is required'});
    }
    // Always 202 so the endpoint does not reveal which emails exist.
    return const ApiResponse(202, {
      'message': 'If the email exists, a verification code was sent',
      'hint': 'Use code $otpCode',
    });
  }

  ApiResponse _verifyOtp(Map<String, dynamic> body) {
    final email = (body['email'] as String? ?? '').trim().toLowerCase();
    final code = body['code'] as String? ?? '';
    final purpose = body['purpose'] as String? ?? 'login';
    if (code != otpCode) {
      return const ApiResponse(400, {'error': 'Invalid verification code'});
    }
    if (purpose == 'reset') {
      return ApiResponse(200, {'resetToken': 'reset_${email.hashCode}'});
    }
    final account = _accounts[email];
    if (account == null) {
      return const ApiResponse(404, {'error': 'Account not found'});
    }
    return ApiResponse(200, _session(email, account));
  }

  ApiResponse _resetPassword(Map<String, dynamic> body) {
    final email = (body['email'] as String? ?? '').trim().toLowerCase();
    final password = body['password'] as String? ?? '';
    final account = _accounts[email];
    if (account == null) {
      return const ApiResponse(404, {'error': 'Account not found'});
    }
    if (password.length < 8) {
      return const ApiResponse(422, {'error': 'Password is too weak'});
    }
    account.password = password;
    return const ApiResponse(200, {'message': 'Password updated'});
  }

  Map<String, dynamic> _session(String email, _Account account) => {
    'token': 'token_${DateTime.now().millisecondsSinceEpoch}',
    'user': _userJson(email, account),
  };

  Map<String, dynamic> _userJson(String email, _Account account) => {
    'id': email.hashCode.abs() % 10000,
    'name': account.name,
    'email': email,
    'role': 'customer',
    'active': true,
  };

  // --------------------------------------------------------------- users

  late final List<Map<String, dynamic>> _directory = List.generate(60, (i) {
    const first = [
      'Ana',
      'Luis',
      'Sofia',
      'Carlos',
      'Maria',
      'Diego',
      'Lucia',
      'Jorge',
      'Elena',
      'Pablo',
      'Valeria',
      'Mateo',
    ];
    const last = [
      'Garcia',
      'Lopez',
      'Martinez',
      'Rodriguez',
      'Perez',
      'Sanchez',
      'Ramirez',
      'Torres',
      'Flores',
      'Rivera',
    ];
    const roles = ['admin', 'editor', 'viewer', 'customer'];
    final name = '${first[i % first.length]} ${last[(i * 7) % last.length]}';
    return {
      'id': i + 1,
      'name': name,
      'email': '${name.toLowerCase().replaceAll(' ', '.')}${i + 1}@example.com',
      'role': roles[i % roles.length],
      'active': i % 5 != 0,
    };
  });

  ApiResponse _users(Map<String, String> query) {
    final search = query['q']?.toLowerCase();
    final filtered = search == null || search.isEmpty
        ? _directory
        : _directory
              .where(
                (u) => (u['name'] as String).toLowerCase().contains(search),
              )
              .toList();
    final page = int.tryParse(query['page'] ?? '') ?? 1;
    final limit = int.tryParse(query['limit'] ?? '') ?? filtered.length;
    final start = ((page - 1) * limit).clamp(0, filtered.length);
    final end = (start + limit).clamp(0, filtered.length);
    return ApiResponse(200, {
      'page': page,
      'limit': limit,
      'total': filtered.length,
      'hasMore': end < filtered.length,
      'data': filtered.sublist(start, end),
    });
  }

  ApiResponse _user(String id) {
    final user = _directory.where((u) => '${u['id']}' == id).firstOrNull;
    if (user == null) {
      return ApiResponse(404, {'error': 'User $id not found'});
    }
    return ApiResponse(200, {'data': user});
  }

  ApiResponse _deleteUser(String id) {
    final before = _directory.length;
    _directory.removeWhere((u) => '${u['id']}' == id);
    if (_directory.length == before) {
      return ApiResponse(404, {'error': 'User $id not found'});
    }
    return ApiResponse(200, {'message': 'User $id deleted'});
  }

  // ------------------------------------------------------------ products

  static const _catalog = [
    {
      'id': 1,
      'name': 'Wireless Headphones',
      'category': 'audio',
      'price': 129.99,
      'rating': 4.6,
      'stock': 12,
      'description': 'Noise cancelling over-ear headphones, 30h battery.',
    },
    {
      'id': 2,
      'name': 'Smart Watch',
      'category': 'wearables',
      'price': 199.00,
      'rating': 4.3,
      'stock': 5,
      'description': 'Heart rate, GPS and sleep tracking.',
    },
    {
      'id': 3,
      'name': 'Mechanical Keyboard',
      'category': 'computers',
      'price': 89.50,
      'rating': 4.8,
      'stock': 20,
      'description': 'Hot-swappable switches with RGB backlight.',
    },
    {
      'id': 4,
      'name': 'Action Camera',
      'category': 'cameras',
      'price': 249.99,
      'rating': 4.1,
      'stock': 0,
      'description': '4K60 waterproof camera. Currently out of stock.',
    },
    {
      'id': 5,
      'name': 'Bluetooth Speaker',
      'category': 'audio',
      'price': 59.99,
      'rating': 4.4,
      'stock': 30,
      'description': 'Portable speaker with deep bass, IPX7.',
    },
    {
      'id': 6,
      'name': 'Wireless Mouse',
      'category': 'computers',
      'price': 24.99,
      'rating': 4.0,
      'stock': 3,
      'description': 'Ergonomic silent-click mouse.',
    },
    {
      'id': 7,
      'name': 'Fitness Band',
      'category': 'wearables',
      'price': 39.90,
      'rating': 3.9,
      'stock': 15,
      'description': 'Step counter and notifications.',
    },
    {
      'id': 8,
      'name': 'Instant Camera',
      'category': 'cameras',
      'price': 79.00,
      'rating': 4.5,
      'stock': 8,
      'description': 'Print photos in seconds.',
    },
  ];

  ApiResponse _products() => const ApiResponse(200, {'data': _catalog});

  // ------------------------------------------------------------ payments

  static const _declined = '4000000000000002';
  static const _insufficientFunds = '4000000000009995';
  static const _requires3ds = '4000002760003184';
  static const _processingError = '4000000000000119';

  Future<ApiResponse> _createPayment(Map<String, dynamic> body) async {
    // Payment processors are slow; makes the "processing" state observable.
    await Future<void>.delayed(const Duration(seconds: 2));
    final card = (body['cardNumber'] as String? ?? '').replaceAll(' ', '');
    final amount = (body['amount'] as num?)?.toDouble() ?? 0;
    if (card.isEmpty || amount <= 0) {
      return const ApiResponse(400, {'error': 'Invalid payment request'});
    }
    switch (card) {
      case _declined:
        return const ApiResponse(402, {
          'error': 'Your card was declined',
          'code': 'card_declined',
        });
      case _insufficientFunds:
        return const ApiResponse(402, {
          'error': 'Insufficient funds',
          'code': 'insufficient_funds',
        });
      case _processingError:
        return const ApiResponse(500, {
          'error': 'An error occurred while processing your card',
          'code': 'processing_error',
        });
      case _requires3ds:
        final id = 'pay_${_random.nextInt(900000) + 100000}';
        _pendingPayments[id] = body;
        return ApiResponse(200, {
          'paymentId': id,
          'status': 'requires_action',
          'hint': 'Use code $otpCode',
        });
    }
    return ApiResponse(201, _approved(card, amount));
  }

  Future<ApiResponse> _confirmPayment(
    String id,
    Map<String, dynamic> body,
  ) async {
    await Future<void>.delayed(const Duration(seconds: 1));
    final pending = _pendingPayments[id];
    if (pending == null) {
      return ApiResponse(404, {'error': 'Payment $id not found'});
    }
    if (body['code'] != otpCode) {
      return const ApiResponse(400, {
        'error': 'Authentication failed. Check the code and try again.',
      });
    }
    _pendingPayments.remove(id);
    final card = (pending['cardNumber'] as String).replaceAll(' ', '');
    return ApiResponse(
      201,
      _approved(card, (pending['amount'] as num).toDouble()),
    );
  }

  Map<String, dynamic> _approved(String card, double amount) => {
    'orderId': 'ORD-${_random.nextInt(90000) + 10000}',
    'status': 'approved',
    'amount': amount,
    'last4': card.substring(card.length - 4),
  };

  // -------------------------------------------------------------- utility

  ApiResponse _status(String code) {
    final status = int.tryParse(code) ?? 400;
    final response = ApiResponse(status, const {});
    return ApiResponse(status, {
      'status': status,
      'message': response.reasonPhrase,
      if (!response.isSuccess) 'error': response.reasonPhrase,
    });
  }

  Future<ApiResponse> _delay(String seconds) async {
    final value = (int.tryParse(seconds) ?? 1).clamp(0, 30);
    await Future<void>.delayed(Duration(seconds: value));
    return ApiResponse(200, {'message': 'Responded after $value extra s'});
  }
}

class _Account {
  _Account(
    this.name,
    this.password, {
    this.locked = false,
    this.mfa = false,
    this.extraDelay,
  });

  final String name;
  String password;
  final bool locked;
  final bool mfa;
  final Duration? extraDelay;
}
