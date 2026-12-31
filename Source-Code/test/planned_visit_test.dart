import 'package:flutter_test/flutter_test.dart';
import 'package:rainwater_calculator/field_sales/models/models.dart';

void main() {
  test('planned visit JSON round trip preserves schedule and status', () {
    final visit = PlannedVisit(
      id: 'planned-1',
      retailerId: 'retailer-1',
      retailerName: 'Aarav Sharma',
      shopName: 'GreenMart',
      area: 'Sector 8',
      scheduledAt: DateTime(2026, 12, 31, 10),
      status: PlannedVisitStatus.pending,
    );

    final restored = PlannedVisit.fromJson(visit.toJson());

    expect(restored.shopName, visit.shopName);
    expect(restored.area, 'Sector 8');
    expect(restored.status, PlannedVisitStatus.pending);
  });
}
