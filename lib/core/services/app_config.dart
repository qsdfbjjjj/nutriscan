/// Флаги окружения, известные после запуска.
class AppConfig {
  const AppConfig({required this.firebaseReady});

  /// Firebase инициализирован (есть firebase_options.dart и google-services.json).
  final bool firebaseReady;
}
