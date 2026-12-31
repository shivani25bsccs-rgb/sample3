class Customer {
  const Customer({
    required this.id,
    required this.name,
    required this.address,
    required this.sequence,
  });

  final String id;
  final String name;
  final String address;
  final int sequence;

  Map<String, Object?> toJson() => {
        'id': id,
        'name': name,
        'address': address,
        'sequence': sequence,
      };

  factory Customer.fromJson(Map<String, Object?> json) => Customer(
        id: json['id'] as String,
        name: json['name'] as String,
        address: json['address'] as String,
        sequence: json['sequence'] as int,
      );
}
