import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/datasources/local/auth_local_data_source.dart';
import '../../data/datasources/local/product_local_data_source.dart';
import '../../data/datasources/local/settings_local_data_source.dart';
import '../../data/datasources/native/device_info_channel.dart';
import '../../data/datasources/native/location_data_source.dart';
import '../../data/datasources/remote/open_food_facts_api.dart';
import '../../data/datasources/remote/overpass_api.dart';
import '../../data/repositories/firebase_auth_repository.dart';
import '../../data/repositories/firestore_user_data_repository.dart';
import '../../data/repositories/local_auth_repository.dart';
import '../../data/repositories/product_repository_impl.dart';
import '../../data/repositories/stores_repository_impl.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/repositories/product_repository.dart';
import '../../domain/repositories/stores_repository.dart';
import '../../domain/repositories/user_data_repository.dart';
import '../../presentation/auth/auth_cubit.dart';
import '../../presentation/favorites/favorites_cubit.dart';
import '../../presentation/history/history_cubit.dart';
import '../../presentation/home/popular_cubit.dart';
import '../../presentation/product/product_cubit.dart';
import '../../presentation/search/search_bloc.dart';
import '../../presentation/settings/settings_provider.dart';
import '../../presentation/stores/stores_cubit.dart';
import '../services/app_config.dart';
import '../services/crash_reporter.dart';
import '../services/push_notification_service.dart';

/// Service locator (get_it) — контейнер зависимостей.
/// Классы получают зависимости через конструктор, а собираются они здесь, в одном месте.
final sl = GetIt.instance;

/// Общий ключ для SnackBar вне контекста экрана (push-уведомления).
final scaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();

/// [firebaseReady] — удалось ли инициализировать Firebase.
/// Если нет, подставляются локальные реализации тех же интерфейсов.
Future<void> initDependencies({required bool firebaseReady}) async {
  // ---------- Внешние зависимости ----------
  final prefs = await SharedPreferences.getInstance();
  await Hive.initFlutter();
  final boxes = {
    for (final name in HiveBoxes.all) name: await Hive.openBox<String>(name),
  };

  sl
    ..registerSingleton(AppConfig(firebaseReady: firebaseReady))
    ..registerSingleton<SharedPreferences>(prefs)
    ..registerLazySingleton<Dio>(OpenFoodFactsApi.createDio)

    // ---------- Data: источники данных ----------
    ..registerLazySingleton(() => OpenFoodFactsApi(sl()))
    ..registerLazySingleton(OverpassApi.new)
    ..registerLazySingleton(() => const LocationDataSource())
    ..registerLazySingleton(() => const DeviceInfoChannel())
    ..registerLazySingleton(
      () => ProductLocalDataSource(
        products: boxes[HiveBoxes.products]!,
        searches: boxes[HiveBoxes.searches]!,
        favorites: boxes[HiveBoxes.favorites]!,
        history: boxes[HiveBoxes.history]!,
      ),
    )
    ..registerLazySingleton(() => SettingsLocalDataSource(sl()))
    ..registerLazySingleton(() => AuthLocalDataSource(sl()))

    // ---------- Data: репозитории (регистрируем по интерфейсу домена) ----------
    ..registerLazySingleton<ProductRepository>(
      () => ProductRepositoryImpl(remote: sl(), local: sl()),
    )
    ..registerLazySingleton<StoresRepository>(() => StoresRepositoryImpl(sl()));

  if (firebaseReady) {
    sl
      ..registerLazySingleton(() => FirebaseAuth.instance)
      ..registerLazySingleton(() => FirebaseFirestore.instance)
      ..registerLazySingleton<AuthRepository>(() => FirebaseAuthRepository(sl()))
      ..registerLazySingleton<UserDataRepository>(
        () => FirestoreUserDataRepository(sl(), sl()),
      )
      ..registerLazySingleton(
        () => PushNotificationService(
          FirebaseMessaging.instance,
          sl(),
          scaffoldMessengerKey,
        ),
      );
  } else {
    sl
      ..registerLazySingleton<AuthRepository>(() => LocalAuthRepository(sl()))
      ..registerLazySingleton<UserDataRepository>(() => const NoopUserDataRepository());
  }

  sl
    ..registerLazySingleton(
      () => CrashReporter(enabled: CrashReporter.supported(firebaseReady)),
    )

    // ---------- Presentation ----------
    ..registerLazySingleton(() => SettingsProvider(sl()))
    ..registerLazySingleton(() => AuthCubit(sl()))
    ..registerFactory(() => SearchBloc(sl()))
    ..registerFactory(() => ProductCubit(sl()))
    ..registerFactory(() => FavoritesCubit(sl(), sl()))
    ..registerFactory(() => HistoryCubit(sl()))
    ..registerFactory(() => PopularCubit(sl()))
    ..registerFactory(() => StoresCubit(sl(), sl()));
}
