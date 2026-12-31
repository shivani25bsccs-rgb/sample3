import 'customer.dart';

class Beat {
  const Beat({
    required this.id,
    required this.name,
    required this.customers,
  });

  final String id;
  final String name;
  final List<Customer> customers;

  Map<String, Object?> toJson() => {
        'id': id,
        'name': name,
        'customers': customers.map((customer) => customer.toJson()).toList(),
      };

  factory Beat.fromJson(Map<String, Object?> json) => Beat(
        id: json['id'] as String,
        name: json['name'] as String,
        customers: (json['customers'] as List<dynamic>)
            .map((item) => Customer.fromJson(item as Map<String, Object?>))
            .toList(),
      );
}
