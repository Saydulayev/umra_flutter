import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:umra_flutter/constants/app_constants.dart';
import 'package:umra_flutter/screens/home_screen.dart';
import 'package:umra_flutter/services/notification_service.dart';

import '../helpers/fake_phone.dart';
import '../helpers/screen_harness.dart';

void main() {
  final l10n = notificationL10n;
  final blocked = find.text(l10n.notificationsBlocked);

  testWidgets('Android: запрос при включении, отказ объяснён', (tester) async {
    final phone = FakePhone(tester, answer: false);
    await openNotificationSheet(tester);
    await tester.tap(notificationSwitch(l10n.prayerTimeNotifications));
    await tester.pumpAndSettle();
    expect(phone.prompts, 1);
    expect(isSwitchOn(tester, l10n.prayerTimeNotifications), isFalse);
    expect(blocked, findsOneWidget);
    await unmountScreen(tester);
  });

  for (final answer in [true, false]) {
    testWidgets('Android: два переключателя подряд — один запрос, ответ '
        '${answer ? '«Разрешить»' : '«Не разрешать»'}', (tester) async {
      final phone = FakePhone(tester, answer: answer)
        ..prompt = Completer<void>();
      await openNotificationSheet(tester);
      await tester.tap(notificationSwitch(l10n.thirtyMinuteNotifications));
      await tester.tap(notificationSwitch(l10n.prayerTimeNotifications));
      await tester.pumpAndSettle();
      phone.prompt!.complete();
      await tester.pumpAndSettle();

      expect(phone.prompts, 1);
      expect(phone.reported, isEmpty);
      expect(isSwitchOn(tester, l10n.thirtyMinuteNotifications), answer);
      expect(isSwitchOn(tester, l10n.prayerTimeNotifications), answer);
      // Выбраны оба напоминания; до восхода напоминания за 30 минут нет.
      expect(phone.scheduled, {
        for (int i = 0; i <= 5; i++) 100 + i,
        for (int i = 0; i <= 5; i++)
          if (i != 1) 200 + i,
      });
      await unmountScreen(tester);
    });
  }

  testWidgets('Android: с разрешением всё планируется', (tester) async {
    final phone = FakePhone(tester, isAllowed: true);
    await openNotificationSheet(tester);
    await tester.tap(notificationSwitch(l10n.prayerTimeNotifications));
    await tester.pumpAndSettle();
    expect(phone.scheduled, {100, 101, 102, 103, 104, 105});
    expect(blocked, findsNothing);
    await unmountScreen(tester);
  });

  testWidgets(
    'Android: при запуске ничего не предлагаем, планируем как раньше',
    (tester) async {
      final phone = FakePhone(tester, isAllowed: false);
      usePhoneViewport(tester);
      await NotificationService.init();
      await pumpScreen(
        tester,
        const HomeScreen(),
        locale: const Locale('ru'),
        preferences: {PrefsKeys.notifAtTime: true},
      );
      await leaveAndReturn(tester);
      expect(find.text(l10n.notificationsOfferTitle), findsNothing);
      expect(phone.prompts, 0);
      expect(phone.scheduled, {100, 101, 102, 103, 104, 105});
      await unmountScreen(tester);
    },
  );
}
