import 'purchase.dart';

class Retailer {
  const Retailer({
    required this.id,
    required this.retailerName,
    required this.shopName,
    required this.contactNumber,
    required this.address,
    required this.category,
    this.latitude,
    this.longitude,
    this.purchaseHistory = const [],
  });

  final String id;
  final String retailerName;
  final String shopName;
  final String contactNumber;
  final String address;
  final String category;
  final double? latitude;
  final double? longitude;
  final List<Purchase> purchaseHistory;

  double get lifetimeValue =>
      purchaseHistory.fold(0, (sum, purchase) => sum + purchase.amount);

  Retailer copyWith({
    String? retailerName,
    String? shopName,
    String? contactNumber,
    String? address,
    String? category,
    double? latitude,
    double? longitude,
    List<Purchase>? purchaseHistory,
  }) {
    return Retailer(
      id: id,
      retailerName: retailerName ?? this.retailerName,
      shopName: shopName ?? this.shopName,
      contactNumber: contactNumber ?? this.contactNumber,
      address: address ?? this.address,
      category: category ?? this.category,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      purchaseHistory: purchaseHistory ?? this.purchaseHistory,
    );
  }

  Map<String, Object?> toJson() => {
        'id': id,
        'retailerName': retailerName,
        'shopName': shopName,
        'contactNumber': contactNumber,
        'address': address,
        'category': category,
        'latitude': latitude,
        'longitude': longitude,
        'purchaseHistory':
            purchaseHistory.map((purchase) => purchase.toJson()).toList(),
      };

  factory Retailer.fromJson(Map<String, Object?> json) => Retailer(
        id: json['id'] as String,
        retailerName: json['retailerName'] as String,
        shopName: json['shopName'] as String,
        contactNumber: json['contactNumber'] as String,
        address: json['address'] as String,
        category: json['category'] as String,
        latitude: (json['latitude'] as num?)?.toDouble(),
        longitude: (json['longitude'] as num?)?.toDouble(),
        purchaseHistory: (json['purchaseHistory'] as List<dynamic>)
            .map((item) => Purchase.fromJson(item as Map<String, Object?>))
            .toList(),
      );
}
