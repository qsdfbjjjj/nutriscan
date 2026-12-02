import 'dart:async';

import '../../core/error/failures.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/local/auth_local_data_source.dart';

/// Локальная авторизация — запасной режим, когда Firebase не настроен
/// (нет firebase_options.dart). Пароль не проверяется, вход через Google недоступен.
class LocalAuthRepository implements AuthRepository {
  LocalAuthRepository(this._local);

  final AuthLocalDataSource _local;
  final _controller = StreamController<AppUser?>.broadcast();

  @override
  AppUser? get currentUser => _local.user;

  @override
  Stream<AppUser?> authStateChanges() => _controller.stream;

  @override
  Future<AppUser> signInWithEmail({required String email, required String password}) =>
      _save(email.split('@').first, email);

  @override
  Future<AppUser> register({
    required String name,
    required String email,
    required String password,
  }) =>
      _save(name, email);

  @override
  Future<AppUser> signInWithGoogle() async =>
      throw const AuthFailure('google-unavailable');

  @override
  Future<void> signOut() async {
    await _local.clear();
    _controller.add(null);
  }

  Future<AppUser> _save(String name, String email) async {
    final normalized = email.trim().toLowerCase();
    final user = AppUser(id: normalized, name: name.trim(), email: normalized);
    await _local.saveUser(user);
    _controller.add(user);
    return user;
  }
}
