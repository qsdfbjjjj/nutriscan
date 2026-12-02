import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nutriscan/core/error/failures.dart';
import 'package:nutriscan/domain/entities/store.dart';
import 'package:nutriscan/presentation/stores/stores_cubit.dart';

import '../../helpers/fakes.dart';

void main() {
  late MockStoresRepository repository;
  late MockLocationDataSource location;

  const here = GeoPoint(49.80, 73.10);
  const magnum = Store(id: '1', name: 'Magnum', latitude: 49.801, longitude: 73.101);

  setUpAll(() => registerFallbackValue(here));

  setUp(() {
    repository = MockStoresRepository();
    location = MockLocationDataSource();
  });

  blocTest<StoresCubit, StoresState>(
    'есть геопозиция — ищем магазины вокруг пользователя',
    setUp: () {
      when(() => location.currentPosition()).thenAnswer((_) async => here);
      when(() => repository.findNearby(here)).thenAnswer((_) async => [magnum]);
    },
    build: () => StoresCubit(repository, location),
    act: (c) => c.load(),
    expect: () => const [
      StoresState(),
      StoresState(status: StoresStatus.success, center: here, stores: [magnum]),
    ],
  );

  blocTest<StoresCubit, StoresState>(
    'отказ в разрешении — центр Алматы и сообщение, без падения',
    setUp: () {
      when(() => location.currentPosition()).thenThrow(const LocationFailure('denied'));
      when(() => repository.findNearby(StoresCubit.defaultCenter))
          .thenAnswer((_) async => [magnum]);
    },
    build: () => StoresCubit(repository, location),
    act: (c) => c.load(),
    skip: 1,
    expect: () => const [
      StoresState(
        status: StoresStatus.success,
        stores: [magnum],
        usingDefaultLocation: true,
        locationError: 'denied',
      ),
    ],
  );

  blocTest<StoresCubit, StoresState>(
    'пустой ответ → empty',
    setUp: () {
      when(() => location.currentPosition()).thenAnswer((_) async => here);
      when(() => repository.findNearby(any())).thenAnswer((_) async => []);
    },
    build: () => StoresCubit(repository, location),
    act: (c) => c.load(),
    skip: 1,
    expect: () => const [StoresState(status: StoresStatus.empty, center: here)],
  );

  blocTest<StoresCubit, StoresState>(
    'ошибка сети → failure',
    setUp: () {
      when(() => location.currentPosition()).thenAnswer((_) async => here);
      when(() => repository.findNearby(any())).thenThrow(const NetworkFailure());
    },
    build: () => StoresCubit(repository, location),
    act: (c) => c.load(),
    skip: 1,
    expect: () => const [
      StoresState(status: StoresStatus.failure, center: here, error: NetworkFailure()),
    ],
  );
}
