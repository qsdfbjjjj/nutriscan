import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nutriscan/core/error/failures.dart';
import 'package:nutriscan/core/widgets/product_widgets.dart';
import 'package:nutriscan/data/datasources/local/settings_local_data_source.dart';
import 'package:nutriscan/domain/entities/app_user.dart';
import 'package:nutriscan/presentation/auth/auth_cubit.dart';
import 'package:nutriscan/presentation/auth/login_screen.dart';
import 'package:nutriscan/presentation/settings/settings_provider.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/fakes.dart';

void main() {
  late MockAuthRepository authRepository;
  late SettingsProvider settings;

  const user = AppUser(id: 'u1', name: 'Даниял', email: 'd@mail.com');

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    settings = SettingsProvider(SettingsLocalDataSource(prefs));
    authRepository = MockAuthRepository();
    when(() => authRepository.currentUser).thenReturn(null);
    when(() => authRepository.authStateChanges()).thenAnswer((_) => const Stream.empty());
  });

  Widget wrap(Widget child) => ChangeNotifierProvider.value(
        value: settings,
        child: BlocProvider(
          create: (_) => AuthCubit(authRepository),
          child: MaterialApp(home: child),
        ),
      );

  testWidgets('Логин: пустая форма показывает ошибки валидации', (tester) async {
    await tester.pumpWidget(wrap(const LoginScreen()));

    await tester.tap(find.byKey(const Key('login_submit')));
    await tester.pump();

    expect(find.text('Введите корректный email'), findsOneWidget);
    expect(find.text('Пароль — не меньше 6 символов'), findsOneWidget);
    verifyNever(
      () => authRepository.signInWithEmail(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    );
  });

  testWidgets('Логин: корректные данные вызывают signInWithEmail', (tester) async {
    when(() => authRepository.signInWithEmail(email: 'd@mail.com', password: 'secret1'))
        .thenAnswer((_) async => user);

    await tester.pumpWidget(wrap(const LoginScreen()));
    await tester.enterText(find.byKey(const Key('login_email')), 'd@mail.com');
    await tester.enterText(find.byKey(const Key('login_password')), 'secret1');
    await tester.tap(find.byKey(const Key('login_submit')));
    await tester.pump();

    verify(() => authRepository.signInWithEmail(email: 'd@mail.com', password: 'secret1'))
        .called(1);
  });

  testWidgets('Регистрация: появляется поле имени и вызывается register', (tester) async {
    when(() => authRepository.register(
          name: 'Даниял',
          email: 'd@mail.com',
          password: 'secret1',
        )).thenAnswer((_) async => user);

    await tester.pumpWidget(wrap(const LoginScreen()));
    expect(find.byKey(const Key('login_name')), findsNothing);

    await tester.tap(find.byKey(const Key('login_toggle')));
    await tester.pump();
    expect(find.byKey(const Key('login_name')), findsOneWidget);

    await tester.enterText(find.byKey(const Key('login_name')), 'Даниял');
    await tester.enterText(find.byKey(const Key('login_email')), 'd@mail.com');
    await tester.enterText(find.byKey(const Key('login_password')), 'secret1');
    await tester.tap(find.byKey(const Key('login_submit')));
    await tester.pump();

    verify(() => authRepository.register(
          name: 'Даниял',
          email: 'd@mail.com',
          password: 'secret1',
        )).called(1);
  });

  testWidgets('Логин: ошибка Firebase показывается в SnackBar', (tester) async {
    when(() => authRepository.signInWithEmail(
          email: any(named: 'email'),
          password: any(named: 'password'),
        )).thenThrow(const AuthFailure('wrong-password'));

    await tester.pumpWidget(wrap(const LoginScreen()));
    await tester.enterText(find.byKey(const Key('login_email')), 'd@mail.com');
    await tester.enterText(find.byKey(const Key('login_password')), 'secret1');
    await tester.tap(find.byKey(const Key('login_submit')));
    await tester.pumpAndSettle();

    expect(find.text('Неверный email или пароль'), findsOneWidget);
  });

  testWidgets('Кнопка Google вызывает signInWithGoogle', (tester) async {
    final completer = Completer<AppUser>();
    when(() => authRepository.signInWithGoogle()).thenAnswer((_) => completer.future);

    await tester.pumpWidget(wrap(const LoginScreen()));
    await tester.tap(find.byKey(const Key('login_google')));
    await tester.pump();

    verify(() => authRepository.signInWithGoogle()).called(1);
    completer.complete(user);
  });

  testWidgets('NutriScoreBadge показывает букву оценки', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: NutriScoreBadge(grade: 'b'))),
    );
    expect(find.text('B'), findsOneWidget);
  });
}
