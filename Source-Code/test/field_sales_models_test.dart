import 'package:flutter_test/flutter_test.dart';
import 'package:rainwater_calculator/field_sales/models/models.dart';

void main() {
  test('visit JSON round trip preserves status and timestamps', () {
    final visit = Visit(
      id: 'visit-1',
      beatId: 'beat-1',
      customerId: 'customer-1',
      status: VisitStatus.completed,
      plannedAt: DateTime.utc(2026, 12, 31, 9),
      completedAt: DateTime.utc(2026, 12, 31, 10),
    );

    final restored = Visit.fromJson(visit.toJson());

    expect(restored.id, visit.id);
    expect(restored.status, VisitStatus.completed);
    expect(restored.plannedAt, visit.plannedAt);
  });
}
