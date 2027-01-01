import 'package:flutter_test/flutter_test.dart';
import 'package:umra_flutter/utils/short_count.dart';

void main() {
  test('большие числа сокращаются и округляются только вниз', () {
    for (final (count, text) in [
      (0, '0'),
      (950, '950'),
      (1250, '1 250'),
      (9999, '9 999'),
      (10000, '10 тыс.'),
      (12540, '12,5 тыс.'),
      (12599, '12,5 тыс.'),
      (99999, '99,9 тыс.'),
      (100000, '100 тыс.'),
      (999999, '999 тыс.'),
      (1000000, '1 млн'),
      (1260000, '1,2 млн'),
      (99990000, '99,9 млн'),
      (123900000, '123 млн'),
    ]) {
      // Число не отрывается от «тыс.» при переносе строки.
      expect(shortCount(count, locale: 'ru'), text.replaceAll(' ', '\u00A0'));
    }
  });

  test('на каждом языке число пишется по-своему', () {
    for (final (locale, count, text) in [
      ('en', 12540, '12.5K'),
      ('de', 1250, '1.250'),
      ('de', 12540, '12.500'),
      ('de', 1260000, '1,2 Mio.'),
      ('ar', 12540, '12.5 ألف'),
    ]) {
      final short = shortCount(count, locale: locale);
      expect(short.replaceAll('\u00A0', ' '), text);
    }
    expect(addedCount(15, locale: 'ru'), '+15');
    expect(addedCount(15, locale: 'ar'), '\u200E+15');
  });
}
