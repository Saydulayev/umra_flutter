import 'package:flutter_test/flutter_test.dart';
import 'package:umra_flutter/theme/app_fonts.dart';

void main() {
  group('AppFonts.forLanguageCode', () {
    test('uses bundled Cairo for Arabic so glyphs are not system-fallback', () {
      expect(AppFonts.forLanguageCode('ar'), AppFonts.arabic);
      expect(AppFonts.forLanguageCode('ar'), 'Cairo');
    });

    test('uses Lato where it has every letter of the language', () {
      for (final code in const ['en', 'de', 'fr']) {
        expect(
          AppFonts.forLanguageCode(code),
          AppFonts.latin,
          reason: 'locale "$code" should render with the Latin font',
        );
      }
    });

    test('uses Inter where Lato lacks letters', () {
      for (final code in const ['ru', 'tr', 'id']) {
        expect(AppFonts.forLanguageCode(code), 'Inter', reason: code);
        expect(AppFonts.latinCovers(code), isFalse, reason: code);
      }
    });
  });
}
