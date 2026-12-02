import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nutriscan/core/error/failures.dart';
import 'package:nutriscan/domain/entities/app_user.dart';
import 'package:nutriscan/presentation/auth/auth_cubit.dart';

import '../../helpers/fakes.dart';

void main() {
  late MockAuthRepository repository;
  late StreamController<AppUser?> changes;

  const user = AppUser(id: 'u1', name: 'Даниял', email: 'd@mail.com');

  setUp(() {
    repository = MockAuthRepository();
    changes = StreamController<AppUser?>.broadcast();
    when(() => repository.currentUser).thenReturn(null);
    when(() => repository.authStateChanges()).thenAnswer((_) => changes.stream);
  });

  tearDown(() => changes.close());

  test('начальное состояние берётся из currentUser', () {
    when(() => repository.currentUser).thenReturn(user);
    expect(AuthCubit(repository).state, const AuthState(user: user));
  });

  blocTest<AuthCubit, AuthState>(
    'signIn: loading → пользователь',
    setUp: () => when(() => repository.signInWithEmail(email: 'd@mail.com', password: '123456'))
        .thenAnswer((_) async => user),
    build: () => AuthCubit(repository),
    act: (c) => c.signIn(email: 'd@mail.com', password: '123456'),
    expect: () => const [AuthState(isLoading: true), AuthState(user: user)],
  );

  blocTest<AuthCubit, AuthState>(
    'signIn с ошибкой: код ошибки в состоянии',
    setUp: () => when(() => repository.signInWithEmail(
          email: any(named: 'email'),
          password: any(named: 'password'),
        )).thenThrow(const AuthFailure('wrong-password')),
    build: () => AuthCubit(repository),
    act: (c) => c.signIn(email: 'd@mail.com', password: 'bad'),
    expect: () => const [AuthState(isLoading: true), AuthState(errorCode: 'wrong-password')],
  );

  blocTest<AuthCubit, AuthState>(
    'неизвестная ошибка → errorCode unknown',
    setUp: () => when(() => repository.signInWithGoogle()).thenThrow(Exception('boom')),
    build: () => AuthCubit(repository),
    act: (c) => c.signInWithGoogle(),
    expect: () => const [AuthState(isLoading: true), AuthState(errorCode: 'unknown')],
  );

  blocTest<AuthCubit, AuthState>(
    'register передаёт имя',
    setUp: () => when(() => repository.register(
          name: 'Даниял',
          email: 'd@mail.com',
          password: '123456',
        )).thenAnswer((_) async => user),
    build: () => AuthCubit(repository),
    act: (c) => c.register(name: 'Даниял', email: 'd@mail.com', password: '123456'),
    expect: () => const [AuthState(isLoading: true), AuthState(user: user)],
  );

  blocTest<AuthCubit, AuthState>(
    'signOut очищает пользователя',
    setUp: () {
      when(() => repository.currentUser).thenReturn(user);
      when(() => repository.signOut()).thenAnswer((_) async {});
    },
    build: () => AuthCubit(repository),
    act: (c) => c.signOut(),
    expect: () => const [AuthState()],
  );

  blocTest<AuthCubit, AuthState>(
    'выход со стороны Firebase (поток authStateChanges)',
    setUp: () => when(() => repository.currentUser).thenReturn(user),
    build: () => AuthCubit(repository),
    act: (_) => changes.add(null),
    expect: () => const [AuthState()],
  );
}
