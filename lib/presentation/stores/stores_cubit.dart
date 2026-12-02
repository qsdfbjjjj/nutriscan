import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/error/failures.dart';
import '../../data/datasources/native/location_data_source.dart';
import '../../domain/entities/store.dart';
import '../../domain/repositories/stores_repository.dart';

enum StoresStatus { loading, success, empty, failure }

class StoresState extends Equatable {
  const StoresState({
    this.status = StoresStatus.loading,
    this.center = StoresCubit.defaultCenter,
    this.stores = const [],
    this.usingDefaultLocation = false,
    this.locationError,
    this.error,
  });

  final StoresStatus status;
  final GeoPoint center;
  final List<Store> stores;

  /// true — геопозицию получить не удалось, показываем центр города.
  final bool usingDefaultLocation;

  /// Код ошибки геолокации: disabled | denied | deniedForever.
  final String? locationError;
  final Object? error;

  @override
  List<Object?> get props =>
      [status, center, stores, usingDefaultLocation, locationError, error];
}

/// Магазины рядом: геопозиция → запрос в Overpass → маркеры на карте.
/// Если в разрешении отказано — не падаем, а показываем Алматы и объясняем почему.
class StoresCubit extends Cubit<StoresState> {
  StoresCubit(this._repository, this._location) : super(const StoresState());

  final StoresRepository _repository;
  final LocationDataSource _location;

  /// Алматы, площадь Республики.
  static const defaultCenter = GeoPoint(43.2380, 76.9454);

  Future<void> load() async {
    emit(StoresState(center: state.center));

    var center = defaultCenter;
    String? locationError;
    try {
      center = await _location.currentPosition();
    } on LocationFailure catch (e) {
      locationError = e.code;
    } catch (_) {
      locationError = 'unavailable';
    }

    try {
      final stores = await _repository.findNearby(center);
      if (isClosed) return;
      emit(StoresState(
        status: stores.isEmpty ? StoresStatus.empty : StoresStatus.success,
        center: center,
        stores: stores,
        usingDefaultLocation: locationError != null,
        locationError: locationError,
      ));
    } catch (e) {
      if (isClosed) return;
      emit(StoresState(
        status: StoresStatus.failure,
        center: center,
        usingDefaultLocation: locationError != null,
        locationError: locationError,
        error: e,
      ));
    }
  }

  Future<void> openSettings() => _location.openSettings();
}
