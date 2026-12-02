import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nutriscan/core/error/failures.dart';
import 'package:nutriscan/domain/entities/search_result.dart';
import 'package:nutriscan/presentation/product/product_cubit.dart';

import '../helpers/fakes.dart';

void main() {
  late MockProductRepository repository;

  setUp(() => repository = MockProductRepository());

  blocTest<ProductCubit, ProductState>(
    'успешная загрузка',
    setUp: () => when(() => repository.getProduct(milk.barcode))
        .thenAnswer((_) async => const ProductResult(product: milk)),
    build: () => ProductCubit(repository),
    act: (c) => c.load(milk.barcode),
    expect: () => const [ProductLoading(), ProductLoaded(milk)],
  );

  blocTest<ProductCubit, ProductState>(
    'продукт из кэша помечен fromCache',
    setUp: () => when(() => repository.getProduct(milk.barcode))
        .thenAnswer((_) async => const ProductResult(product: milk, fromCache: true)),
    build: () => ProductCubit(repository),
    act: (c) => c.load(milk.barcode),
    expect: () => const [ProductLoading(), ProductLoaded(milk, fromCache: true)],
  );

  blocTest<ProductCubit, ProductState>(
    'ошибка → ProductError, retry повторяет запрос',
    setUp: () => when(() => repository.getProduct('000'))
        .thenThrow(const NotFoundFailure('000')),
    build: () => ProductCubit(repository),
    act: (c) async {
      await c.load('000');
      await c.retry();
    },
    expect: () => const [
      ProductLoading(),
      ProductError(NotFoundFailure('000')),
      ProductLoading(),
      ProductError(NotFoundFailure('000')),
    ],
    verify: (_) => verify(() => repository.getProduct('000')).called(2),
  );
}
