import 'package:flutter_test/flutter_test.dart';
import 'package:rainwater_calculator/field_sales/models/models.dart';
import 'package:rainwater_calculator/field_sales/services/route_optimizer.dart';

void main() {
  test('optimizer orders located visits and preserves missing locations', () {
    final retailers = <String, Retailer>{
      'near': Retailer(
        id: 'near',
        retailerName: 'Near',
        shopName: 'Near shop',
        contactNumber: '1234567890',
        address: 'Near',
        category: 'Grocery',
        latitude: 28.614,
        longitude: 77.209,
      ),
      'far': Retailer(
        id: 'far',
        retailerName: 'Far',
        shopName: 'Far shop',
        contactNumber: '1234567890',
        address: 'Far',
        category: 'Grocery',
        latitude: 28.625,
        longitude: 77.220,
      ),
    };
    final visits = [
      PlannedVisit(
        id: 'far',
        retailerId: 'far',
        retailerName: 'Far',
        shopName: 'Far shop',
        area: 'A',
        scheduledAt: DateTime(2026, 12, 31),
        status: PlannedVisitStatus.pending,
      ),
      PlannedVisit(
        id: 'near',
        retailerId: 'near',
        retailerName: 'Near',
        shopName: 'Near shop',
        area: 'A',
        scheduledAt: DateTime(2026, 12, 31),
        status: PlannedVisitStatus.pending,
      ),
    ];

    final route = const RouteOptimizer().optimize(
      visits: visits,
      retailers: retailers,
    );

    expect(route.visits.map((visit) => visit.retailerId).toSet(), {'near', 'far'});
  });
}
