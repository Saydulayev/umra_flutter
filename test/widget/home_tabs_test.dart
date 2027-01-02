import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:umra_flutter/constants/app_constants.dart';
import 'package:umra_flutter/screens/home_screen.dart';
import 'package:umra_flutter/screens/invite_tree_screen.dart';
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

  for (final (index, name) in [(0, 'умры'), (1, 'хаджа')]) {
    testWidgets('вкладка $name: дерево слева напротив настроек', (
      tester,
    ) async {
      usePhoneViewport(tester);
      stubNotificationsChannel(tester);
      await pumpScreen(tester, const HomeScreen(), locale: ru);
      await tester.tap(tab(index));
      await tester.pumpAndSettle();

      final tree = find.byTooltip('Моё дерево').hitTestable();
      final settings = find.byTooltip('Настройки').hitTestable();
      final width = tester.getSize(find.byType(HomeScreen)).width;
      final left = tester.getCenter(tree), right = tester.getCenter(settings);
      expect(left.dy, right.dy);
      expect(left.dx, closeTo(width - right.dx, 1));

      await tester.tap(tree);
      await tester.pumpAndSettle();
      expect(find.byType(InviteTreeScreen), findsOneWidget);
      await unmountScreen(tester);
    });
  }

  testWidgets('дерево выключено: кнопки нет, настройки на месте', (
    tester,
  ) async {
    usePhoneViewport(tester);
    stubNotificationsChannel(tester);
    await pumpScreen(
      tester,
      const HomeScreen(),
      locale: ru,
      preferences: {PrefsKeys.isTreeOn: false},
    );
    for (final index in [0, 1]) {
      await tester.tap(tab(index));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Моё дерево', skipOffstage: false), findsNothing);
      expect(find.byTooltip('Настройки').hitTestable(), findsOneWidget);
    }
    await unmountScreen(tester);
  });

  testWidgets('Кааба на вкладке хаджа: контур, а при выборе заливка', (
    tester,
  ) async {
    usePhoneViewport(tester);
    stubNotificationsChannel(tester);
    await pumpScreen(tester, const HomeScreen(), locale: ru);

    String asset() {
      final icon = tester.widget<SvgPicture>(
        find.descendant(of: tab(1), matching: find.byType(SvgPicture)),
      );
      return (icon.bytesLoader as SvgAssetLoader).assetName;
    }

    expect(asset(), 'assets/icons/kaaba_outline.svg');
    await tester.tap(tab(1));
    await tester.pumpAndSettle();
    expect(asset(), 'assets/icons/kaaba_fill.svg');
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
