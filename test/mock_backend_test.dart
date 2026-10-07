import 'package:automate_the_internet_mobile/data/network/api_models.dart';
import 'package:automate_the_internet_mobile/data/network/mock_backend.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late MockBackend backend;

  setUp(() => backend = MockBackend()..baseLatencyMs = 0);

  Future<ApiResponse> post(String path, Map<String, dynamic> body) =>
      backend.send(ApiRequest(HttpMethod.post, path, body: body));

  group('auth', () {
    test('valid credentials return a session', () async {
      final response = await post('/auth/login', {
        'email': 'tester@automation.com',
        'password': MockBackend.defaultPassword,
      });
      expect(response.statusCode, 200);
      expect(response.body['token'], isNotNull);
    });

    test('wrong password returns 401', () async {
      final response = await post('/auth/login', {
        'email': 'tester@automation.com',
        'password': 'nope',
      });
      expect(response.statusCode, 401);
    });

    test('locked account returns 423', () async {
      final response = await post('/auth/login', {
        'email': 'locked@automation.com',
        'password': MockBackend.defaultPassword,
      });
      expect(response.statusCode, 423);
    });

    test('mfa account requires otp, then verifies it', () async {
      final login = await post('/auth/login', {
        'email': 'mfa@automation.com',
        'password': MockBackend.defaultPassword,
      });
      expect(login.body['mfaRequired'], isTrue);

      final verify = await post('/auth/verify-otp', {
        'email': 'mfa@automation.com',
        'code': MockBackend.otpCode,
      });
      expect(verify.statusCode, 200);
    });

    test('signup rejects duplicated email and accepts new ones', () async {
      final duplicated = await post('/auth/signup', {
        'name': 'X',
        'email': 'tester@automation.com',
        'password': 'Secret123!',
      });
      expect(duplicated.statusCode, 409);

      final created = await post('/auth/signup', {
        'name': 'New',
        'email': 'new@automation.com',
        'password': 'Secret123!',
      });
      expect(created.statusCode, 201);

      final login = await post('/auth/login', {
        'email': 'new@automation.com',
        'password': 'Secret123!',
      });
      expect(login.statusCode, 200);
    });
  });

  group('payments', () {
    Future<ApiResponse> pay(String card) =>
        post('/payments', {'amount': 10.0, 'cardNumber': card});

    test('approved card', () async {
      final response = await pay('4242 4242 4242 4242');
      expect(response.statusCode, 201);
      expect(response.body['last4'], '4242');
    });

    test('declined card', () async {
      expect((await pay('4000000000000002')).statusCode, 402);
    });

    test('3-D Secure card requires confirmation', () async {
      final response = await pay('4000002760003184');
      expect(response.body['status'], 'requires_action');
      final id = response.body['paymentId'];

      final wrong = await post('/payments/$id/confirm', {'code': '000000'});
      expect(wrong.statusCode, 400);
      final ok = await post('/payments/$id/confirm', {
        'code': MockBackend.otpCode,
      });
      expect(ok.statusCode, 201);
    });
  });

  test('users endpoint paginates', () async {
    final response = await backend.send(
      const ApiRequest(
        HttpMethod.get,
        '/users',
        query: {'page': '4', 'limit': '15'},
      ),
    );
    expect((response.body['data'] as List).length, 15);
    expect(response.body['hasMore'], isFalse);
  });

  test('network switches override every response', () async {
    backend.forceServerError = true;
    expect(
      (await backend.send(const ApiRequest(HttpMethod.get, '/products')))
          .statusCode,
      500,
    );
    backend
      ..forceServerError = false
      ..offline = true;
    expect(
      (await backend.send(const ApiRequest(HttpMethod.get, '/products')))
          .statusCode,
      0,
    );
    expect(backend.log, hasLength(2));
  });

  test('unknown routes return 404', () async {
    final response = await backend.send(
      const ApiRequest(HttpMethod.get, '/nope'),
    );
    expect(response.statusCode, 404);
  });
}
