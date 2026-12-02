import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'app.dart';
import 'core/di/injector.dart';
import 'core/services/firebase_bootstrap.dart';
import 'core/services/push_notification_service.dart';

// Точка входа: Firebase (если настроен) → зависимости (SharedPreferences, Hive, DI)
// → запуск приложения.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final firebaseReady = await FirebaseBootstrap.init();
  if (firebaseReady && !kIsWeb) {
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
  }
  await initDependencies(firebaseReady: firebaseReady);
  runApp(const NutriScanApp());
}
