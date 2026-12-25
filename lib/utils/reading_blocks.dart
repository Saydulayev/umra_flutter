import 'script_detection.dart';

/// Вид блока в длинном тексте.
enum ReadingBlockKind {
  /// «1) Дозволено» — заголовок раздела с номером.
  heading,

  /// «📌 …» — вывод или подзаголовок без номера.
  subheading,

  /// «❗ …» — важное указание на цветной подложке.
  callout,

  /// «• …» или «- …» — пункт списка.
  bullet,

  /// Самостоятельное дуа или аят арабской графикой.
  arabic,

  /// Транслитерация дуа.
  transliteration,

  /// Перевод дуа либо отдельная цитата в «ёлочках».
  quote,

  /// «— …» последним абзацем: источник всего текста.
  footnote,

  paragraph,
}

/// С чего начинается текст, который стоит сразу под арабским дуа.
enum ReadingLead { none, transliteration, translation }

class ReadingBlock {
  final ReadingBlockKind kind;
  final String text;

  /// Номер раздела — только у заголовков.
  final String? number;

  /// Блок продолжает абзац (в исходном тексте перенос строки, а не пустая
  /// строка), поэтому отступ перед ним меньше.
  final bool continues;

  const ReadingBlock(
    this.kind,
    this.text, {
    this.number,
    this.continues = false,
  });
}

final _blankLine = RegExp(r'\n\s*\n');
final _heading = RegExp(r'^(\d+)\)\s*(.+)$');
final _pin = RegExp(r'^📌\s*', unicode: true);
final _callout = RegExp(r'^❗\uFE0F?\s*');
final _bullet = RegExp(r'^(?:•\s*|- )');

/// Разбирает текст из переводов на блоки. Пустые строки и отступы в начале и
/// в конце, которые раньше держали вёрстку, отбрасываются: расстояния задаёт
/// виджет.
///
/// [arabicMinLength] — с какой длины строка с огласовками считается дуа.
/// [transliterated] — абзац после дуа считать транслитерацией.
List<ReadingBlock> parseReadingBlocks(
  String source, {
  ReadingLead lead = ReadingLead.none,
  int arabicMinLength = 40,
  bool transliterated = false,
}) {
  final paragraphs = source
      .split(_blankLine)
      .map(
        (p) => p
            .split('\n')
            .map((line) => line.trim())
            .where((line) => line.isNotEmpty)
            .toList(),
      )
      .where((lines) => lines.isNotEmpty)
      .toList();

  final blocks = <ReadingBlock>[];
  for (int i = 0; i < paragraphs.length; i++) {
    final lines = paragraphs[i];
    final whole = lines.join('\n');

    if (lead == ReadingLead.transliteration && i == 0) {
      blocks.add(ReadingBlock(ReadingBlockKind.transliteration, whole));
      continue;
    }
    final translationIndex = switch (lead) {
      ReadingLead.none => -1,
      ReadingLead.transliteration => 1,
      ReadingLead.translation => 0,
    };
    // «…скажите:» — это уже следующее указание, а не перевод.
    if ((i == translationIndex && !whole.endsWith(':')) || isQuotation(whole)) {
      blocks.add(ReadingBlock(ReadingBlockKind.quote, whole));
      continue;
    }
    if (i > 0 && i == paragraphs.length - 1 && whole.startsWith('— ')) {
      blocks.add(ReadingBlock(ReadingBlockKind.footnote, whole.substring(2)));
      continue;
    }

    if (transliterated &&
        blocks.isNotEmpty &&
        blocks.last.kind == ReadingBlockKind.arabic &&
        !whole.endsWith(':') &&
        !_pin.hasMatch(whole) &&
        !_bullet.hasMatch(whole) &&
        !isStandaloneArabicDua(whole, minLength: arabicMinLength)) {
      blocks.add(ReadingBlock(ReadingBlockKind.transliteration, whole));
      continue;
    }

    for (int l = 0; l < lines.length; l++) {
      final line = lines[l];
      final continues = l > 0;
      final heading = _heading.firstMatch(line);
      if (heading != null) {
        blocks.add(
          ReadingBlock(
            ReadingBlockKind.heading,
            heading.group(2)!,
            number: heading.group(1),
            continues: continues,
          ),
        );
      } else if (_pin.hasMatch(line)) {
        blocks.add(
          ReadingBlock(
            ReadingBlockKind.subheading,
            line.replaceFirst(_pin, ''),
            continues: continues,
          ),
        );
      } else if (_callout.hasMatch(line)) {
        blocks.add(
          ReadingBlock(
            ReadingBlockKind.callout,
            line.replaceFirst(_callout, ''),
            continues: continues,
          ),
        );
      } else if (_bullet.hasMatch(line)) {
        blocks.add(
          ReadingBlock(
            ReadingBlockKind.bullet,
            line.replaceFirst(_bullet, ''),
            continues: continues,
          ),
        );
      } else {
        blocks.add(
          ReadingBlock(
            isStandaloneArabicDua(line, minLength: arabicMinLength)
                ? ReadingBlockKind.arabic
                : ReadingBlockKind.paragraph,
            line,
            continues: continues,
          ),
        );
      }
    }
  }
  return blocks;
}

/// Абзац целиком — цитата: «…», после которой стоит разве что источник.
bool isQuotation(String text) {
  final start = text.startsWith('(') ? 1 : 0;
  if (text.length < start + 2 || text[start] != '«') return false;
  int depth = 0;
  for (int i = start; i < text.length; i++) {
    if (text[i] == '«') depth++;
    if (text[i] == '»') depth--;
    if (depth == 0) {
      final tail = text.length - i - 1;
      return tail <= 75 && i - start > tail;
    }
  }
  return false;
}

/// Ссылка на источник в скобках: «(аль-Бухари 1539; Муслим 1189)»,
/// «[Абу Давуд. Сунан. № 1999]». В скобках есть буква, а в конце — номер.
final RegExp sourceReference = RegExp(
  r'[(\[](?=[^()\[\]]*\p{L})[^()\[\]«]{3,160}?[\s№/:]\d+(?:[–:/-]\d+)*(?:\.\s?\p{L}{1,8})?[)\]]',
  unicode: true,
);

/// Неразрывные пробелы там, где перенос мешает читать: перед ﷺ и перед
/// номером хадиса.
String bindTypography(String text) => text.replaceAll(' ﷺ', '\u00A0ﷺ');

String bindReference(String text) => text.replaceAllMapped(
  RegExp(r'(\p{L}|№|,) (\d)', unicode: true),
  (m) => '${m[1]}\u00A0${m[2]}',
);
