import 'package:flutter/material.dart';
import '../repositories/preferences_repository.dart';
import '../constants/app_constants.dart';
import '../theme/app_fonts.dart';

class FontProvider extends ChangeNotifier {
  static const List<String> _allFonts = [
    "Lato", // Default — geometric sans-serif, high legibility
    "Roboto", // Material standard, excellent readability
    "Open Sans", // Neutral, wide character spacing
    "Merriweather", // Serif, comfortable for long-form reading
    "Lora", // Elegant serif, good for body text
    "Noto Sans", // Broad Unicode coverage including Arabic-adjacent scripts
    "Inter", // Modern sans-serif, optimised for screens
  ];

  /// Шрифты на выбор: только те, в которых есть все буквы языка интерфейса.
  List<String> get fonts => [
    for (final font in _allFonts)
      if (font != AppFonts.latin || AppFonts.latinCovers(_languageCode)) font,
  ];

  // Маппинг имен шрифтов на Google Fonts
  String? _getGoogleFontName(String fontName) {
    final fontMap = {
      'Lato': 'Lato',
      'Roboto': 'Roboto',
      'Open Sans': 'OpenSans',
      'Merriweather': 'Merriweather',
      'Lora': 'Lora',
      'Noto Sans': 'NotoSans',
      'Inter': 'Inter',
    };
    return fontMap[fontName];
  }

  // Текущий язык интерфейса (ISO 639-1), обновляется через setLanguageCode.
  // Ни один из пользовательских шрифтов (_fontMap) не содержит арабских
  // глифов, поэтому для 'ar'/'ur' принудительно используется бандлованный Cairo,
  // а не выбор пользователя.
  String _languageCode = 'ru';

  void setLanguageCode(String languageCode) {
    if (_languageCode == languageCode) return;
    _languageCode = languageCode;
    notifyListeners();
  }

  // Получить TextStyle с выбранным шрифтом
  // Всегда возвращает валидный TextStyle с fallback на системный шрифт
  TextStyle getTextStyle({
    double? fontSize,
    FontWeight? fontWeight,
    Color? color,
    FontStyle? fontStyle,
  }) {
    if (AppFonts.usesArabicScript(_languageCode)) {
      return TextStyle(
        fontFamily: AppFonts.arabic,
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
        fontStyle: fontStyle,
      );
    }

    final googleFontName = _getGoogleFontName(selectedFont);
    // Шрифты забандлены локально в assets/fonts (см. pubspec.yaml),
    // поэтому сетевая загрузка не требуется и не может упасть с ошибкой.
    return TextStyle(
      fontFamily: googleFontName,
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      fontStyle: fontStyle,
    );
  }

  /// Начертание шрифта для списка выбора.
  TextStyle previewStyle(String font) =>
      TextStyle(fontFamily: _getGoogleFontName(font));

  String _selectedFont = 'Lato';
  double _readingScale = 1.0;

  /// Выбранный шрифт. Если в нём нет букв языка — основной шрифт интерфейса;
  /// сам выбор не теряется и вернётся вместе с языком.
  String get selectedFont =>
      fonts.contains(_selectedFont) ? _selectedFont : AppFonts.extended;

  /// Ступени размера текста в шагах, дуа и памятках. Действуют поверх
  /// системного размера шрифта.
  static const List<double> readingScales = [0.85, 1.0, 1.15, 1.3, 1.5];

  double get readingScale => _readingScale;

  /// Есть ли выбор шрифта на текущем языке: для арабской графики шрифт один.
  bool get canChooseFont => !AppFonts.usesArabicScript(_languageCode);

  final PreferencesRepository _prefsRepo = PreferencesRepository();

  FontProvider() {
    _loadFontPreferences();
  }

  Future<void> _loadFontPreferences() async {
    final saved = await _prefsRepo.getString(PrefsKeys.selectedFont) ?? 'Lato';
    // Guard: if a previously saved font is no longer in the allowed list, reset to Lato
    _selectedFont = _allFonts.contains(saved) ? saved : 'Lato';
    final scale = await _prefsRepo.getDouble(PrefsKeys.readingScale) ?? 1.0;
    _readingScale = readingScales.contains(scale) ? scale : 1.0;
    notifyListeners();
  }

  Future<void> setFont(String font) async {
    _selectedFont = font;
    await _prefsRepo.setString(PrefsKeys.selectedFont, font);
    notifyListeners();
  }

  Future<void> setReadingScale(double scale) async {
    if (_readingScale == scale) return;
    _readingScale = scale;
    notifyListeners();
    await _prefsRepo.setDouble(PrefsKeys.readingScale, scale);
  }
}
