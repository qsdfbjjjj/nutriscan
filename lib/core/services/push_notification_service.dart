import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../domain/repositories/user_data_repository.dart';

/// Обработчик push в фоне: должен быть функцией верхнего уровня.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Уведомление с блоком notification Android покажет сам.
  debugPrint('Push в фоне: ${message.messageId}');
}

/// Firebase Cloud Messaging: разрешение, токен (сохраняется в Firestore),
/// показ сообщений, пришедших при открытом приложении.
class PushNotificationService {
  PushNotificationService(this._messaging, this._userData, this._messengerKey);

  final FirebaseMessaging _messaging;
  final UserDataRepository _userData;
  final GlobalKey<ScaffoldMessengerState> _messengerKey;

  StreamSubscription<RemoteMessage>? _onMessage;
  StreamSubscription<String>? _onToken;

  /// Вызывается после входа пользователя.
  Future<void> start() async {
    try {
      final settings = await _messaging.requestPermission();
      if (settings.authorizationStatus == AuthorizationStatus.denied) return;

      final token = await _messaging.getToken();
      debugPrint('FCM token: $token'); // для отправки тестового push из консоли
      if (token != null) await _userData.saveFcmToken(token);

      _onToken ??= _messaging.onTokenRefresh.listen(_userData.saveFcmToken);
      _onMessage ??= FirebaseMessaging.onMessage.listen(_showInApp);
    } catch (e) {
      // В вебе без VAPID-ключа или без Google Play Services — просто без push.
      debugPrint('FCM недоступен: $e');
    }
  }

  void _showInApp(RemoteMessage message) {
    final n = message.notification;
    if (n == null) return;
    _messengerKey.currentState?.showSnackBar(
      SnackBar(
        content: Text([n.title, n.body].whereType<String>().join('\n')),
        duration: const Duration(seconds: 5),
      ),
    );
  }

  Future<void> stop() async {
    await _onMessage?.cancel();
    await _onToken?.cancel();
    _onMessage = null;
    _onToken = null;
  }
}
