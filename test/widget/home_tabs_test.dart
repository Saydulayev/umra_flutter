import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:umra_flutter/constants/app_constants.dart';
import 'package:umra_flutter/screens/hajj_checklist_screen.dart';
import 'package:umra_flutter/screens/home_screen.dart';
import 'package:umra_flutter/widgets/common/scrolled_title.dart';

import '../helpers/screen_harness.dart';

/// Вкладки главного экрана: порядок карточек, прокрутка и заголовок панели.
void main() {
  const ru = Locale('ru');

  // В тестах платформа — Android: пилюля вкладок без стекла.
  Finder tab(int i) => find.byKey(ValueKey('android_tab_$i'));

  double titleOpacity(WidgetTester tester) => tester
      .widget<AnimatedOpacity>(
        find.descendant(
          of: find.byType(ScrolledTitle).first,
          matching: find.byType(AnimatedOpacity),
        ),
      )
      .opacity;

  testWidgets('чек-лист и «Полезное» стоят под шагами хаджа', (tester) async {
    usePhoneViewport(tester);
    stubNotificationsChannel(tester);
    await pumpScreen(tester, const HomeScreen(), locale: ru);
    await tester.tap(tab(1));
    await tester.pumpAndSettle();

    double top(String text) => tester.getTopLeft(find.text(text)).dy;
    expect(top('Чек-лист хаджа'), greaterThan(top('Прощальный обход Каабы')));
    expect(top('Полезное'), greaterThan(top('Чек-лист хаджа')));
    await unmountScreen(tester);
  });

  testWidgets('строка чек-листа показывает, сколько отмечено', (tester) async {
    usePhoneViewport(tester);
    stubNotificationsChannel(tester);
    await pumpScreen(tester, const HomeScreen(), locale: ru);
    await tester.tap(tab(1));
    await tester.pumpAndSettle();
    expect(find.text('1/28'), findsNothing);

    await tester.ensureVisible(find.text('Чек-лист хаджа'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Чек-лист хаджа'));
    await tester.pumpAndSettle();
    expect(find.byType(HajjChecklistScreen), findsOneWidget);
    await tester.tap(find.byType(CheckboxListTile).first);
    await tester.pumpAndSettle();
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(PrefsKeys.hajjChecklist), '1:0');

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('1/28'), findsOneWidget);
    await unmountScreen(tester);
  });

  testWidgets('заголовок появляется при прокрутке, повторное нажатие на '
      'вкладку возвращает к началу', (tester) async {
    usePhoneViewport(tester);
    stubNotificationsChannel(tester);
    await pumpScreen(tester, const HomeScreen(), locale: ru);
    expect(titleOpacity(tester), 0);

    await tester.drag(
      find.byType(SingleChildScrollView).first,
      const Offset(0, -400),
    );
    await tester.pumpAndSettle();
    expect(titleOpacity(tester), 1);

    await tester.tap(tab(0));
    await tester.pumpAndSettle();
    expect(titleOpacity(tester), 0);
    await unmountScreen(tester);
  });
}
