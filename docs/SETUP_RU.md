# Что нужно сделать руками

Код недель 8–14 готов. Ниже — то, что требует вашего аккаунта, ключей или устройства.
Пока шаги 1–2 не выполнены, приложение работает в **локальном режиме** (вход без пароля,
избранное только на телефоне) — оно запускается и тесты проходят.

## 1. Firebase (неделя 8)

1. https://console.firebase.google.com → **Add project** → `nutriscan`.
2. Установить CLI (один раз):
   ```
   npm install -g firebase-tools
   dart pub global activate flutterfire_cli
   firebase login
   ```
3. В папке проекта: `flutterfire configure --project=<id-проекта> --platforms=android,web`
   — создаст `lib/firebase_options.dart` (заменит заглушку) и `android/app/google-services.json`.
4. **Authentication → Sign-in method**: включить **Email/Password** и **Google**.
5. Для входа через Google на Android добавить SHA-1 в настройки Android-приложения в Firebase:
   ```
   cd android
   gradlew signingReport
   ```
   (SHA-1 из debug и из release-ключа, после шага 5). Затем снова `flutterfire configure`.
6. **Firestore Database → Create database** (production mode), затем правила:
   `firebase deploy --only firestore:rules` (или вставить `firestore.rules` в консоль → Rules).
7. Проверка push: запустить приложение на телефоне, войти, в логе найти `FCM token: ...`,
   **Messaging → New campaign → Send test message** → вставить токен.

## 2. Google Maps (неделя 9)

1. https://console.cloud.google.com → тот же проект → **APIs & Services → Library** →
   включить **Maps SDK for Android** и **Maps JavaScript API**.
2. **Credentials → Create credentials → API key**.
3. Android: в `android/local.properties` добавить строку `MAPS_API_KEY=ваш_ключ`
   (файл не попадает в git).
4. Web: в `web/index.html` заменить `YOUR_MAPS_API_KEY`.

Магазины берутся из OpenStreetMap — ключ для этого не нужен.

## 3. Platform Channel и камера (неделя 11)

Проверяются **на реальном Android-телефоне**: Настройки → «Устройство» (модель и заряд
из Kotlin), кнопка сканера на главной.

## 4. CI (неделя 12)

После push во вкладке **Actions** на GitHub появится пайплайн *CI*. Зелёная галочка
и артефакты `nutriscan-apk`, `coverage` — результат недели. Скриншот вкладки — в отчёт.

## 5. Release-подпись (неделя 14)

```
keytool -genkey -v -keystore C:\src\nutriscan-upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```
Создать `android/key.properties`:
```
storePassword=пароль
keyPassword=пароль
keyAlias=upload
storeFile=C:\\src\\nutriscan-upload.jks
```
Затем `dart run flutter_launcher_icons`, `dart run flutter_native_splash:create`
и `BUILD_RELEASE.bat`. Keystore и пароли **не коммитить** и не терять.

Crashlytics: установить release-APK, Настройки → «Отправить тестовый отчёт» (и/или
«Тестовое падение», затем перезапустить приложение) → через несколько минут отчёт
появится в Firebase → Crashlytics. Скриншот — в отчёт.

Google Play: если нет аккаунта разработчика — Firebase → **App Distribution** → загрузить
APK/AAB, добавить себя тестировщиком. Материалы — `docs/store/`.

## 6. DevTools (неделя 10)

1. `flutter run --profile` на телефоне → в консоли ссылка на DevTools.
2. Поиск → «молоко» → прокрутить 5 страниц.
3. Скриншоты вкладок **Performance** (frame time) и **Memory** сохранить
   в `docs/devtools/before_*.png`.
4. Для сравнения «до» можно временно убрать `memCacheWidth` в
   `lib/core/widgets/product_widgets.dart`, повторить и сохранить `after_*.png` с ним.
