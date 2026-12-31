import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/models.dart';

class VisitStore {
  static const _key = 'field_sales.visits.v1';

  Future<List<Visit>> load() async {
    final preferences = await SharedPreferences.getInstance();
    final encoded = preferences.getString(_key);
    if (encoded == null || encoded.isEmpty) {
      return [];
    }
    final decoded = jsonDecode(encoded) as List<dynamic>;
    return decoded
        .map((item) => Visit.fromJson(item as Map<String, Object?>))
        .toList();
  }

  Future<void> save(List<Visit> visits) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      _key,
      jsonEncode(visits.map((visit) => visit.toJson()).toList()),
    );
  }
}
