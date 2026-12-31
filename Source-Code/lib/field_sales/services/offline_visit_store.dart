import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/models.dart';

class OfflineVisitStore {
  static const _visitsKey = 'field_sales.visits';

  Future<List<Visit>> loadVisits() async {
    final preferences = await SharedPreferences.getInstance();
    final encoded = preferences.getString(_visitsKey);
    if (encoded == null || encoded.isEmpty) {
      return <Visit>[];
    }

    final decoded = jsonDecode(encoded) as List<dynamic>;
    return decoded
        .map((item) => Visit.fromJson(item as Map<String, Object?>))
        .toList();
  }

  Future<void> saveVisits(List<Visit> visits) async {
    final preferences = await SharedPreferences.getInstance();
    final encoded = jsonEncode(visits.map((visit) => visit.toJson()).toList());
    await preferences.setString(_visitsKey, encoded);
  }
}
