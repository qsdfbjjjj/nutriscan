// ЗАГЛУШКА. Этот файл перезапишет команда
//   flutterfire configure --project=<ваш-firebase-проект>
// (см. docs/SETUP_RU.md). Пока он не сгенерирован, приложение работает
// в локальном режиме: вход без пароля, избранное только на устройстве.
import 'package:firebase_core/firebase_core.dart';

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform => throw UnsupportedError(
        'Firebase не настроен: запустите flutterfire configure',
      );
}
