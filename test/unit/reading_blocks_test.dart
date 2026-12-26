import 'package:flutter_test/flutter_test.dart';
import 'package:umra_flutter/utils/reading_blocks.dart';
import 'package:umra_flutter/utils/search_text.dart';

void main() {
  List<ReadingBlockKind> kinds(String text, {ReadingLead? lead}) => [
    for (final b in parseReadingBlocks(text, lead: lead ?? ReadingLead.none))
      b.kind,
  ];

  group('parseReadingBlocks', () {
    test('заголовки, пункты, абзацы и источник', () {
      final blocks = parseReadingBlocks(
        '\n1) Дозволено\n• Мыться\n• Сменить одежду\n\nАбзац.\n\n— Источник',
      );
      expect(blocks.map((b) => b.kind), [
        ReadingBlockKind.heading,
        ReadingBlockKind.bullet,
        ReadingBlockKind.bullet,
        ReadingBlockKind.paragraph,
        ReadingBlockKind.footnote,
      ]);
      expect(blocks.first.number, '1');
      expect(blocks.first.text, 'Дозволено');
      expect(blocks[1].text, 'Мыться');
      expect(blocks.last.text, 'Источник');
    });

    test('строка с «❗» — выделенное указание без самого знака', () {
      final blocks = parseReadingBlocks('Начните таваф.\n❗ Обнажите плечо.');
      expect(blocks.map((b) => b.kind), [
        ReadingBlockKind.paragraph,
        ReadingBlockKind.callout,
      ]);
      expect(blocks.last.text, 'Обнажите плечо.');
    });

    test('под дуа: транслитерация, перевод, указание', () {
      expect(
        kinds(
          'Рабби-гфир\n\nГосподи, прости\n\nЗатем скажите:',
          lead: ReadingLead.transliteration,
        ),
        [
          ReadingBlockKind.transliteration,
          ReadingBlockKind.quote,
          ReadingBlockKind.paragraph,
        ],
      );
      // Вместо перевода сразу указание — не цитата.
      expect(
        kinds(
          'Рабби-гфир\n\nЗатем скажите:',
          lead: ReadingLead.transliteration,
        ).last,
        ReadingBlockKind.paragraph,
      );
    });

    test('текст с дуа: такбир с транслитерацией, номера, случаи', () {
      final blocks = parseReadingBlocks(
        'Скажите:\n\nاللَّهُ أَكْبَرُ - Аллаху Акбар\n\n1 Фатиха\n\n2. Салават\n\n'
        'Один мужчина\n– Форма: لَهُ',
        withDuas: true,
        transliterated: true,
      );
      expect(blocks.map((b) => b.kind), [
        ReadingBlockKind.paragraph,
        ReadingBlockKind.arabic,
        ReadingBlockKind.transliteration,
        ReadingBlockKind.numbered,
        ReadingBlockKind.numbered,
        ReadingBlockKind.subheading,
        ReadingBlockKind.bullet,
      ]);
      expect(blocks[1].text, 'اللَّهُ أَكْبَرُ');
      expect(blocks[2].text, 'Аллаху Акбар');
      expect(blocks[3].number, '1');
    });

    test('метки «> » и «~ » задают вид абзаца и не видны', () {
      final blocks = parseReadingBlocks(
        'بِسْمِ اللَّهِ\n\n~ Бисмиллях\n\n> "Перевод"',
      );
      expect(blocks.map((b) => b.kind), [
        ReadingBlockKind.arabic,
        ReadingBlockKind.transliteration,
        ReadingBlockKind.quote,
      ]);
      expect(blocks.map((b) => b.text).skip(1), ['Бисмиллях', '"Перевод"']);
      expect(withoutLayoutMarks('> "Перевод"'), '"Перевод"');
    });

    test('ни одна строка текста не теряется', () {
      const text = '📌 Вывод\n- пункт\n\n«Цитата» (Муслим 1)\n\nТекст';
      final joined = parseReadingBlocks(text).map((b) => b.text).join(' ');
      for (final part in ['Вывод', 'пункт', '«Цитата» (Муслим 1)', 'Текст']) {
        expect(joined, contains(part));
      }
    });
  });

  test('sourceReference находит источники, но не обычные скобки', () {
    expect(sourceReference.hasMatch('(аль-Бухари 1539; Муслим 1189)'), isTrue);
    expect(sourceReference.hasMatch('(например, зонт)'), isFalse);
    const nested = '(аль-Бухари (357), Муслим (336))';
    expect(sourceReference.stringMatch('Текст $nested.'), nested);
  });

  group('matchesQuery', () {
    test('регистр, ё, апострофы и порядок слов не важны', () {
      expect(matchesQuery('чёрный КАМЕНЬ', ['Камень черный']), isTrue);
      expect(matchesQuery('арафат', ["День 'Арафата"]), isTrue);
      expect(matchesQuery('таваф мина', ['Таваф']), isFalse);
    });

    test('арабский текст ищется без огласовок', () {
      expect(matchesQuery('ربنا اتنا', ['رَبَّنَا آتِنَا']), isTrue);
    });
  });
}
