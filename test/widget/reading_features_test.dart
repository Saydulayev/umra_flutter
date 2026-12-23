import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:umra_flutter/constants/app_constants.dart';
import 'package:umra_flutter/models/dua_model.dart';
import 'package:umra_flutter/models/step_model.dart';
import 'package:umra_flutter/providers/dua_favorites_provider.dart';
import 'package:umra_flutter/screens/dua_book_screen.dart';
import 'package:umra_flutter/screens/step_detail_screen.dart';
import 'package:umra_flutter/screens/useful_info_screen.dart';
import 'package:umra_flutter/widgets/common/list_row.dart';
import 'package:umra_flutter/widgets/common/page_dots_indicator.dart';
import 'package:umra_flutter/widgets/common/step_arabic_section.dart';
import 'package:umra_flutter/widgets/counter_tap_widget.dart';
import 'package:umra_flutter/widgets/custom_toolbar.dart';

import '../helpers/screen_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const ru = Locale('ru');
  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('дуа добавляется в избранное и убирается из него', (
    tester,
  ) async {
    usePhoneViewport(tester);
    final category = DuaBookData.categories.first;
    await pumpScreen(
      tester,
      DuaPageScreen(category: category, initialIndex: 0),
      locale: ru,
    );
    final prefs = await SharedPreferences.getInstance();

    await tester.tap(find.byTooltip('Добавить в избранное'));
    await settle(tester);
    expect(prefs.getString(PrefsKeys.favoriteDuas), category.duas.first.id);

    await tester.tap(find.byTooltip('Убрать из избранного'));
    await settle(tester);
    expect(prefs.getString(PrefsKeys.favoriteDuas), isEmpty);
    await unmountScreen(tester);
  });

  testWidgets('поиск по «Полезному» находит раздел и сообщает о пустом', (
    tester,
  ) async {
    usePhoneViewport(tester);
    await pumpScreen(tester, const UsefulInfoScreen(), locale: ru);
    final all = tester.widgetList(find.byType(ListRow)).length;

    await tester.enterText(find.byType(CupertinoSearchTextField), 'микат');
    await settle(tester);
    final found = tester.widgetList(find.byType(ListRow)).length;
    expect(found, inExclusiveRange(0, all));

    await tester.enterText(find.byType(CupertinoSearchTextField), 'щщщщ');
    await settle(tester);
    expect(find.byType(ListRow), findsNothing);
    expect(find.text('Ничего не найдено'), findsOneWidget);
    await unmountScreen(tester);
  });

  testWidgets('поиск в «Книге Дуа» понимает арабский без огласовок', (
    tester,
  ) async {
    usePhoneViewport(tester);
    await pumpScreen(tester, const DuaBookScreen(), locale: ru);
    await tester.enterText(find.byType(CupertinoSearchTextField), 'لبيك اللهم');
    await settle(tester);
    expect(find.text('Ничего не найдено'), findsNothing);
    expect(find.textContaining('لَبَّيْكَ', findRichText: true), findsWidgets);
    await unmountScreen(tester);
  });

  testWidgets('дуа из Корана и Сунны и дорожные — в «Полезном», не в книге', (
    tester,
  ) async {
    usePhoneViewport(tester);
    const titles = ['Дуа из Корана и Сунны', 'В пути и в Медине'];
    await pumpScreen(tester, const DuaBookScreen(), locale: ru);
    for (final title in titles) {
      expect(find.text(title), findsNothing);
    }
    await unmountScreen(tester);

    await pumpScreen(tester, const UsefulInfoScreen(), locale: ru);
    for (final title in titles) {
      expect(find.text(title), findsOneWidget);
    }
    await tester.enterText(find.byType(CupertinoSearchTextField), 'Юнуса');
    await settle(tester);
    await tester.tap(find.text('Дуа Юнуса в беде'));
    await tester.pumpAndSettle();
    expect(find.byType(DuaPageScreen), findsOneWidget);
    await unmountScreen(tester);
  });

  testWidgets('дуа из «Полезного» остаётся в избранном', (tester) async {
    usePhoneViewport(tester);
    final dua = DuaBookData.usefulCategories.first.duas.first;
    await pumpScreen(
      tester,
      DuaPageScreen(
        category: DuaBookData.usefulCategories.first,
        initialIndex: 0,
      ),
      locale: ru,
    );
    await tester.tap(find.byTooltip('Добавить в избранное'));
    await settle(tester);
    final favorites = Provider.of<DuaFavoritesProvider>(
      tester.element(find.byType(DuaPageScreen)),
      listen: false,
    );
    expect(favorites.duas.map((d) => d.id), [dua.id]);
    await unmountScreen(tester);
  });

  testWidgets('размер текста меняется и запоминается', (tester) async {
    usePhoneViewport(tester);
    await pumpScreen(
      tester,
      StepDetailScreen(step: UmraSteps.allSteps[3]),
      locale: ru,
    );
    await tester.tap(find.byType(CustomToolbar));
    await settle(tester);
    final slider = tester.widget<Slider>(find.byType(Slider).last);
    slider.onChanged!(slider.max);
    await settle(tester);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getDouble(PrefsKeys.readingScale), 1.5);
    expect(tester.takeException(), isNull);
    await unmountScreen(tester);
  });

  testWidgets('свайп открывает следующий шаг, точки остаются', (tester) async {
    usePhoneViewport(tester);
    await pumpScreen(
      tester,
      StepDetailScreen(step: UmraSteps.allSteps[3]),
      locale: ru,
    );
    expect(find.text('Шаг 4/7'), findsOneWidget);
    expect(find.byType(PageDotsIndicator), findsOneWidget);
    await tester.fling(find.byType(PageView), const Offset(-300, 0), 1000);
    await settle(tester);
    expect(find.text('Шаг 5/7'), findsOneWidget);
    await unmountScreen(tester);
  });

  // Счётчик нажимают на каждом круге, читая дуа: они должны быть рядом.
  testWidgets('счётчики стоят сразу под дуа, которое повторяют', (
    tester,
  ) async {
    usePhoneViewport(tester);
    for (final (step, audio) in const [(1, '7'), (5, '10')]) {
      await pumpScreen(
        tester,
        StepDetailScreen(step: UmraSteps.allSteps[step]),
        locale: ru,
      );
      final dua = find.byWidgetPredicate(
        (w) => w is StepArabicSection && w.audioFileName == audio,
      );
      final gap =
          tester.getTopLeft(find.byType(CounterTapWidget)).dy -
          tester.getBottomLeft(dua).dy;
      expect(gap, inInclusiveRange(0, 40), reason: 'шаг ${step + 1}');
      await unmountScreen(tester);
    }
  });
}
