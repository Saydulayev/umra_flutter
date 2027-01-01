import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:umra_flutter/l10n/app_localizations.dart';
import 'package:umra_flutter/l10n/app_localizations_ru.dart';
import 'package:umra_flutter/models/app_theme.dart';
import 'package:umra_flutter/widgets/invite_share_sheet.dart';

void main() {
  final link = Uri.parse('https://example.com/i/Guest1234567');
  final message = AppLocalizationsRu().inviteMessage;

  test('мессенджеры получают текст и ссылку без искажений', () {
    final whatsApp = whatsAppInvite(message, link);
    expect(whatsApp.host, 'wa.me');
    expect(whatsApp.queryParameters, {'text': inviteText(message, link)});
    final telegram = telegramInvite(message, link);
    expect('${telegram.host}${telegram.path}', 't.me/share/url');
    expect(telegram.queryParameters['url'], '$link');
    expect(telegram.queryParameters['text'], message);
    expect('$whatsApp$telegram', isNot(contains('+')));
  });

  for (final (scale, width) in [(1.0, 390.0), (1.0, 320.0), (2.0, 320.0)]) {
    testWidgets('окно отправки, шрифт ×$scale, ширина $width', (tester) async {
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = Size(width, 700);
      addTearDown(tester.view.reset);
      final shared = <Object?>[];
      const channel = MethodChannel('umra/share');
      final messenger = tester.binding.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(channel, (call) async {
        shared.add(call.arguments);
        return null;
      });
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

      final opened = <Uri>[];
      var hasMessenger = true;
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('ru'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: MediaQuery(
            data: MediaQueryData(
              size: Size(width, 700),
              textScaler: TextScaler.linear(scale),
            ),
            child: Scaffold(
              body: InviteShareSheet(
                link: link,
                theme: AppTheme.values.first,
                open: (url) async {
                  opened.add(url);
                  return hasMessenger;
                },
              ),
            ),
          ),
        ),
      );
      Future<void> tap(String text) async {
        await tester.ensureVisible(find.text(text));
        await tester.tap(find.text(text));
        await tester.pump();
      }

      await tap('WhatsApp');
      await tap('Telegram');
      expect(opened, [
        whatsAppInvite(message, link),
        telegramInvite(message, link),
      ]);
      expect(shared, isEmpty);

      await tap('Другое');
      // Мессенджер не открылся: остаётся системное окно.
      hasMessenger = false;
      await tap('WhatsApp');
      expect(shared, [inviteText(message, link), inviteText(message, link)]);

      final code = find.bySemanticsLabel(RegExp('^QR-код'));
      await tester.ensureVisible(code);
      expect(code, findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
