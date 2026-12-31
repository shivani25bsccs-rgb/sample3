import 'package:flutter_test/flutter_test.dart';
import 'package:rainwater_calculator/field_sales/models/models.dart';

void main() {
  test('retailer JSON round trip preserves profile and purchases', () {
    final retailer = Retailer(
      id: 'retailer-1',
      retailerName: 'Aarav Sharma',
      shopName: 'GreenMart',
      contactNumber: '+91 98765 43210',
      address: 'Sector 8',
      category: 'Grocery',
      purchaseHistory: [
        Purchase(
          id: 'purchase-1',
          date: DateTime(2026, 12, 28),
          amount: 18450,
          items: 24,
        ),
      ],
    );

    final restored = Retailer.fromJson(retailer.toJson());

    expect(restored.shopName, retailer.shopName);
    expect(restored.lifetimeValue, 18450);
    expect(restored.purchaseHistory.single.items, 24);
  });
}
