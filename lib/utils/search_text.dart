final _ignored = RegExp('[\u064B-\u0652\u0670\u0640\u06D6-\u06ED\'’‘´`ʿʾ-]');

/// Приводит текст к виду для поиска: без регистра, огласовок и апострофов,
/// «ё» как «е», разные начертания алифа — одной буквой.
String normalizeForSearch(String text) => text
    .toLowerCase()
    .replaceAll(_ignored, '')
    .replaceAll('ё', 'е')
    .replaceAll(RegExp('[أإآٱ]'), 'ا')
    .trim();

/// Все слова запроса есть хотя бы в одном из текстов вместе взятых.
bool matchesQuery(String query, Iterable<String> texts) {
  final words = normalizeForSearch(query).split(RegExp(r'\s+'));
  final haystack = normalizeForSearch(texts.join('\n'));
  return words.every(haystack.contains);
}
