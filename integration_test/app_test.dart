import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:nutriscan/app.dart';
import 'package:nutriscan/core/di/injector.dart';
import 'package:nutriscan/domain/entities/product.dart';
import 'package:nutriscan/domain/entities/search_result.dart';
import 'package:nutriscan/domain/repositories/auth_repository.dart';
import 'package:nutriscan/domain/repositories/product_repository.dart';

/// Сквозной сценарий: вход → ввод штрихкода → карточка → в избранное → вкладка «Избранное».
/// Сеть подменена фейковым репозиторием, чтобы тест не зависел от Open Food Facts.
///
/// Запуск на устройстве/эмуляторе:  flutter test integration_test
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('вход, поиск по штрихкоду и добавление в избранное', (tester) async {
    await initDependencies(firebaseReady: false);
    sl
      ..unregister<ProductRepository>()
      ..registerLazySingleton<ProductRepository>(_FakeProductRepository.new);
    await sl<AuthRepository>().signOut();

    await tester.pumpWidget(const NutriScanApp());
    await tester.pumpAndSettle();

    // 1. Экран входа
    await tester.enterText(find.byKey(const Key('login_email')), 'test@nutriscan.kz');
    await tester.enterText(find.byKey(const Key('login_password')), 'secret1');
    await tester.tap(find.byKey(const Key('login_submit')));
    await tester.pumpAndSettle();

    // 2. Главная: вводим штрихкод
    expect(find.byKey(const Key('barcode_field')), findsOneWidget);
    await tester.enterText(find.byKey(const Key('barcode_field')), '4870055002689');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    // 3. Карточка продукта
    expect(find.text('Молоко Lactel'), findsWidgets);
    await tester.tap(find.byIcon(Icons.star_outline).first);
    await tester.pumpAndSettle();
    expect(find.text('Добавлено в избранное'), findsOneWidget);

    // 4. Назад и вкладка «Избранное»
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Избранное').last);
    await tester.pumpAndSettle();
    expect(find.text('Молоко Lactel'), findsOneWidget);
  });
}

class _FakeProductRepository implements ProductRepository {
  static const _milk = Product(barcode: '4870055002689', name: 'Молоко Lactel', nutriScore: 'b');
  final _favorites = <Product>[];
  final _history = <Product>[];

  @override
  Future<ProductResult> getProduct(String barcode) async =>
      const ProductResult(product: _milk);

  @override
  Future<SearchResult> search(String query, {int page = 1, bool kazakhstanOnly = false}) async =>
      const SearchResult(products: [_milk], page: 1, hasMore: false);

  @override
  Future<SearchResult> getPopularInKazakhstan() async =>
      const SearchResult(products: [_milk], page: 1, hasMore: false);

  @override
  List<Product> getFavorites() => List.of(_favorites);

  @override
  bool isFavorite(String barcode) => _favorites.any((p) => p.barcode == barcode);

  @override
  Future<void> toggleFavorite(Product product) async => isFavorite(product.barcode)
      ? _favorites.removeWhere((p) => p.barcode == product.barcode)
      : _favorites.add(product);

  @override
  List<Product> getHistory() => List.of(_history);

  @override
  Future<void> addToHistory(Product product) async => _history.insert(0, product);

  @override
  Future<void> clearHistory() async => _history.clear();
}
