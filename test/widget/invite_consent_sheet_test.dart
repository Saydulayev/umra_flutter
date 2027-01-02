import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:umra_flutter/constants/app_constants.dart';
import 'package:umra_flutter/l10n/app_localizations.dart';
import 'package:umra_flutter/models/app_theme.dart';
import 'package:umra_flutter/widgets/common/confirm_dialog.dart';
import 'package:umra_flutter/widgets/invite_consent_sheet.dart';

final _phones = TargetPlatformVariant({
  TargetPlatform.iOS,
  TargetPlatform.android,
});

void main() {
  for (final locale in AppLocalizations.supportedLocales) {
    for (final textScale in [1.0, 2.0]) {
      testWidgets(
        'согласие и удаление на языке $locale, шрифт ×$textScale',
        (tester) async {
          tester.view
            ..physicalSize = const Size(320, 640)
            ..padding = const FakeViewPadding(top: 40)
            ..devicePixelRatio = 1;
          addTearDown(tester.view.reset);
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
          late BuildContext context;
          await tester.pumpWidget(
            MaterialApp(
              locale: locale,
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: TextScaler.linear(textScale)),
                child: child!,
              ),
              home: Scaffold(
                body: Builder(
                  builder: (inner) {
                    context = inner;
                    return const SizedBox();
                  },
                ),
              ),
            ),
          );
          final l10n = lookupAppLocalizations(locale);

          for (final (button, answer) in [
            (l10n.inviteConsentAgree, InviteConsent.agreed),
            (l10n.inviteConsentPlain, InviteConsent.plainLink),
            (null, null),
          ]) {
            bool isClosed = false;
            InviteConsent? given;
            unawaited(
              askInviteConsent(context, theme: AppTheme.nur).then((answer) {
                isClosed = true;
                given = answer;
              }),
            );
            await tester.pumpAndSettle();
            expect(
              tester.getTopLeft(find.byType(BottomSheet)).dy,
              greaterThanOrEqualTo(40),
            );
            if (button == null) {
              // Политику читают до ответа: окно остаётся открытым.
              final policy = find.text(l10n.settingsPrivacyPolicy);
              await tester.ensureVisible(policy);
              await tester.pumpAndSettle();
              await tester.tap(policy);
              await tester.pumpAndSettle();
              expect(opened, [AppStrings.privacyPolicyUrl]);
              expect(isClosed, isFalse);
              Navigator.of(context).pop();
            } else {
              await tester.ensureVisible(find.text(button));
              await tester.pumpAndSettle();
              await tester.tap(find.text(button));
            }
            await tester.pumpAndSettle();
            expect((isClosed, given), (true, answer));
          }

          bool? isSure;
          unawaited(
            showConfirmDialog(
              context,
              title: l10n.inviteEraseTitle,
              message: l10n.inviteEraseBody,
              actionLabel: l10n.inviteEraseConfirm,
            ).then((answer) => isSure = answer),
          );
          await tester.pumpAndSettle();
          await tester.tap(find.text(l10n.inviteEraseConfirm));
          await tester.pumpAndSettle();
          expect(isSure, isTrue);
          expect(tester.takeException(), isNull);
        },
        variant: _phones,
      );
    }
  }
}
