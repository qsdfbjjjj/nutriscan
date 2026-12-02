import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nutriscan/domain/entities/product.dart';
import 'package:nutriscan/presentation/favorites/favorites_cubit.dart';

import '../helpers/fakes.dart';

void main() {
  late MockProductRepository repository;
  late MockUserDataRepository cloud;
  late List<Product> stored;

  setUpAll(() => registerFallbackValue(milk));

  setUp(() {
    repository = MockProductRepository();
    cloud = MockUserDataRepository();
    stored = [];
    when(() => repository.getFavorites()).thenAnswer((_) => List.of(stored));
    when(() => repository.toggleFavorite(any())).thenAnswer((inv) async {
      final p = inv.positionalArguments.first as Product;
      stored.any((e) => e.barcode == p.barcode)
          ? stored.removeWhere((e) => e.barcode == p.barcode)
          : stored.add(p);
    });
    when(() => cloud.saveFavorite(any())).thenAnswer((_) async {});
    when(() => cloud.removeFavorite(any())).thenAnswer((_) async {});
  });

  test('toggle добавляет в Hive и в Firestore', () async {
    final cubit = FavoritesCubit(repository, cloud)..load();

    final added = await cubit.toggle(milk);

    expect(added, isTrue);
    expect(cubit.state, [milk]);
    expect(cubit.isFavorite(milk.barcode), isTrue);
    verify(() => cloud.saveFavorite(milk)).called(1);
  });

  test('повторный toggle удаляет', () async {
    stored = [milk];
    final cubit = FavoritesCubit(repository, cloud)..load();

    final added = await cubit.toggle(milk);

    expect(added, isFalse);
    expect(cubit.state, isEmpty);
    verify(() => cloud.removeFavorite(milk.barcode)).called(1);
  });

  test('syncWithCloud объединяет локальное и облачное избранное', () async {
    stored = [milk];
    when(() => cloud.fetchFavorites()).thenAnswer((_) async => [kefir]);
    final cubit = FavoritesCubit(repository, cloud)..load();

    await cubit.syncWithCloud();

    expect(cubit.state.map((p) => p.barcode), containsAll([milk.barcode, kefir.barcode]));
    verify(() => cloud.saveFavorite(milk)).called(1);
    verifyNever(() => cloud.saveFavorite(kefir));
  });

  test('ошибка облака не ломает избранное', () async {
    stored = [milk];
    when(() => cloud.fetchFavorites()).thenThrow(Exception('offline'));
    final cubit = FavoritesCubit(repository, cloud)..load();

    await cubit.syncWithCloud();

    expect(cubit.state, [milk]);
  });
}
