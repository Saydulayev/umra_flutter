import 'package:intl/intl.dart';

/// Число людей для экрана: до 10 000 целиком («1 250»), дальше коротко
/// («12,5 тыс.», «1,2 млн»).
///
/// Округляет только вниз: в текстах рядом стоит «не менее чем».
String shortCount(int count, {String locale = 'ru'}) {
  if (count < 10000) return NumberFormat.decimalPattern(locale).format(count);
  final unit = count < 1000000 ? 1000 : 1000000;
  // Десятые доли показываем, пока целая часть не длиннее двух цифр.
  final step = count < unit * 100 ? unit ~/ 10 : unit;
  return NumberFormat.compact(locale: locale).format(count ~/ step * step);
}
