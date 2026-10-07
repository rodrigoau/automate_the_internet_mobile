import '../models/models.dart';
import '../network/api_models.dart';
import '../network/mock_backend.dart';

sealed class PaymentResult {
  const PaymentResult();
}

class PaymentApproved extends PaymentResult {
  const PaymentApproved(this.order);

  final Order order;
}

class PaymentNeedsAuthentication extends PaymentResult {
  const PaymentNeedsAuthentication(this.paymentId);

  final String paymentId;
}

class ShopRepository {
  ShopRepository(this._backend);

  final MockBackend _backend;

  Future<List<Product>> fetchProducts() async {
    final response = await _backend.send(
      const ApiRequest(HttpMethod.get, '/products'),
    );
    if (!response.isSuccess) throw ApiException(response);
    return (response.body['data'] as List)
        .map((json) => Product.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  Future<PaymentResult> pay({
    required double amount,
    required String cardNumber,
    required String expiry,
    required String cvv,
    required String holder,
  }) async {
    final response = await _backend.send(
      ApiRequest(
        HttpMethod.post,
        '/payments',
        body: {
          'amount': double.parse(amount.toStringAsFixed(2)),
          'cardNumber': cardNumber,
          'expiry': expiry,
          'cvv': cvv,
          'holder': holder,
        },
      ),
    );
    if (!response.isSuccess) throw ApiException(response);
    if (response.body['status'] == 'requires_action') {
      return PaymentNeedsAuthentication(response.body['paymentId'] as String);
    }
    return PaymentApproved(_order(response.body));
  }

  Future<Order> confirmPayment(String paymentId, String code) async {
    final response = await _backend.send(
      ApiRequest(
        HttpMethod.post,
        '/payments/$paymentId/confirm',
        body: {'code': code},
      ),
    );
    if (!response.isSuccess) throw ApiException(response);
    return _order(response.body);
  }

  Order _order(Map<String, dynamic> body) => Order(
    id: body['orderId'] as String,
    total: (body['amount'] as num).toDouble(),
    cardLast4: body['last4'] as String,
    status: body['status'] as String,
  );
}
