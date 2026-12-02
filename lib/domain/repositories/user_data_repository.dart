import '../entities/product.dart';

/// Пользовательские данные в облаке (Cloud Firestore):
/// избранное синхронизируется между устройствами, туда же пишется FCM-токен.
abstract interface class UserDataRepository {
  Future<List<Product>> fetchFavorites();

  Future<void> saveFavorite(Product product);

  Future<void> removeFavorite(String barcode);

  Future<void> saveFcmToken(String token);
}

/// Реализация «ничего не делать» — когда Firebase не настроен.
class NoopUserDataRepository implements UserDataRepository {
  const NoopUserDataRepository();

  @override
  Future<List<Product>> fetchFavorites() async => const [];

  @override
  Future<void> saveFavorite(Product product) async {}

  @override
  Future<void> removeFavorite(String barcode) async {}

  @override
  Future<void> saveFcmToken(String token) async {}
}
