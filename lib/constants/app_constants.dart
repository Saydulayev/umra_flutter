import 'package:flutter/foundation.dart';

/// Константы приложения Umra Flutter
class AppConstants {
  AppConstants._(); // Предотвращает создание экземпляра
}

/// Liquid Glass (liquid_glass_widgets) включаем только на iOS.
///
/// На Android Impeller (бэкенд OpenGL ES, Vulkan у нас выключен в манифесте)
/// компилирует фрагментные шейдеры пакета в raster-потоке, и на драйверах
/// MediaTek (`libGLESv2_mtk.so` → `glCompileShader`) это занимает больше 5 с.
/// Если в этот момент приложение уходит в фон, главный поток ждёт raster-поток
/// в `Shell::OnPlatformViewDestroyed` → ANR (Android Vitals, релиз 4.4.3 (30)).
/// Поэтому на Android — та же плавающая пилюля, но обычными виджетами, без
/// единого `FragmentProgram`: не вызываем `LiquidGlassWidgets.initialize()`/
/// `wrap()` и не строим Glass-виджеты.
bool get useLiquidGlass => defaultTargetPlatform == TargetPlatform.iOS;

/// Высота, которую плавающий нижний таб-бар «занимает» снизу экрана.
/// Контент скролл-вью должен резервировать это пространство, чтобы не
/// прятаться под баром. Используется на всех экранах-табах.
const double kBottomTabBarReservedSpace = 88.0;

/// Ключи для SharedPreferences
class PrefsKeys {
  PrefsKeys._(); // Предотвращает создание экземпляра

  // Тема
  static const String selectedTheme = 'selectedTheme';
  static const String showStepIllustrations = 'showStepIllustrations';

  // Локализация
  static const String selectedLanguage = 'selectedLanguage';
  static const String hasSelectedLanguage = 'hasSelectedLanguage';

  // Пользовательские настройки
  static const String isGridView = 'isGridView';
  static const String hasRatedApp = 'hasRatedApp';
  static const String firstAppLaunchTime = 'firstAppLaunchTime';
  static const String totalAppUsageTime = 'totalAppUsageTime';
  static const String lastReviewDialogShownTime = 'lastReviewDialogShownTime';
  static const String appLaunchCount = 'appLaunchCount';
  static const String reviewDialogShownCount = 'reviewDialogShownCount';

  // Шрифты
  static const String selectedFont = 'SelectedFont';
  static const String readingScale = 'readingScale';

  // Город для расчёта времени намаза (mecca / medina)
  static const String prayerCity = 'prayerCity';

  // Последний ответ выключателя дерева, см. TreeSwitch
  static const String isTreeOn = 'isTreeOn';

  // Места листьев на дереве приглашений
  static const String inviteTreeLayout = 'inviteTreeLayout';

  // Личная ссылка и люди, которые по ней пришли
  static const String inviteAccount = 'inviteAccount';

  // Приглашение от Google Play; пустая строка — человек пришёл сам
  static const String playInvitation = 'playInvitation';

  // Настройки уведомлений намаза
  static const String notifAtTime = 'notifAtTime';
  static const String notifBefore = 'notifBefore';
  static const String notifSunrise = 'notifSunrise';

  /// Человек уже ответил на предложение разрешить уведомления.
  static const String notifPermissionOffered = 'notifPermissionOffered';
}

/// Размеры и отступы приложения
class AppDimensions {
  AppDimensions._(); // Предотвращает создание экземпляра

  // Отступы
  static const double paddingSmall = 8.0;
  static const double paddingMedium = 10.0;
  static const double paddingLarge = 16.0;
  static const double paddingExtraLarge = 24.0;

  // Размеры шрифтов вынесены в единую систему типографики:
  // ResponsiveMetrics (*Base-константы + fontScale) и AppType (роли).
  // См. lib/utils/responsive_metrics.dart и lib/theme/app_type.dart.

  // Размеры виджетов
  static const double iconSizeSmall = 14.0;
  static const double iconSizeMedium = 24.0;
  static const double buttonSize = 70.0;
}

/// Строковые константы
class AppStrings {
  AppStrings._(); // Предотвращает создание экземпляра

  // Контакты
  static const String contactEmail = 'saydulayev.wien@gmail.com';

  /// Политика конфиденциальности, docs/privacy-policy.html. Тот же адрес
  /// указан в магазинах.
  static const String privacyPolicyUrl =
      'https://saydulayev.github.io/umra_flutter/privacy-policy.html';

  // Google Play (Android)
  static const String playStoreUrl =
      'https://play.google.com/store/apps/details?id=saydulayev.wien_gmail.com.umra';

  // App Store (iOS)
  /// Числовой идентификатор приложения в App Store
  /// (из ссылки apps.apple.com/app/id<этот идентификатор>).
  static const String appStoreId = '1673683355';
  static const String appStoreUrl = 'https://apps.apple.com/app/id$appStoreId';

  /// Прямая ссылка на форму написания отзыва в App Store
  /// (открывает экран оценки сразу, а не просто страницу приложения).
  static const String appStoreReviewUrl = '$appStoreUrl?action=write-review';
}

/// Поддерживаемые языки интерфейса — единый источник правды.
///
/// Раньше пара (код языка, отображаемое имя) дублировалась в
/// language_selection_screen, settings_screen (список + _getLanguageName).
/// Добавление языка теперь — одна строка здесь. Названия намеренно заданы
/// на самом языке (endonym), а не локализованы, чтобы пользователь узнавал
/// свой язык независимо от текущей локали приложения.
class AppLanguages {
  AppLanguages._();

  /// Порядок отражает порядок в UI выбора языка.
  static const List<({String code, String name})> all = [
    (code: 'ru', name: 'Русский'),
    (code: 'en', name: 'English'),
    (code: 'de', name: 'Deutsch'),
    (code: 'fr', name: 'Français'),
    (code: 'tr', name: 'Türkçe'),
    (code: 'id', name: 'Bahasa Indonesia'),
    (code: 'ar', name: 'العربية'),
    (code: 'ur', name: 'اردو'),
  ];

  /// Отображаемое имя языка по коду. Если код неизвестен — возвращает сам код.
  static String nameFor(String code) {
    for (final lang in all) {
      if (lang.code == code) return lang.name;
    }
    return code;
  }
}

/// Ключи локализации для шагов
class LocalizationKeys {
  LocalizationKeys._(); // Предотвращает создание экземпляра

  static const String titleIhramScreen = 'titleIhramScreen';
  static const String titleRoundKaabaScreen = 'titleRoundKaabaScreen';
  static const String titlePlaceIbrohimStandScreen =
      'titlePlaceIbrohimStandScreen';
  static const String titleWaterZamzamScreen = 'titleWaterZamzamScreen';
  static const String titleBlackStoneScreen = 'titleBlackStoneScreen';
  static const String titleSafaAndMarvaScreen = 'titleSafaAndMarvaScreen';
  static const String titleShaveHeadScreen = 'titleShaveHeadScreen';
  static const String usefulTitle = 'usefulTitle';
}
