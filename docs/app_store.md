# Публикация в App Store — шаги (без обязательной загрузки)

1. Apple Developer Program ($99/год), Mac с Xcode.
2. `flutterfire configure --platforms=ios` → `GoogleService-Info.plist`;
   в Firebase добавить iOS-приложение, для push — загрузить APNs-ключ (.p8).
3. Xcode → Runner → Signing & Capabilities: Team, Bundle ID `com.nutriscan.nutriscan`,
   capabilities **Push Notifications** и **Background Modes → Remote notifications**.
4. Info.plist уже содержит описания доступа к камере и геопозиции
   (NSCameraUsageDescription, NSLocationWhenInUseUsageDescription).
5. Ключ Google Maps для iOS — в `AppDelegate.swift`: `GMSServices.provideAPIKey("...")`.
6. `flutter build ipa --release --obfuscate --split-debug-info=build/symbols`.
7. Загрузка: Xcode Organizer или Transporter → App Store Connect.
8. App Store Connect: описание, скриншоты 6.7" и 5.5", политика конфиденциальности (URL),
   анкета App Privacy (email, идентификаторы, данные о сбоях) → TestFlight → Submit for Review.
