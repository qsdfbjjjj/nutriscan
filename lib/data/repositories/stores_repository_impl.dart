import 'dart:math' as math;

import '../../domain/entities/store.dart';
import '../../domain/repositories/stores_repository.dart';
import '../datasources/remote/overpass_api.dart';

class StoresRepositoryImpl implements StoresRepository {
  StoresRepositoryImpl(this._api);

  final OverpassApi _api;

  @override
  Future<List<Store>> findNearby(GeoPoint point, {int radiusMeters = 1500}) async {
    final stores = await _api.fetchStores(point, radiusMeters);
    final withDistance = [
      for (final s in stores)
        s.copyWith(distanceMeters: haversine(point, GeoPoint(s.latitude, s.longitude))),
    ]..sort((a, b) => a.distanceMeters!.compareTo(b.distanceMeters!));
    return withDistance;
  }

  /// Расстояние по формуле гаверсинусов, метры. Чистая функция — легко тестировать.
  static double haversine(GeoPoint a, GeoPoint b) {
    const r = 6371000.0;
    double rad(double d) => d * math.pi / 180;
    final dLat = rad(b.latitude - a.latitude);
    final dLon = rad(b.longitude - a.longitude);
    final h = math.pow(math.sin(dLat / 2), 2) +
        math.cos(rad(a.latitude)) * math.cos(rad(b.latitude)) * math.pow(math.sin(dLon / 2), 2);
    return 2 * r * math.asin(math.sqrt(h));
  }
}
