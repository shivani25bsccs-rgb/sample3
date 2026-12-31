class Purchase {
  const Purchase({
    required this.id,
    required this.date,
    required this.amount,
    required this.items,
  });

  final String id;
  final DateTime date;
  final double amount;
  final int items;

  Map<String, Object?> toJson() => {
        'id': id,
        'date': date.toIso8601String(),
        'amount': amount,
        'items': items,
      };

  factory Purchase.fromJson(Map<String, Object?> json) => Purchase(
        id: json['id'] as String,
        date: DateTime.parse(json['date'] as String),
        amount: (json['amount'] as num).toDouble(),
        items: json['items'] as int,
      );
}
