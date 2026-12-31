import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/models.dart';

class RetailerStore {
  static const _key = 'field_sales.retailers.v1';

  Future<List<Retailer>> load() async {
    final preferences = await SharedPreferences.getInstance();
    final encoded = preferences.getString(_key);
    if (encoded == null || encoded.isEmpty) {
      return _seedRetailers();
    }
    final decoded = jsonDecode(encoded) as List<dynamic>;
    return decoded
        .map((item) => Retailer.fromJson(item as Map<String, Object?>))
        .toList();
  }

  Future<void> save(List<Retailer> retailers) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      _key,
      jsonEncode(retailers.map((retailer) => retailer.toJson()).toList()),
    );
  }

  List<Retailer> _seedRetailers() => [
        Retailer(
          id: 'retailer-1',
          retailerName: 'Aarav Sharma',
          shopName: 'GreenMart Retail',
          contactNumber: '+91 98765 43210',
          address: '12 Market Road, Sector 8',
          category: 'Grocery',
          latitude: 28.6139,
          longitude: 77.2090,
          purchaseHistory: [
            Purchase(
              id: 'purchase-1',
              date: DateTime(2026, 12, 28),
              amount: 18450,
              items: 24,
            ),
            Purchase(
              id: 'purchase-2',
              date: DateTime(2026, 12, 20),
              amount: 12750,
              items: 18,
            ),
          ],
        ),
        Retailer(
          id: 'retailer-2',
          retailerName: 'Meera Rao',
          shopName: 'Nova Essentials',
          contactNumber: '+91 91234 56780',
          address: '44 Station Avenue',
          category: 'Personal Care',
          latitude: 28.6172,
          longitude: 77.2054,
          purchaseHistory: [
            Purchase(
              id: 'purchase-3',
              date: DateTime(2026, 12, 27),
              amount: 22300,
              items: 31,
            ),
          ],
        ),
      ];
}
