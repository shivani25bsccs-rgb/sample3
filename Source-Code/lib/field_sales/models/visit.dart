enum VisitStatus { planned, inProgress, completed, skipped }

class Visit {
  const Visit({
    required this.id,
    required this.beatId,
    required this.customerId,
    required this.status,
    required this.plannedAt,
    this.startedAt,
    this.completedAt,
    this.note,
  });

  final String id;
  final String beatId;
  final String customerId;
  final VisitStatus status;
  final DateTime plannedAt;
  final DateTime? startedAt;
  final DateTime? completedAt;
  final String? note;

  Map<String, Object?> toJson() => {
        'id': id,
        'beatId': beatId,
        'customerId': customerId,
        'status': status.name,
        'plannedAt': plannedAt.toIso8601String(),
        'startedAt': startedAt?.toIso8601String(),
        'completedAt': completedAt?.toIso8601String(),
        'note': note,
      };

  factory Visit.fromJson(Map<String, Object?> json) => Visit(
        id: json['id'] as String,
        beatId: json['beatId'] as String,
        customerId: json['customerId'] as String,
        status: VisitStatus.values.byName(json['status'] as String),
        plannedAt: DateTime.parse(json['plannedAt'] as String),
        startedAt: json['startedAt'] == null
            ? null
            : DateTime.parse(json['startedAt'] as String),
        completedAt: json['completedAt'] == null
            ? null
            : DateTime.parse(json['completedAt'] as String),
        note: json['note'] as String?,
      );
}
