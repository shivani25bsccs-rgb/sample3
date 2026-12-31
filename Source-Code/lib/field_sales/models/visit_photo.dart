class VisitPhoto {
  const VisitPhoto({
    required this.id,
    required this.visitId,
    required this.retailerId,
    required this.filePath,
    required this.capturedAt,
    this.description = '',
  });

  final String id;
  final String visitId;
  final String retailerId;
  final String filePath;
  final DateTime capturedAt;
  final String description;

  VisitPhoto copyWith({String? description}) => VisitPhoto(
        id: id,
        visitId: visitId,
        retailerId: retailerId,
        filePath: filePath,
        capturedAt: capturedAt,
        description: description ?? this.description,
      );

  Map<String, Object?> toJson() => {
        'id': id,
        'visitId': visitId,
        'retailerId': retailerId,
        'filePath': filePath,
        'capturedAt': capturedAt.toIso8601String(),
        'description': description,
      };

  factory VisitPhoto.fromJson(Map<String, Object?> json) => VisitPhoto(
        id: json['id'] as String,
        visitId: json['visitId'] as String,
        retailerId: json['retailerId'] as String,
        filePath: json['filePath'] as String,
        capturedAt: DateTime.parse(json['capturedAt'] as String),
        description: json['description'] as String? ?? '',
      );
}
