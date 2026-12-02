import 'package:geolocator/geolocator.dart';

import '../../../core/error/failures.dart';
import '../../../domain/entities/store.dart';

/// Геопозиция пользователя (geolocator) с запросом разрешений.
class LocationDataSource {
  const LocationDataSource();

  Future<GeoPoint> currentPosition() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const LocationFailure('disabled');
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied) {
      throw const LocationFailure('denied');
    }
    if (permission == LocationPermission.deniedForever) {
      throw const LocationFailure('deniedForever');
    }
    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.medium,
        timeLimit: Duration(seconds: 15),
      ),
    );
    return GeoPoint(position.latitude, position.longitude);
  }

  /// Открыть системные настройки, если доступ запрещён навсегда.
  Future<void> openSettings() => Geolocator.openAppSettings();

  static double distanceBetween(GeoPoint a, GeoPoint b) => Geolocator.distanceBetween(
        a.latitude,
        a.longitude,
        b.latitude,
        b.longitude,
      );
}
