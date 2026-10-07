import 'package:flutter/foundation.dart';

import '../models/models.dart';
import '../network/api_models.dart';
import '../network/mock_backend.dart';

sealed class LoginResult {
  const LoginResult();
}

class LoginSuccess extends LoginResult {
  const LoginSuccess(this.user);

  final User user;
}

class LoginNeedsOtp extends LoginResult {
  const LoginNeedsOtp(this.email);

  final String email;
}

/// Owns the session. Screens listen to it to react to login/logout.
class AuthRepository extends ChangeNotifier {
  AuthRepository(this._backend);

  final MockBackend _backend;

  User? _currentUser;
  String? _token;

  User? get currentUser => _currentUser;
  bool get isLoggedIn => _token != null;

  Future<LoginResult> login(String email, String password) async {
    final body = await _post('/auth/login', {
      'email': email,
      'password': password,
    });
    if (body['mfaRequired'] == true) return LoginNeedsOtp(body['email']);
    return LoginSuccess(_startSession(body));
  }

  Future<User> verifyLoginOtp(String email, String code) async {
    final body = await _post('/auth/verify-otp', {
      'email': email,
      'code': code,
      'purpose': 'login',
    });
    return _startSession(body);
  }

  Future<void> signUp({
    required String name,
    required String email,
    required String password,
  }) => _post('/auth/signup', {
    'name': name,
    'email': email,
    'password': password,
  });

  Future<void> requestPasswordReset(String email) =>
      _post('/auth/forgot-password', {'email': email});

  Future<void> verifyResetOtp(String email, String code) => _post(
    '/auth/verify-otp',
    {'email': email, 'code': code, 'purpose': 'reset'},
  );

  Future<void> resetPassword(String email, String password) =>
      _post('/auth/reset-password', {'email': email, 'password': password});

  void logout() {
    _token = null;
    _currentUser = null;
    notifyListeners();
  }

  User _startSession(Map<String, dynamic> body) {
    _token = body['token'] as String;
    _currentUser = User.fromJson(body['user'] as Map<String, dynamic>);
    notifyListeners();
    return _currentUser!;
  }

  Future<Map<String, dynamic>> _post(
    String path,
    Map<String, dynamic> body,
  ) async {
    final response = await _backend.send(
      ApiRequest(HttpMethod.post, path, body: body),
    );
    if (!response.isSuccess) throw ApiException(response);
    return response.body;
  }
}
