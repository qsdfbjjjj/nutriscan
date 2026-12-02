import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

/// Обёртка над Crashlytics, чтобы экраны не зависели от Firebase напрямую.
class CrashReporter {
  const CrashReporter({required this.enabled});

  /// false — Firebase не настроен или это веб.
  final bool enabled;

  /// Тестовый отчёт без падения приложения (неделя 14: проверка Crashlytics).
  Future<void> sendTestReport() async {
    if (!enabled) return;
    await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(true);
    await FirebaseCrashlytics.instance.recordError(
      Exception('NutriScan: тестовый отчёт Crashlytics'),
      StackTrace.current,
      reason: 'Кнопка «Тестовый отчёт» в настройках',
    );
  }

  /// Принудительное падение — для проверки fatal-отчёта.
  void crash() {
    if (enabled) FirebaseCrashlytics.instance.crash();
  }

  static bool supported(bool firebaseReady) => firebaseReady && !kIsWeb;
}
