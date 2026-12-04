import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:nutriscan/data/datasources/local/product_local_data_source.dart';
import 'package:nutriscan/domain/entities/product.dart';
import 'package:nutriscan/domain/entities/search_result.dart';

void main() {
  late Directory dir;
  late ProductLocalDataSource local;

  const milk = Product(barcode: '111', name: 'Молоко', brand: 'Food Master');
  const kefir = Product(barcode: '222', name: 'Кефир');

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('hive_test');
    Hive.init(dir.path);
    local = ProductLocalDataSource(
      products: await Hive.openBox<String>(HiveBoxes.products),
      searches: await Hive.openBox<String>(HiveBoxes.searches),
      favorites: await Hive.openBox<String>(HiveBoxes.favorites),
      history: await Hive.openBox<String>(HiveBoxes.history),
    );
  });

  tearDown(() async {
    await Hive.deleteFromDisk();
    await dir.delete(recursive: true);
  });

  test('кэш продукта: сохраняет и читает', () async {
    expect(local.getCachedProduct('111'), isNull);
    await local.cacheProduct(milk);
    expect(local.getCachedProduct('111'), milk);
  });

  test('кэш поиска: ключ не зависит от регистра и пробелов', () async {
    await local.cacheSearch(
      'Молоко',
      const SearchResult(products: [milk, kefir], page: 2, hasMore: true),
    );
    final cached = local.getCachedSearch('  молоко ', 2);
    expect(cached, isNotNull);
    expect(cached!.products, [milk, kefir]);
    expect(cached.hasMore, isTrue);
    expect(cached.fromCache, isTrue);
    expect(local.getCachedSearch('молоко', 1), isNull);
  });

  test('избранное: добавление и удаление', () async {
    await local.addFavorite(milk);
    await local.addFavorite(kefir);
    expect(local.isFavorite('111'), isTrue);
    expect(local.getFavorites(), containsAll([milk, kefir]));

    await local.removeFavorite('111');
    expect(local.isFavorite('111'), isFalse);
    expect(local.getFavorites(), [kefir]);
  });

  test('история: новые сверху, без дублей, очистка', () async {
    await local.addToHistory(milk);
    await Future<void>.delayed(const Duration(milliseconds: 2));
    await local.addToHistory(kefir);
    await Future<void>.delayed(const Duration(milliseconds: 2));
    await local.addToHistory(milk);

    expect(local.getHistory(), [milk, kefir]);

    await local.clearHistory();
    expect(local.getHistory(), isEmpty);
  });

  test('история ограничена historyLimit записями', () async {
    for (var i = 0; i < ProductLocalDataSource.historyLimit + 3; i++) {
      await local.addToHistory(Product(barcode: '$i', name: 'P$i'));
      await Future<void>.delayed(const Duration(milliseconds: 1));
    }
    final history = local.getHistory();
    expect(history.length, ProductLocalDataSource.historyLimit);
    expect(history.first.barcode, '${ProductLocalDataSource.historyLimit + 2}');
  });
}
