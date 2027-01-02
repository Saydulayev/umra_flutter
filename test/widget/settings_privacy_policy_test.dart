import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:umra_flutter/constants/app_constants.dart';
import 'package:umra_flutter/l10n/app_localizations.dart';
import 'package:umra_flutter/screens/settings_screen.dart';

import '../helpers/screen_harness.dart';

void main() {
  test('по адресу политики лежит файл из docs', () {
    final file = Uri.parse(AppStrings.privacyPolicyUrl).pathSegments.last;
    expect(File('docs/$file').existsSync(), isTrue);
  });

  for (final locale in AppLocalizations.supportedLocales) {
    testWidgets('политика открывается из настроек: $locale', (tester) async {
      final opened = <Object?>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('plugins.flutter.io/url_launcher'),
        (call) async {
          if (call.method == 'launch') {
            opened.add((call.arguments as Map)['url']);
          }
          return true;
        },
      );
      usePhoneViewport(tester);
      stubNotificationsChannel(tester);
      await pumpScreen(tester, const SettingsScreen(), locale: locale);

      final row = find.text(
        lookupAppLocalizations(locale).settingsPrivacyPolicy,
      );
      await tester.ensureVisible(row);
      await tester.tap(row);
      await tester.pumpAndSettle();
      expect(opened, [AppStrings.privacyPolicyUrl]);
      await unmountScreen(tester);
    });
  }
}
