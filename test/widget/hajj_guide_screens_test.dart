import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hijri_date/hijri_date.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:umra_flutter/constants/app_constants.dart';
import 'package:umra_flutter/l10n/app_localizations.dart';
import 'package:umra_flutter/models/app_theme.dart';
import 'package:umra_flutter/models/dua_model.dart';
import 'package:umra_flutter/models/step_model.dart';
import 'package:umra_flutter/models/useful_info_model.dart';
import 'package:umra_flutter/screens/dua_book_screen.dart';
import 'package:umra_flutter/screens/hajj_checklist_screen.dart';
import 'package:umra_flutter/screens/hajj_step_detail_screen.dart';
import 'package:umra_flutter/screens/step_detail_screen.dart';
import 'package:umra_flutter/screens/useful_info_detail_screen.dart';
import 'package:umra_flutter/screens/useful_info_screen.dart';
import 'package:umra_flutter/widgets/arabic_text_widget.dart';
import 'package:umra_flutter/widgets/common/step_note_widget.dart';
import 'package:umra_flutter/widgets/hajj_today_card.dart';

import '../helpers/screen_harness.dart';

DateTime _dateOfHajjDay(int day) {
  var date = DateTime(2027, 4, 1);
  while (true) {
    final hijri = HijriDate.fromDate(date);
    if (hijri.hMonth == 12 && hijri.hDay == day) return date;
    date = DateTime(date.year, date.month, date.day + 1);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  for (final locale in AppLocalizations.supportedLocales) {
    for (final scale in [1.0, 1.3]) {
      testWidgets('новые экраны строятся: $locale, шрифт ×$scale', (
        tester,
      ) async {
        usePhoneViewport(tester);
        final screens = <Widget>[
          const HajjChecklistScreen(),
          const UsefulInfoScreen(),
          for (final step in HajjSteps.allSteps)
            HajjStepDetailScreen(step: step),
          StepDetailScreen(step: UmraSteps.allSteps[1]),
          StepDetailScreen(step: UmraSteps.allSteps[5]),
          for (final category in DuaBookData.allCategories)
            DuaCategoryScreen(category: category),
        ];
        for (final screen in screens) {
          await pumpScreen(tester, screen, locale: locale, textScale: scale);
          expect(tester.takeException(), isNull, reason: '$screen');
          await unmountScreen(tester);
        }
      });
    }

    testWidgets('новые разделы «Полезного» не показывают ключи: $locale', (
      tester,
    ) async {
      usePhoneViewport(tester);
      final guides = UsefulInfoChapters.getChapters().where(
        (c) => c.id.startsWith('guide_'),
      );
      expect(guides, hasLength(13));
      for (final chapter in guides) {
        await pumpScreen(
          tester,
          SubChapterDetailScreen(
            subChapter: SubChapter(
              id: chapter.id,
              titleKey: chapter.titleKey,
              contentKey: chapter.directContentKey!,
            ),
            chapterTitle: '',
          ),
          locale: locale,
        );
        expect(tester.takeException(), isNull);
        expect(find.text(chapter.titleKey), findsNothing);
        expect(find.text(chapter.directContentKey!), findsNothing);
        // Обычный текст не должен попадать в рамку для арабских дуа.
        expect(find.byType(ArabicTextWidget), findsNothing);
        await unmountScreen(tester);
      }
    });
  }

  testWidgets('шаги хаджа содержат карточки «Важно знать»', (tester) async {
    usePhoneViewport(tester);
    const expected = {
      'hajj_tarwiyah': 0,
      'hajj_arafat': 2,
      'hajj_nahr': 4,
      'hajj_tashriq': 1,
      'hajj_wada': 1,
    };
    for (final step in HajjSteps.allSteps) {
      await pumpScreen(
        tester,
        HajjStepDetailScreen(step: step),
        locale: const Locale('ru'),
      );
      final notes = expected[step.id]!;
      expect(find.byType(StepNoteWidget), findsNWidgets(notes));
      await unmountScreen(tester);
    }
  });

  testWidgets('отметка чек-листа сохраняется, сброс её снимает', (
    tester,
  ) async {
    usePhoneViewport(tester);
    await pumpScreen(
      tester,
      const HajjChecklistScreen(),
      locale: const Locale('ru'),
    );
    await tester.tap(find.byType(CheckboxListTile).at(1));
    await tester.pumpAndSettle();
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(PrefsKeys.hajjChecklist), '1:1');
    expect(find.text('1/6'), findsOneWidget);

    await tester.tap(find.byType(IconButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Сбросить'));
    await tester.pumpAndSettle();
    expect(prefs.getString(PrefsKeys.hajjChecklist), '');
    expect(find.text('1/6'), findsNothing);
    await unmountScreen(tester);
  });

  testWidgets('«Сегодня» видна только в дни хаджа', (tester) async {
    usePhoneViewport(tester);
    Future<void> pumpOn(int day) => pumpScreen(
      tester,
      Scaffold(
        body: HajjTodayCard(
          theme: AppTheme.nur,
          now: () => _dateOfHajjDay(day),
        ),
      ),
      locale: const Locale('ru'),
    );

    await pumpOn(9);
    expect(find.text('Сегодня: 9 зу-ль-хиджжа'), findsOneWidget);
    expect(find.text('День Арафа'), findsOneWidget);
    await unmountScreen(tester);

    await pumpOn(20);
    expect(find.textContaining('Сегодня:'), findsNothing);
    await unmountScreen(tester);
  });

  testWidgets('чек-лист в дни хаджа открывается на сегодняшнем дне', (
    tester,
  ) async {
    usePhoneViewport(tester);
    await pumpScreen(
      tester,
      HajjChecklistScreen(now: () => _dateOfHajjDay(12)),
      locale: const Locale('ru'),
    );
    await tester.pumpAndSettle();
    expect(find.text('Сегодня'), findsOneWidget);
    expect(tester.getTopLeft(find.text('Сегодня')).dy, lessThan(300));
    await unmountScreen(tester);
  });

  // Страница, открытая с пустым текстом, выглядит как поломка: так было с
  // «Этикетом» и «Суннами в пути» на арабском.
  testWidgets('ни один раздел «Полезного» не пуст и не показывает ключ', (
    tester,
  ) async {
    usePhoneViewport(tester);
    final sections = [
      for (final chapter in UsefulInfoChapters.getChapters())
        if (chapter.directContentKey != null)
          SubChapter(
            id: chapter.id,
            titleKey: chapter.titleKey,
            contentKey: chapter.directContentKey!,
          )
        else
          ...chapter.subChapters,
    ];
    for (final locale in AppLocalizations.supportedLocales) {
      for (final section in sections) {
        await pumpScreen(
          tester,
          SubChapterDetailScreen(subChapter: section, chapterTitle: ''),
          locale: locale,
        );
        final reason = '$locale ${section.contentKey}';
        expect(tester.takeException(), isNull, reason: reason);
        expect(find.text(section.titleKey), findsNothing, reason: reason);
        expect(find.text(section.contentKey), findsNothing, reason: reason);
        final longest = tester
            .widgetList<Text>(find.byType(Text))
            .map((t) => (t.data ?? t.textSpan?.toPlainText() ?? '').length)
            .fold(0, (a, b) => a > b ? a : b);
        expect(longest, greaterThan(60), reason: reason);
        await unmountScreen(tester);
      }
    }
  });

  testWidgets('каждая страница дуа открывается без ключей вместо текста', (
    tester,
  ) async {
    usePhoneViewport(tester);
    for (final locale in AppLocalizations.supportedLocales) {
      for (final category in DuaBookData.allCategories) {
        for (var i = 0; i < category.duas.length; i++) {
          await pumpScreen(
            tester,
            DuaPageScreen(category: category, initialIndex: i),
            locale: locale,
          );
          final reason = '$locale ${category.duas[i].id}';
          expect(tester.takeException(), isNull, reason: reason);
          expect(
            find.textContaining(RegExp(r'^(dua[A-Z]|hajj_step)')),
            findsNothing,
            reason: reason,
          );
          await unmountScreen(tester);
        }
      }
    }
  });

  test('у каждого дуа указан источник или пояснение', () {
    for (final category in DuaBookData.allCategories) {
      for (final dua in category.duas) {
        expect(
          dua.sources.isNotEmpty || dua.noteKey != null,
          isTrue,
          reason: dua.id,
        );
        expect(dua.arabic, isNot(contains('\uFFFD')), reason: dua.id);
        // Кинжальный алиф перед буквой алиф и ташдид над алифом — опечатки
        // огласовки («لٰا», «إِلَاّ»).
        expect(
          dua.arabic,
          isNot(contains(RegExp('\u0670\u0627|\u0627\u0651'))),
          reason: dua.id,
        );
      }
    }
  });

  test('id дуа уникальны внутри категории', () {
    for (final category in DuaBookData.allCategories) {
      final ids = category.duas.map((d) => d.id).toList();
      expect(ids.toSet(), hasLength(ids.length));
    }
  });
}
