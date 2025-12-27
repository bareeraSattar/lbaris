import 'package:geolocator/geolocator.dart';
import 'package:flutter/foundation.dart';

/// 📍 Handles all location-related operations safely
class LocationService {
  LocationService._();

  /// 🔹 Get current user location safely
  /// Returns `null` if location is unavailable or permission denied
  static Future<Position?> getCurrentLocation() async {
    try {
      // 1️⃣ Check if location services are enabled
      final serviceEnabled =
          await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        debugPrint('Location services are disabled');
        return null;
      }

      // 2️⃣ Check permission
      LocationPermission permission =
          await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      // 3️⃣ Handle denied permissions
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        debugPrint('Location permission denied');
        return null;
      }

      // 4️⃣ Get current position
      return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
    } catch (e) {
      debugPrint('Location error: $e');
      return null;
    }
  }

  /// 🔹 Open system location settings
  static Future<void> openLocationSettings() async {
    await Geolocator.openLocationSettings();
  }

  /// 🔹 Open app settings
  static Future<void> openAppSettings() async {
    await Geolocator.openAppSettings();
  }
}
