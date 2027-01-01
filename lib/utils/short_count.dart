import 'package:intl/intl.dart';

/// Число людей для экрана: до 10 000 целиком («1 250»), дальше коротко
/// («12,5 тыс.», «1,2 млн»), по правилам языка [locale].
///
/// Округляет только вниз, чтобы не приписать лишних людей.
String shortCount(int count, {required String locale}) {
  final whole = NumberFormat.decimalPattern(locale);
  if (count < 10000) return whole.format(count);
  final unit = count < 1000000 ? 1000 : 1000000;
  // Десятые доли показываем, пока целая часть не длиннее двух цифр.
  final step = count < unit * 100 ? unit ~/ 10 : unit;
  final rounded = count ~/ step * step;
  final short = NumberFormat.compact(locale: locale).format(rounded);
  // По-немецки тысячи не сокращаются: пишем «12.500», а не «12500».
  return int.tryParse(short) == null ? short : whole.format(rounded);
}

/// Прибавка: «+15». В тексте справа налево знак без отметки направления
/// оказался бы с другой стороны числа.
String addedCount(int count, {required String locale}) =>
    '${Bidi.isRtlLanguage(locale) ? '\u200E' : ''}'
    '+${shortCount(count, locale: locale)}';
