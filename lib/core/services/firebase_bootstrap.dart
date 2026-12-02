import 'dart:ui';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

import '../../firebase_options.dart';

/// Инициализация Firebase и Crashlytics.
/// Возвращает false, если Firebase не настроен — тогда приложение
/// работает в локальном режиме и не падает.
abstract final class FirebaseBootstrap {
  static Future<bool> init() async {
    try {
      await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
    } catch (e) {
      debugPrint('Firebase отключён: $e');
      return false;
    }

    // Crashlytics нет в вебе.
    if (!kIsWeb) {
      // В debug-сборке отчёты не шлём, чтобы не засорять консоль.
      await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(!kDebugMode);
      FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;
      PlatformDispatcher.instance.onError = (error, stack) {
        FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
        return true;
      };
    }
    return true;
  }
}
