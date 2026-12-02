import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/error/failures.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';

class AuthState extends Equatable {
  const AuthState({this.user, this.isLoading = false, this.errorCode});

  final AppUser? user;
  final bool isLoading;

  /// Код последней ошибки входа (для сообщения на экране).
  final String? errorCode;

  bool get isAuthenticated => user != null;

  @override
  List<Object?> get props => [user, isLoading, errorCode];
}

/// Состояние авторизации. На него подписан GoRouter (redirect).
class AuthCubit extends Cubit<AuthState> {
  AuthCubit(this._repository) : super(AuthState(user: _repository.currentUser)) {
    // Firebase может сам разлогинить (истёк токен, удалён аккаунт).
    _subscription = _repository.authStateChanges().listen((user) {
      if (user != state.user) emit(AuthState(user: user));
    });
  }

  final AuthRepository _repository;
  late final StreamSubscription<AppUser?> _subscription;

  Future<void> signIn({required String email, required String password}) =>
      _run(() => _repository.signInWithEmail(email: email, password: password));

  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) =>
      _run(() => _repository.register(name: name, email: email, password: password));

  Future<void> signInWithGoogle() => _run(_repository.signInWithGoogle);

  Future<void> signOut() async {
    await _repository.signOut();
    emit(const AuthState());
  }

  Future<void> _run(Future<AppUser> Function() action) async {
    emit(AuthState(user: state.user, isLoading: true));
    try {
      final user = await action();
      emit(AuthState(user: user));
    } on AuthFailure catch (e) {
      emit(AuthState(user: state.user, errorCode: e.code));
    } catch (_) {
      emit(AuthState(user: state.user, errorCode: 'unknown'));
    }
  }

  @override
  Future<void> close() {
    _subscription.cancel();
    return super.close();
  }
}
