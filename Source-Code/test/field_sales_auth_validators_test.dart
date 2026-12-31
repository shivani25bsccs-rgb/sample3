import 'package:flutter_test/flutter_test.dart';
import 'package:rainwater_calculator/field_sales/auth/auth_validators.dart';

void main() {
  test('email validator rejects malformed addresses', () {
    expect(AuthValidators.email('sales'), isNotNull);
    expect(AuthValidators.email('sales@example.com'), isNull);
  });

  test('password validator requires strong credentials', () {
    expect(AuthValidators.password('weak'), isNotNull);
    expect(AuthValidators.password('StrongPass!42'), isNull);
  });

  test('confirm password validator checks exact match', () {
    expect(
      AuthValidators.confirmPassword('Different!42', 'StrongPass!42'),
      isNotNull,
    );
    expect(
      AuthValidators.confirmPassword('StrongPass!42', 'StrongPass!42'),
      isNull,
    );
  });
}
