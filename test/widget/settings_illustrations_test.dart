import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:umra_flutter/l10n/app_localizations.dart';
import 'package:umra_flutter/providers/theme_provider.dart';
import 'package:umra_flutter/screens/settings_screen.dart';
import 'package:umra_flutter/widgets/theme_selection_sheet.dart';

import '../helpers/screen_harness.dart';

/// Переключатель иллюстраций стоит в «Настройках», а не в листе «Тема».
void main() {
  for (final locale in AppLocalizations.supportedLocales) {
    testWidgets('иллюстрации переключаются в настройках: $locale', (
      tester,
    ) async {
      usePhoneViewport(tester);
      stubNotificationsChannel(tester);
      await pumpScreen(tester, const SettingsScreen(), locale: locale);
      final l10n = lookupAppLocalizations(locale);
      final provider = tester
          .element(find.byType(SettingsScreen))
          .read<ThemeProvider>();

      double top(String text) => tester.getTopLeft(find.text(text)).dy;
      expect(
        top(l10n.settingsIllustrations),
        greaterThan(top(l10n.appThemeString)),
      );
      expect(provider.showsIllustrations, isTrue);

      // Нажатие и на строку, и на сам переключатель.
      await tester.tap(find.text(l10n.settingsIllustrations));
      await tester.pumpAndSettle();
      expect(provider.showsIllustrations, isFalse);
      await tester.tap(find.byType(CupertinoSwitch));
      await tester.pumpAndSettle();
      expect(provider.showsIllustrations, isTrue);

      await tester.tap(find.text(l10n.appThemeString));
      await tester.pumpAndSettle();
      expect(find.byType(ThemeSelectionSheet), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(ThemeSelectionSheet),
          matching: find.byType(CupertinoSwitch),
        ),
        findsNothing,
      );
      await unmountScreen(tester);
    });
  }
}
