import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'core/di/injector.dart';
import 'core/router/app_router.dart';
import 'core/services/push_notification_service.dart';
import 'core/theme/app_theme.dart';
import 'presentation/auth/auth_cubit.dart';
import 'presentation/favorites/favorites_cubit.dart';
import 'presentation/history/history_cubit.dart';
import 'presentation/settings/settings_provider.dart';

/// Корневой виджет.
///
/// Provider отвечает за простые настройки (тема, язык),
/// BLoC/Cubit — за основную логику приложения.
class NutriScanApp extends StatefulWidget {
  const NutriScanApp({super.key});

  @override
  State<NutriScanApp> createState() => _NutriScanAppState();
}

class _NutriScanAppState extends State<NutriScanApp> {
  // Роутер создаётся один раз, иначе при каждой перестройке сбрасывалась бы навигация.
  late final AuthCubit _authCubit = sl<AuthCubit>();
  late final GoRouter _router = createRouter(_authCubit);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<SettingsProvider>.value(
          value: sl<SettingsProvider>(),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<AuthCubit>.value(value: _authCubit),
          BlocProvider<FavoritesCubit>(
            create: (_) => sl<FavoritesCubit>()..load(),
          ),
          BlocProvider<HistoryCubit>(
            create: (_) => sl<HistoryCubit>()..load(),
          ),
        ],
        child: _AuthSideEffects(
          child: Consumer<SettingsProvider>(
            builder: (context, settings, _) => MaterialApp.router(
              title: 'NutriScan',
              debugShowCheckedModeBanner: false,
              scaffoldMessengerKey: scaffoldMessengerKey,
              theme: AppTheme.light,
              darkTheme: AppTheme.dark,
              themeMode: settings.themeMode,
              routerConfig: _router,
            ),
          ),
        ),
      ),
    );
  }
}

/// Что делать при входе и выходе: синхронизировать избранное с Firestore
/// и включить push-уведомления.
class _AuthSideEffects extends StatefulWidget {
  const _AuthSideEffects({required this.child});

  final Widget child;

  @override
  State<_AuthSideEffects> createState() => _AuthSideEffectsState();
}

class _AuthSideEffectsState extends State<_AuthSideEffects> {
  PushNotificationService? get _push =>
      sl.isRegistered<PushNotificationService>() ? sl<PushNotificationService>() : null;

  @override
  void initState() {
    super.initState();
    // Пользователь мог уже быть залогинен с прошлого запуска.
    if (context.read<AuthCubit>().state.isAuthenticated) _onSignedIn();
  }

  void _onSignedIn() {
    context.read<FavoritesCubit>().syncWithCloud();
    _push?.start();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
      listenWhen: (prev, next) => prev.isAuthenticated != next.isAuthenticated,
      listener: (context, state) {
        if (state.isAuthenticated) {
          _onSignedIn();
        } else {
          _push?.stop();
        }
      },
      child: widget.child,
    );
  }
}
