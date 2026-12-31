import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/models.dart';

class VisitPhotoStore {
  static const _key = 'field_sales.visit_photos.v1';

  Future<List<VisitPhoto>> load() async {
    final preferences = await SharedPreferences.getInstance();
    final encoded = preferences.getString(_key);
    if (encoded == null || encoded.isEmpty) {
      return [];
    }
    final decoded = jsonDecode(encoded) as List<dynamic>;
    return decoded
        .map((item) => VisitPhoto.fromJson(item as Map<String, Object?>))
        .toList();
  }

  Future<void> save(List<VisitPhoto> photos) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      _key,
      jsonEncode(photos.map((photo) => photo.toJson()).toList()),
    );
  }
}
