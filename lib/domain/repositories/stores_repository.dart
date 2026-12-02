import '../entities/store.dart';

abstract interface class StoresRepository {
  /// Магазины в радиусе [radiusMeters] вокруг точки, ближайшие первыми.
  Future<List<Store>> findNearby(GeoPoint point, {int radiusMeters = 1500});
}
