import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/models.dart';

class BeatPlanStore {
  static const _key = 'field_sales.beat_plan.v1';

  Future<List<PlannedVisit>> load() async {
    final preferences = await SharedPreferences.getInstance();
    final encoded = preferences.getString(_key);
    if (encoded == null || encoded.isEmpty) {
      return [];
    }
    final decoded = jsonDecode(encoded) as List<dynamic>;
    return decoded
        .map((item) => PlannedVisit.fromJson(item as Map<String, Object?>))
        .toList();
  }

  Future<void> save(List<PlannedVisit> visits) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      _key,
      jsonEncode(visits.map((visit) => visit.toJson()).toList()),
    );
  }
}
