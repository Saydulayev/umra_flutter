import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:umra_flutter/constants/app_constants.dart';
import 'package:umra_flutter/l10n/app_localizations.dart';
import 'package:umra_flutter/providers/notification_preferences_provider.dart';
import 'package:umra_flutter/screens/home_screen.dart';
import 'package:umra_flutter/services/notification_service.dart';
import 'package:umra_flutter/widgets/notification_settings_sheet.dart';

import '../helpers/fake_phone.dart';
import '../helpers/screen_harness.dart';

const _atTime = {PrefsKeys.notifAtTime: true};

/// Главный экран человека, у которого напоминание уже включено.
Future<void> _openHome(
  WidgetTester tester, {
  Map<String, Object> preferences = _atTime,
}) async {
  usePhoneViewport(tester);
  await NotificationService.init();
  await pumpScreen(
    tester,
    const HomeScreen(),
    locale: const Locale('ru'),
    preferences: preferences,
  );
  await tester.pumpAndSettle();
}

void main() {
  final l10n = notificationL10n;
  final blocked = find.text(l10n.notificationsBlocked);
  final offer = find.text(l10n.notificationsOfferTitle);
  const sixPrayers = {100, 101, 102, 103, 104, 105};

  void testOnIphone(String name, WidgetTesterCallback body) => testWidgets(
    name,
    body,
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testOnIphone('напоминание включают впервые: запрос и шесть намазов', (
    tester,
  ) async {
    final phone = FakePhone(tester);
    await openNotificationSheet(tester);
    expect(phone.prompts, 0, reason: 'сам экран разрешение не спрашивает');

    await tester.tap(notificationSwitch(l10n.prayerTimeNotifications));
    await tester.pumpAndSettle();
    expect(phone.prompts, 1);
    expect(isSwitchOn(tester, l10n.prayerTimeNotifications), isTrue);
    expect(blocked, findsNothing);
    expect(phone.scheduled, sixPrayers);

    // Разрешение уже есть: второй раз не спрашиваем.
    await tester.tap(notificationSwitch(l10n.thirtyMinuteNotifications));
    await tester.pumpAndSettle();
    expect(phone.prompts, 1);
    expect(phone.scheduled, {...sixPrayers, 200, 202, 203, 204, 205});
    expect(phone.reported, isEmpty);
    await unmountScreen(tester);
  });

  testOnIphone('отказ: переключатель выключен, есть объяснение и кнопка', (
    tester,
  ) async {
    final phone = FakePhone(tester, answer: false);
    await openNotificationSheet(tester);
    await tester.tap(notificationSwitch(l10n.prayerTimeNotifications));
    await tester.pumpAndSettle();

    expect(isSwitchOn(tester, l10n.prayerTimeNotifications), isFalse);
    expect(blocked, findsOneWidget);
    expect(phone.scheduled, isEmpty);
    expect(phone.reported, isEmpty);

    await tester.tap(find.text(l10n.qiblaOpenSettings));
    await tester.pumpAndSettle();
    expect(phone.settingsOpened, 1);
    await unmountScreen(tester);
  });

  testOnIphone('разрешили в настройках: напоминания планируются сами', (
    tester,
  ) async {
    final phone = FakePhone(tester, isAllowed: false);
    await _openHome(
      tester,
      preferences: {..._atTime, PrefsKeys.notifPermissionOffered: true},
    );
    showModalBottomSheet<void>(
      context: tester.element(find.byType(HomeScreen)),
      isScrollControlled: true,
      builder: (_) => const NotificationSettingsSheet(),
    );
    await tester.pumpAndSettle();
    expect(blocked, findsOneWidget);

    phone.isAllowed = true;
    await leaveAndReturn(tester);
    expect(blocked, findsNothing);
    expect(isSwitchOn(tester, l10n.prayerTimeNotifications), isTrue);
    expect(phone.scheduled, sixPrayers);

    // И обратно: запретили — переключатель это показывает.
    phone.isAllowed = false;
    await leaveAndReturn(tester);
    expect(blocked, findsOneWidget);
    expect(isSwitchOn(tester, l10n.prayerTimeNotifications), isFalse);
    expect(phone.reported, isEmpty);
    await unmountScreen(tester);
  });

  testOnIphone('напоминания включены, но не спрашивали: предлагаем один раз', (
    tester,
  ) async {
    final phone = FakePhone(tester);
    await _openHome(tester);
    expect(offer, findsOneWidget);
    expect(phone.prompts, 0);

    await tester.tap(find.text(l10n.notificationsAllow));
    await tester.pumpAndSettle();
    expect(phone.prompts, 1);
    expect(phone.scheduled, sixPrayers);
    expect(offer, findsNothing);
    expect(phone.reported, isEmpty);
    await unmountScreen(tester);
  });

  testOnIphone('раньше отказали: предложение ведёт в настройки', (
    tester,
  ) async {
    final phone = FakePhone(tester, isAllowed: false);
    await _openHome(tester);
    expect(offer, findsOneWidget);
    expect(find.text(l10n.notificationsAllow), findsNothing);

    await tester.tap(find.text(l10n.qiblaOpenSettings));
    await tester.pumpAndSettle();
    expect(phone.settingsOpened, 1);

    phone.isAllowed = true;
    await leaveAndReturn(tester);
    expect(phone.scheduled, sixPrayers);
    await unmountScreen(tester);
  });

  testOnIphone('ответили «Не сейчас»: больше не предлагаем', (tester) async {
    final phone = FakePhone(tester);
    await _openHome(tester);
    await tester.tap(find.text(l10n.notificationsLater));
    await tester.pumpAndSettle();
    final notifications = tester
        .element(find.byType(HomeScreen))
        .read<NotificationPreferencesProvider>();
    expect(await notifications.shouldOfferPermission(), isFalse);
    await leaveAndReturn(tester);
    expect(offer, findsNothing);
    expect(phone.prompts, 0);
    expect(phone.reported, isEmpty);
    await unmountScreen(tester);
  });

  for (final (name, preferences, isAllowed) in [
    ('напоминания выключены', <String, Object>{}, null),
    ('разрешение есть', _atTime, true),
    (
      'уже предлагали',
      {..._atTime, PrefsKeys.notifPermissionOffered: true},
      null,
    ),
  ]) {
    testOnIphone('при запуске не предлагаем: $name', (tester) async {
      final phone = FakePhone(tester, isAllowed: isAllowed);
      await _openHome(tester, preferences: preferences);
      expect(offer, findsNothing);
      expect(phone.prompts, 0);
      await unmountScreen(tester);
    });
  }

  for (final locale in AppLocalizations.supportedLocales) {
    testOnIphone('подсказка при отказе на языке $locale, шрифт ×2', (
      tester,
    ) async {
      FakePhone(tester, isAllowed: false);
      await openNotificationSheet(
        tester,
        preferences: _atTime,
        locale: locale,
        textScale: 2,
      );
      final text = lookupAppLocalizations(locale).notificationsBlocked;
      expect(find.text(text), findsOneWidget);
      expect(tester.takeException(), isNull);
      await unmountScreen(tester);
    });
  }

  testOnIphone('настоящая ошибка планирования уходит в отчёт', (tester) async {
    final phone = FakePhone(tester, isAllowed: true)..isBroken = true;
    await openNotificationSheet(tester);
    await tester.tap(notificationSwitch(l10n.prayerTimeNotifications));
    await tester.pumpAndSettle();
    expect(phone.reported, hasLength(6));
    await unmountScreen(tester);
  });
}
