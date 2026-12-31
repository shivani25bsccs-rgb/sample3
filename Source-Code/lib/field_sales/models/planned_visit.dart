enum PlannedVisitStatus { pending, completed, skipped }

class PlannedVisit {
  const PlannedVisit({
    required this.id,
    required this.retailerId,
    required this.retailerName,
    required this.shopName,
    required this.area,
    required this.scheduledAt,
    required this.status,
    this.sequence = 0,
    this.reminderMinutes = 30,
  });

  final String id;
  final String retailerId;
  final String retailerName;
  final String shopName;
  final String area;
  final DateTime scheduledAt;
  final PlannedVisitStatus status;
  final int sequence;
  final int reminderMinutes;

  PlannedVisit copyWith({
    String? retailerId,
    String? retailerName,
    String? shopName,
    String? area,
    DateTime? scheduledAt,
    PlannedVisitStatus? status,
    int? sequence,
    int? reminderMinutes,
  }) {
    return PlannedVisit(
      id: id,
      retailerId: retailerId ?? this.retailerId,
      retailerName: retailerName ?? this.retailerName,
      shopName: shopName ?? this.shopName,
      area: area ?? this.area,
      scheduledAt: scheduledAt ?? this.scheduledAt,
      status: status ?? this.status,
      sequence: sequence ?? this.sequence,
      reminderMinutes: reminderMinutes ?? this.reminderMinutes,
    );
  }

  Map<String, Object?> toJson() => {
        'id': id,
        'retailerId': retailerId,
        'retailerName': retailerName,
        'shopName': shopName,
        'area': area,
        'scheduledAt': scheduledAt.toIso8601String(),
        'status': status.name,
        'sequence': sequence,
        'reminderMinutes': reminderMinutes,
      };

  factory PlannedVisit.fromJson(Map<String, Object?> json) => PlannedVisit(
        id: json['id'] as String,
        retailerId: json['retailerId'] as String,
        retailerName: json['retailerName'] as String,
        shopName: json['shopName'] as String,
        area: json['area'] as String,
        scheduledAt: DateTime.parse(json['scheduledAt'] as String),
        status: PlannedVisitStatus.values.byName(json['status'] as String),
        sequence: json['sequence'] as int? ?? 0,
        reminderMinutes: json['reminderMinutes'] as int? ?? 30,
      );
}
