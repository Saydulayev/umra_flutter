import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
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

  testWidgets('«Полезное» стоит под шагами хаджа', (tester) async {
    usePhoneViewport(tester);
    stubNotificationsChannel(tester);
    await pumpScreen(tester, const HomeScreen(), locale: ru);
    await tester.tap(tab(1));
    await tester.pumpAndSettle();

    double top(String text) => tester.getTopLeft(find.text(text)).dy;
    expect(top('Полезное'), greaterThan(top('Прощальный обход Каабы')));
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
