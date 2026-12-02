import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../../presentation/settings/settings_provider.dart';
import '../error/failures.dart';

/// Строки интерфейса на двух языках. Язык выбирается в настройках
/// и хранится в SharedPreferences.
class AppStrings {
  const AppStrings(this.languageCode);

  final String languageCode;

  bool get _ru => languageCode == 'ru';
  String _t(String ru, String en) => _ru ? ru : en;

  // Навигация
  String get home => _t('Главная', 'Home');
  String get search => _t('Поиск', 'Search');
  String get favorites => _t('Избранное', 'Favorites');
  String get history => _t('История', 'History');
  String get stores => _t('Магазины', 'Stores');
  String get settings => _t('Настройки', 'Settings');

  // Вход
  String get loginTitle => _t('Добро пожаловать в NutriScan', 'Welcome to NutriScan');
  String get loginSubtitle =>
      _t('Узнайте состав и пищевую ценность продуктов по штрихкоду',
          'Check ingredients and nutrition facts by barcode');
  String get name => _t('Имя', 'Name');
  String get email => 'Email';
  String get signIn => _t('Войти', 'Sign in');
  String get signOut => _t('Выйти', 'Sign out');
  String get nameRequired => _t('Введите имя', 'Enter your name');
  String get emailInvalid => _t('Введите корректный email', 'Enter a valid email');
  String get password => _t('Пароль', 'Password');
  String get passwordShort =>
      _t('Пароль — не меньше 6 символов', 'Password must be at least 6 characters');
  String get register => _t('Зарегистрироваться', 'Create account');
  String get signInGoogle => _t('Войти через Google', 'Continue with Google');
  String get noAccount => _t('Нет аккаунта? Регистрация', 'No account? Sign up');
  String get haveAccount => _t('Уже есть аккаунт? Войти', 'Have an account? Sign in');

  String authError(String code) => switch (code) {
        'invalid-email' => emailInvalid,
        'user-not-found' || 'wrong-password' || 'invalid-credential' =>
          _t('Неверный email или пароль', 'Wrong email or password'),
        'email-already-in-use' =>
          _t('Этот email уже зарегистрирован', 'This email is already registered'),
        'weak-password' => passwordShort,
        'network-request-failed' => networkError,
        'too-many-requests' =>
          _t('Слишком много попыток, подождите', 'Too many attempts, try later'),
        'google-unavailable' => _t(
            'Вход через Google работает после настройки Firebase',
            'Google sign-in requires Firebase setup'),
        _ => _t('Не удалось войти, попробуйте ещё раз', 'Sign-in failed, try again'),
      };

  // Главная
  String hello(String name) => _t('Привет, $name!', 'Hi, $name!');
  String get barcodeHint => _t('Штрихкод (8–14 цифр)', 'Barcode (8–14 digits)');
  String get barcodeInvalid =>
      _t('Штрихкод — это от 8 до 14 цифр', 'Barcode must be 8–14 digits');
  String get open => _t('Открыть', 'Open');
  String get tryExamples => _t('Попробуйте примеры:', 'Try examples:');
  String get recent => _t('Недавно просмотренные', 'Recently viewed');
  String get noRecent =>
      _t('Вы ещё ничего не смотрели', 'You have not viewed anything yet');
  String get scannedCount => _t('Просмотрено', 'Viewed');
  String get favoritesCount => _t('В избранном', 'Favorites');
  String get scan => _t('Сканировать', 'Scan');
  String get scanTitle => _t('Сканер штрихкода', 'Barcode scanner');
  String get scanHint =>
      _t('Наведите камеру на штрихкод продукта', 'Point the camera at the barcode');
  String get torch => _t('Фонарик', 'Torch');
  String get switchCamera => _t('Сменить камеру', 'Switch camera');
  String get cameraError => _t(
      'Камера недоступна. Разрешите доступ к камере или введите штрихкод вручную',
      'Camera unavailable. Allow camera access or enter the barcode manually');
  String get scannerHint =>
      _t('Или отсканируйте штрихкод камерой — кнопка справа вверху',
          'Or scan the barcode with the camera — button at the top right');

  String get popularKz => _t('Популярное в Казахстане', 'Popular in Kazakhstan');
  String get popularKzHint =>
      _t('Казахстанские продукты (штрихкод 487…)', 'Made in Kazakhstan (barcode 487…)');
  String get popularError =>
      _t('Не удалось загрузить подборку', 'Could not load the selection');
  String get madeInKz => _t('Сделано в Казахстане', 'Made in Kazakhstan');

  // Поиск
  String get searchHint => _t('Название продукта, например «молоко»', 'Product name, e.g. "milk"');
  String get searchStart => _t('Начните вводить название продукта', 'Start typing a product name');
  String get nothingFound => _t('Ничего не найдено', 'Nothing found');
  String get nothingFoundKz => _t(
      'В Казахстане ничего не найдено.\nПопробуйте выключить фильтр или написать название по-английски',
      'Nothing found in Kazakhstan.\nTry turning off the filter or searching in English');
  String get kzOnly => _t('Только Казахстан', 'Kazakhstan only');
  String get offlineData =>
      _t('Нет сети — показаны сохранённые данные', 'Offline — showing saved data');

  // Продукт
  String get product => _t('Продукт', 'Product');
  String get noName => _t('Без названия', 'Unnamed product');
  String get nutritionPer100 => _t('Пищевая ценность на 100 г', 'Nutrition per 100 g');
  String get kcal => _t('Калорийность', 'Energy');
  String get proteins => _t('Белки', 'Protein');
  String get fat => _t('Жиры', 'Fat');
  String get carbs => _t('Углеводы', 'Carbohydrates');
  String get sugars => _t('Сахара', 'Sugars');
  String get salt => _t('Соль', 'Salt');
  String get noNutrition => _t('Нет данных о пищевой ценности', 'No nutrition data');
  String get allergens => _t('Аллергены', 'Allergens');
  String get noAllergens => _t('Аллергены не указаны', 'No allergens listed');
  String get ingredients => _t('Состав', 'Ingredients');
  String get noIngredients => _t('Состав не указан', 'No ingredients listed');
  String get nutriScore => 'Nutri-Score';
  String get noScore => _t('нет оценки', 'not rated');
  String get addedToFavorites => _t('Добавлено в избранное', 'Added to favorites');
  String get removedFromFavorites => _t('Удалено из избранного', 'Removed from favorites');

  // Избранное и история
  String get noFavorites =>
      _t('Здесь появятся продукты, отмеченные звёздочкой', 'Starred products will appear here');
  String get noHistory => _t('История пуста', 'History is empty');
  String get clearHistory => _t('Очистить историю', 'Clear history');

  // Настройки
  String get theme => _t('Тема', 'Theme');
  String get themeSystem => _t('Системная', 'System');
  String get themeLight => _t('Светлая', 'Light');
  String get themeDark => _t('Тёмная', 'Dark');
  String get language => _t('Язык', 'Language');
  String get account => _t('Аккаунт', 'Account');
  String get stateDemo => _t('Демо: управление состоянием', 'Demo: state management');
  String get stateDemoSubtitle =>
      _t('setState → InheritedWidget → Provider (неделя 3)',
          'setState → InheritedWidget → Provider (week 3)');
  String get about => _t('О приложении', 'About');
  String get aboutText =>
      _t('Данные: Open Food Facts (открытая база продуктов)',
          'Data: Open Food Facts (open food database)');

  // Магазины (карта)
  String get storesNearby => _t('Магазины рядом', 'Stores nearby');
  String get noStores => _t('Рядом не найдено продуктовых магазинов', 'No grocery stores nearby');
  String get mapUnsupported => _t(
      'Карта доступна на Android, iOS и в браузере',
      'The map is available on Android, iOS and web');
  String get openSettings => _t('Настройки', 'Settings');
  String locationError(String code) => switch (code) {
        'disabled' => _t('Геолокация выключена — показан центр Алматы',
            'Location is off — showing central Almaty'),
        'denied' || 'deniedForever' => _t(
            'Нет доступа к геопозиции — показан центр Алматы',
            'No location permission — showing central Almaty'),
        _ => _t('Не удалось определить местоположение — показан центр Алматы',
            'Could not get location — showing central Almaty'),
      };

  // Устройство и Crashlytics
  String get device => _t('Устройство (Platform Channel)', 'Device (Platform Channel)');
  String get battery => _t('Заряд батареи', 'Battery');
  String get deviceUnavailable => _t(
      'Доступно только на Android (собственный MethodChannel на Kotlin)',
      'Android only (custom Kotlin MethodChannel)');
  String get crashlytics => 'Crashlytics';
  String get crashTest => _t('Отправить тестовый отчёт', 'Send test report');
  String get crashSent => _t('Отчёт отправлен в Crashlytics', 'Report sent to Crashlytics');
  String get crashForce => _t('Тестовое падение приложения', 'Force test crash');
  String get firebaseOff => _t(
      'Firebase не настроен — локальный режим (см. docs/SETUP_RU.md)',
      'Firebase is not configured — local mode');
  String get cloudSync =>
      _t('Избранное синхронизируется через Firestore', 'Favorites sync via Firestore');

  // Общие состояния
  String get retry => _t('Повторить', 'Retry');
  String get notFound => _t('Продукт не найден', 'Product not found');
  String get networkError =>
      _t('Нет подключения к интернету', 'No internet connection');
  String get serverError =>
      _t('Сервер не отвечает, попробуйте позже', 'Server error, try again later');

  String failure(Object error) => switch (error) {
        NotFoundFailure() => notFound,
        NetworkFailure() => networkError,
        _ => serverError,
      };
}

/// Короткий доступ к строкам: `context.s.home`.
extension AppStringsX on BuildContext {
  AppStrings get s => watch<SettingsProvider>().strings;
}
