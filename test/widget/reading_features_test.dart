import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:umra_flutter/constants/app_constants.dart';
import 'package:umra_flutter/l10n/app_localizations.dart';
import 'package:umra_flutter/models/step_model.dart';
import 'package:umra_flutter/screens/dua_book_screen.dart';
import 'package:umra_flutter/screens/janaza_prayer_screen.dart';
import 'package:umra_flutter/screens/step_detail_screen.dart';
import 'package:umra_flutter/screens/useful_info_screen.dart';
import 'package:umra_flutter/utils/platform_icons.dart';
import 'package:umra_flutter/utils/reading_blocks.dart';
import 'package:umra_flutter/widgets/common/list_row.dart';
import 'package:umra_flutter/widgets/common/page_dots_indicator.dart';
import 'package:umra_flutter/widgets/common/reading_text.dart';
import 'package:umra_flutter/widgets/common/step_arabic_section.dart';
import 'package:umra_flutter/widgets/common/step_note_widget.dart';
import 'package:umra_flutter/widgets/common/step_title_widget.dart';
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

  testWidgets('джаназа стоит первой в «Полезном», без подписи и один раз', (
    tester,
  ) async {
    usePhoneViewport(tester);
    await pumpScreen(tester, const UsefulInfoScreen(), locale: ru);
    final row = tester.widget<ListRow>(find.byType(ListRow).first);
    expect(row.title, 'Молитва Джаназа');
    expect(row.highlighted, isTrue);
    expect(find.text('Молитва Джаназа'), findsOneWidget);
    expect(row.subtitle, isNull);
    await tester.tap(find.text('Молитва Джаназа'));
    await tester.pumpAndSettle();
    expect(find.byType(JanazaPrayerScreen), findsOneWidget);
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

  testWidgets('джаназа: переводы видны сразу и с чертой слева', (tester) async {
    usePhoneViewport(tester);
    for (final locale in AppLocalizations.supportedLocales) {
      final l10n = lookupAppLocalizations(locale);
      await pumpScreen(tester, const JanazaPrayerScreen(), locale: locale);
      final quoted = tester
          .widgetList<ReadingText>(find.byType(ReadingText))
          .where((w) => w.quoted)
          .map((w) => w.text);
      expect(quoted, [
        if (l10n.translateSecondTakbirText.isNotEmpty)
          l10n.translateSecondTakbirText,
        l10n.translateThirdTakbirText,
      ], reason: '$locale');
      // Каждый из четырёх такбиров — отдельная арабская карточка.
      expect(
        find.text('اللَّهُ أَكْبَرُ'),
        findsNWidgets(4),
        reason: '$locale',
      );
      expect(tester.takeException(), isNull, reason: '$locale');
      await unmountScreen(tester);
    }
  });

  test('путешествие: у дуа в пути переводы и транслитерация выделены', () {
    for (final locale in AppLocalizations.supportedLocales) {
      final blocks = parseReadingBlocks(
        lookupAppLocalizations(locale).safarSunnahsContent,
      );
      int count(ReadingBlockKind kind) =>
          blocks.where((b) => b.kind == kind).length;
      final code = locale.languageCode;
      expect(count(ReadingBlockKind.heading), 13, reason: code);
      expect(count(ReadingBlockKind.arabic), 8, reason: code);
      expect(count(ReadingBlockKind.quote), code == 'ar' ? 0 : 6, reason: code);
      // По-арабски и на урду транслитерации нет.
      expect(
        count(ReadingBlockKind.transliteration),
        code == 'ar' || code == 'ur' ? 0 : 6,
        reason: code,
      );
    }
  });

  testWidgets(
    'памятка об обязательном стоит в последнем шаге перед заключением',
    (tester) async {
      usePhoneViewport(tester);
      final step = UmraSteps.allSteps.firstWhere((s) => s.id == 'step7');
      for (final locale in AppLocalizations.supportedLocales) {
        final l10n = lookupAppLocalizations(locale);
        final code = locale.languageCode;
        await pumpScreen(tester, StepDetailScreen(step: step), locale: locale);
        final note = find.byType(StepNoteWidget);
        for (final title in [
          l10n.umrahObligatoryTitle,
          l10n.umrahRecommendedTitle,
        ]) {
          expect(
            find.descendant(of: note, matching: find.text(title)),
            findsOneWidget,
            reason: code,
          );
        }
        final texts = tester
            .widgetList<ReadingText>(find.byType(ReadingText))
            .toList();
        expect(texts.map((w) => w.text), [
          l10n.step7MenShortenHair,
          l10n.umrahObligatoryText,
          l10n.umrahRecommendedText,
          l10n.step7DuaAtEnd,
        ], reason: code);

        int count(String text, ReadingBlockKind kind) => parseReadingBlocks(
          text,
          withDuas: true,
        ).where((b) => b.kind == kind).length;
        expect(
          count(l10n.umrahObligatoryText, ReadingBlockKind.numbered),
          4,
          reason: code,
        );
        expect(
          count(l10n.umrahRecommendedText, ReadingBlockKind.bullet),
          6,
          reason: code,
        );
        await unmountScreen(tester);
      }
    },
  );

  test('у намерения на умру в шаге 1 есть перевод на каждом языке', () {
    for (final locale in AppLocalizations.supportedLocales) {
      if (locale.languageCode == 'ar') continue;
      final l10n = lookupAppLocalizations(locale);
      final quotes = parseReadingBlocks(
        l10n.step1TurnToQiblah,
        lead: locale.languageCode == 'ur'
            ? ReadingLead.none
            : ReadingLead.transliteration,
      ).where((b) => b.kind == ReadingBlockKind.quote);
      expect(quotes, hasLength(1), reason: '$locale');
      expect(
        quotes.single.text,
        contains(l10n.duaNiyyahUmrahTrans),
        reason: '$locale',
      );
    }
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
    expect(find.widgetWithText(AppBar, 'Замзам'), findsOneWidget);
    expect(find.byType(PageDotsIndicator), findsOneWidget);
    await tester.fling(find.byType(PageView), const Offset(-300, 0), 1000);
    await settle(tester);
    expect(find.widgetWithText(AppBar, 'Чёрный камень'), findsOneWidget);
    await unmountScreen(tester);
  });

  // По отзыву паломника: оба места искали не там, где они стояли.
  testWidgets('дуа входа в мечеть открывает таваф, умра за другого — сразу '
      'под тальбией', (tester) async {
    usePhoneViewport(tester);
    Finder audio(String name) => find.byWidgetPredicate(
      (w) => w is StepArabicSection && w.audioFileName == name,
    );
    double top(Finder f) => tester.getTopLeft(f).dy;

    for (final locale in AppLocalizations.supportedLocales) {
      final l10n = lookupAppLocalizations(locale);
      Finder title(String text) =>
          find.byWidgetPredicate((w) => w is StepTitleWidget && w.text == text);

      await pumpScreen(
        tester,
        StepDetailScreen(step: UmraSteps.allSteps[0]),
        locale: locale,
      );
      expect(audio('4'), findsNothing, reason: '$locale');
      final forOther = top(title(l10n.step1UmrahForOtherTitle));
      expect(forOther, greaterThan(top(audio('3'))), reason: '$locale');
      expect(
        forOther,
        lessThan(top(title(l10n.step1ConditioningHajj))),
        reason: '$locale',
      );
      await unmountScreen(tester);

      await pumpScreen(
        tester,
        StepDetailScreen(step: UmraSteps.allSteps[1]),
        locale: locale,
      );
      final enter = top(audio('4'));
      expect(
        enter,
        greaterThan(top(title(l10n.step2KaabaText1))),
        reason: '$locale',
      );
      expect(enter, lessThan(top(audio('6'))), reason: '$locale');
      await unmountScreen(tester);
    }
  });

  // Текст «Приблизившись к Сафе, прочтите:» должен стоять прямо над аятом.
  testWidgets('са\'й: карточка «Важно знать» не разрывает текст и дуа', (
    tester,
  ) async {
    usePhoneViewport(tester);
    await pumpScreen(
      tester,
      StepDetailScreen(step: UmraSteps.allSteps[5]),
      locale: ru,
    );
    final note = tester.getTopLeft(find.byType(StepNoteWidget)).dy;
    for (final dua in find.byType(StepArabicSection).evaluate()) {
      final box = dua.renderObject! as RenderBox;
      expect(box.localToGlobal(Offset.zero).dy, lessThan(note));
    }
    await unmountScreen(tester);
  });

  // Намаз часто застаёт паломника посреди тавафа.
  testWidgets('таваф: в карточке «Важно знать» есть пункт о намазе', (
    tester,
  ) async {
    usePhoneViewport(tester);
    for (final locale in AppLocalizations.supportedLocales) {
      final l10n = lookupAppLocalizations(locale);
      await pumpScreen(
        tester,
        StepDetailScreen(step: UmraSteps.allSteps[1]),
        locale: locale,
      );
      final bullets = find.descendant(
        of: find.byType(StepNoteWidget),
        matching: find.text('•'),
      );
      expect(bullets, findsNWidgets(8), reason: '$locale');
      final prayer = l10n.guideNoteTawaf.split('\n').last.substring(2);
      expect(
        find.descendant(
          of: find.byType(StepNoteWidget),
          matching: find.textContaining(prayer, findRichText: true),
        ),
        findsWidgets,
        reason: '$locale',
      );
      await unmountScreen(tester);
    }
  });

  // Без этого при крупном шрифте телефона точка уходит под номер.
  testWidgets('место под номер пункта растёт вместе со шрифтом телефона', (
    tester,
  ) async {
    usePhoneViewport(tester);
    final widths = <double, List<double>>{};
    for (final scale in const [1.0, 2.0]) {
      await pumpScreen(
        tester,
        const Scaffold(
          body: ReadingText(
            '1. Первый пункт\n2. Второй пункт\n• Ещё один',
            withDuas: true,
          ),
        ),
        locale: ru,
        textScale: scale,
      );
      widths[scale] = [
        for (final marker in const ['1.', '2.', '•'])
          tester
              .renderObject<RenderParagraph>(find.text(marker))
              .constraints
              .maxWidth,
      ];
      await unmountScreen(tester);
    }
    expect(widths[2.0], [for (final width in widths[1.0]!) width * 2]);
  });

  test('подготовка к ихраму: пять советов идут списком на всех языках', () {
    for (final locale in AppLocalizations.supportedLocales) {
      final l10n = lookupAppLocalizations(locale);
      for (final text in [
        l10n.preparation_before_ihram_text,
        l10n.hajj_step1_preparation_text,
      ]) {
        final kinds = parseReadingBlocks(text).map((b) => b.kind).take(6);
        expect(kinds, [
          ReadingBlockKind.paragraph,
          for (int i = 0; i < 5; i++) ReadingBlockKind.bullet,
        ], reason: '$locale');
      }
    }
  });

  test('в дуа «и» слитно со словом, запятая с одним пробелом после', () {
    for (final locale in AppLocalizations.supportedLocales) {
      final l10n = lookupAppLocalizations(locale);
      for (final dua in [
        l10n.step1EnteringSacredMosqueDuaArabic,
        l10n.step6RemembranceArabic,
        l10n.step6DuasDuringSaiArabic,
        l10n.step6ExitingSacredMosqueArabic,
      ]) {
        expect(dua, isNot(contains(' ،')), reason: '$locale');
        expect(dua, isNot(matches(RegExp('،[^\\s]'))), reason: '$locale');
        expect(dua, isNot(contains(' وَ ')), reason: '$locale');
      }
    }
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

  testWidgets('счётчик: одна строка, тап по карточке, финиш и сброс', (
    tester,
  ) async {
    usePhoneViewport(tester);
    await pumpScreen(
      tester,
      StepDetailScreen(step: UmraSteps.allSteps[1]),
      locale: ru,
    );
    final counter = find.byType(CounterTapWidget);
    Finder inCounter(Finder f) => find.descendant(of: counter, matching: f);
    await tester.ensureVisible(counter);
    await settle(tester);
    expect(tester.getSize(counter).height, lessThan(100));

    await tester.tap(inCounter(find.byIcon(PlatformIcons.plus)));
    await settle(tester);
    expect(inCounter(find.text('1/7', findRichText: true)), findsOneWidget);
    // Мимо кнопки — по названию: тоже +1; лишние тапы после 7 не считаются.
    for (var i = 0; i < 8; i++) {
      await tester.tapAt(tester.getCenter(counter));
      await settle(tester);
    }
    expect(inCounter(find.text('7/7', findRichText: true)), findsOneWidget);
    expect(inCounter(find.text('Таваф завершён')), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getInt('tawaf_counter'), 7);

    await tester.tap(inCounter(find.byIcon(PlatformIcons.refresh)));
    await settle(tester);
    expect(prefs.getInt('tawaf_counter'), 7, reason: 'сначала вопрос');
    await tester.tap(find.text('Сбросить').last);
    await settle(tester);
    expect(inCounter(find.text('0/7', findRichText: true)), findsOneWidget);
    expect(prefs.getInt('tawaf_counter'), 0);
    await unmountScreen(tester);
  });
}
