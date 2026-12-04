import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nutriscan/core/error/failures.dart';
import 'package:nutriscan/domain/entities/search_result.dart';
import 'package:nutriscan/presentation/history/history_cubit.dart';
import 'package:nutriscan/presentation/home/popular_cubit.dart';

import '../helpers/fakes.dart';

void main() {
  late MockProductRepository repo;

  setUpAll(() => registerFallbackValue(milk));
  setUp(() => repo = MockProductRepository());

  group('HistoryCubit', () {
    blocTest<HistoryCubit, dynamic>(
      'load читает историю из репозитория',
      setUp: () => when(() => repo.getHistory()).thenReturn([milk, kefir]),
      build: () => HistoryCubit(repo),
      act: (c) => c.load(),
      expect: () => [
        [milk, kefir],
      ],
    );

    blocTest<HistoryCubit, dynamic>(
      'add сохраняет продукт и перечитывает историю',
      setUp: () {
        when(() => repo.addToHistory(any())).thenAnswer((_) async {});
        when(() => repo.getHistory()).thenReturn([milk]);
      },
      build: () => HistoryCubit(repo),
      act: (c) => c.add(milk),
      expect: () => [
        [milk],
      ],
      verify: (_) => verify(() => repo.addToHistory(milk)).called(1),
    );

    blocTest<HistoryCubit, dynamic>(
      'clear очищает историю',
      setUp: () {
        when(() => repo.clearHistory()).thenAnswer((_) async {});
        when(() => repo.getHistory()).thenReturn([]);
      },
      build: () => HistoryCubit(repo),
      seed: () => [milk],
      act: (c) => c.clear(),
      expect: () => [isEmpty],
    );
  });

  group('PopularCubit', () {
    blocTest<PopularCubit, PopularState>(
      'успешная загрузка',
      setUp: () => when(() => repo.getPopularInKazakhstan()).thenAnswer(
        (_) async =>
            const SearchResult(products: [kefir], page: 1, hasMore: false),
      ),
      build: () => PopularCubit(repo),
      act: (c) => c.load(),
      expect: () => const [
        PopularState(),
        PopularState(status: PopularStatus.success, products: [kefir]),
      ],
    );

    blocTest<PopularCubit, PopularState>(
      'ошибка загрузки',
      setUp: () =>
          when(() => repo.getPopularInKazakhstan())
              .thenThrow(const NetworkFailure()),
      build: () => PopularCubit(repo),
      act: (c) => c.load(),
      expect: () => const [
        PopularState(),
        PopularState(status: PopularStatus.failure),
      ],
    );
  });
}
