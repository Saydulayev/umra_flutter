import 'package:hijri_date/hijri_date.dart';

/// День обрядов хаджа: число зу-ль-хиджжа (8–13) и индекс шага в
/// HajjSteps.allSteps.
class HajjDay {
  final int day;
  final int stepIndex;

  const HajjDay({required this.day, required this.stepIndex});
}

/// Определяет по календарю Умм аль-Кура, идут ли сейчас дни хаджа.
class HajjDayService {
  HajjDayService._();

  static const int _dhuAlHijjah = 12;

  /// День хаджа на дату [date] или null, если это не 8–13 зу-ль-хиджжа.
  ///
  /// [adjustment] — ручная поправка в днях (−1, 0, +1): начало месяца
  /// объявляют по наблюдению луны, и оно может разойтись с расчётом.
  static HajjDay? forDate(DateTime date, {int adjustment = 0}) {
    final hijri = HijriDate.fromDate(
      DateTime(date.year, date.month, date.day + adjustment),
    );
    if (hijri.hMonth != _dhuAlHijjah) return null;
    return switch (hijri.hDay) {
      8 => const HajjDay(day: 8, stepIndex: 0),
      9 => const HajjDay(day: 9, stepIndex: 1),
      10 => const HajjDay(day: 10, stepIndex: 2),
      11 || 12 || 13 => HajjDay(day: hijri.hDay, stepIndex: 3),
      _ => null,
    };
  }
}
