import '../entities/app_user.dart';

/// Контракт авторизации. Две реализации:
/// * FirebaseAuthRepository — Firebase Authentication (email и Google);
/// * LocalAuthRepository — запасной вариант, если Firebase не настроен
///   (запуск в Chrome без ключей, тесты).
/// Экраны и AuthCubit работают только с этим интерфейсом.
abstract interface class AuthRepository {
  AppUser? get currentUser;

  /// Поток изменений: вход, выход, истёкшая сессия.
  Stream<AppUser?> authStateChanges();

  Future<AppUser> signInWithEmail({required String email, required String password});

  Future<AppUser> register({
    required String name,
    required String email,
    required String password,
  });

  Future<AppUser> signInWithGoogle();

  Future<void> signOut();
}
