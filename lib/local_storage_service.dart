import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'place_model.dart';

/// 💾 Handles local caching of places for offline support
class LocalStorageService {
  LocalStorageService._();

  static const String _key = 'cached_places';

  /// 🔹 Save places to local storage
  static Future<void> savePlaces(List<Place> places) async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final data = places.map((place) => place.toMap()).toList();

      await prefs.setString(_key, jsonEncode(data));
    } catch (_) {
      // Fail silently
    }
  }

  /// 🔹 Retrieve places from local storage
  static Future<List<Place>> getPlaces() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonStr = prefs.getString(_key);

      if (jsonStr == null || jsonStr.isEmpty) return [];

      final List decoded = jsonDecode(jsonStr);

      return decoded
          .map(
            (e) => Place.fromMap(
              e['id'] as String, // ✅ ID FIRST
              Map<String, dynamic>.from(e), // ✅ MAP SECOND
            ),
          )
          .toList();
    } catch (_) {
      return [];
    }
  }

  /// 🔹 Clear cached places
  static Future<void> clearPlaces() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
