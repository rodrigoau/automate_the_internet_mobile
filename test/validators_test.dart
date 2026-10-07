import 'package:automate_the_internet_mobile/core/utils/formatters.dart';
import 'package:automate_the_internet_mobile/core/utils/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('email', () {
    expect(Validators.email('a@b.co'), isNull);
    expect(Validators.email('nope'), isNotNull);
    expect(Validators.email(''), 'Email is required');
  });

  test('password rules', () {
    expect(Validators.password('Test1234!'), isNull);
    expect(Validators.password('test1234!'), contains('uppercase'));
    expect(PasswordRules.unmet('abc'), hasLength(4));
  });

  test('luhn card numbers', () {
    expect(Validators.cardNumber('4242 4242 4242 4242'), isNull);
    expect(Validators.cardNumber('4242 4242 4242 4241'), isNotNull);
  });

  test('expiry', () {
    final now = DateTime(2026, 10, 7);
    expect(Validators.expiry('10/26', now: now), isNull);
    expect(Validators.expiry('09/26', now: now), 'Card has expired');
    expect(Validators.expiry('13/30', now: now), 'Invalid month');
  });

  test('card number formatter groups digits', () {
    final result = CardNumberInputFormatter().formatEditUpdate(
      TextEditingValue.empty,
      const TextEditingValue(text: '42424242424242429999'),
    );
    expect(result.text, '4242 4242 4242 4242');
  });

  test('expiry formatter inserts the slash', () {
    final result = ExpiryDateInputFormatter().formatEditUpdate(
      TextEditingValue.empty,
      const TextEditingValue(text: '1230'),
    );
    expect(result.text, '12/30');
  });

  test('card brand detection', () {
    expect(CardBrand.detect('4242'), CardBrand.visa);
    expect(CardBrand.detect('5555'), CardBrand.mastercard);
    expect(CardBrand.detect('3782'), CardBrand.amex);
  });
}
