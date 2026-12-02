import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/product.dart';
import '../../domain/repositories/product_repository.dart';
import '../../domain/repositories/user_data_repository.dart';

/// Избранное. Локально — Hive (работает без интернета),
/// в облаке — Cloud Firestore (синхронизация между устройствами).
class FavoritesCubit extends Cubit<List<Product>> {
  FavoritesCubit(this._repository, [this._cloud = const NoopUserDataRepository()])
      : super(const []);

  final ProductRepository _repository;
  final UserDataRepository _cloud;

  void load() => emit(_repository.getFavorites());

  bool isFavorite(String barcode) => state.any((p) => p.barcode == barcode);

  /// Возвращает true, если продукт добавлен, и false, если удалён.
  Future<bool> toggle(Product product) async {
    final wasFavorite = isFavorite(product.barcode);
    await _repository.toggleFavorite(product);
    load();
    // Облако — без ожидания: при отсутствии сети Firestore сам отправит позже.
    _safe(() => wasFavorite
        ? _cloud.removeFavorite(product.barcode)
        : _cloud.saveFavorite(product));
    return !wasFavorite;
  }

  /// После входа: подтягиваем избранное из Firestore и отправляем туда локальное.
  Future<void> syncWithCloud() async {
    try {
      final remote = await _cloud.fetchFavorites();
      final remoteCodes = remote.map((p) => p.barcode).toSet();
      final localCodes = state.map((p) => p.barcode).toSet();
      for (final p in remote) {
        if (!localCodes.contains(p.barcode)) await _repository.toggleFavorite(p);
      }
      for (final p in state) {
        if (!remoteCodes.contains(p.barcode)) await _cloud.saveFavorite(p);
      }
      load();
    } catch (e) {
      debugPrint('Синхронизация избранного не удалась: $e');
    }
  }

  void _safe(Future<void> Function() action) {
    action().catchError((Object e) => debugPrint('Firestore: $e'));
  }
}
