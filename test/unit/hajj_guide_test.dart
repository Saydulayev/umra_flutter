import 'package:flutter_test/flutter_test.dart';
import 'package:hijri_date/hijri_date.dart';
import 'package:umra_flutter/services/hajj_day_service.dart';

/// Григорианская дата 1-го зу-ль-хиджжа 1448 по тому же календарю, что и в
/// приложении.
DateTime _firstOfDhuAlHijjah() {
  var date = DateTime(2027, 4, 1);
  while (true) {
    final hijri = HijriDate.fromDate(date);
    if (hijri.hMonth == 12 && hijri.hDay == 1) return date;
    date = DateTime(date.year, date.month, date.day + 1);
  }
}

void main() {
  group('HajjDayService', () {
    final first = _firstOfDhuAlHijjah();
    DateTime day(int n) => DateTime(first.year, first.month, first.day + n - 1);

    test('8–13 зу-ль-хиджжа ведут на нужный шаг, остальные дни — нет', () {
      final steps = {
        for (var n = 1; n <= 20; n++)
          n: HajjDayService.forDate(day(n))?.stepIndex,
      };
      expect(steps[7], isNull);
      expect(steps[8], 0);
      expect(steps[9], 1);
      expect(steps[10], 2);
      expect([steps[11], steps[12], steps[13]], [3, 3, 3]);
      expect(steps[14], isNull);
    });

    test('те же числа другого месяца не считаются хаджем', () {
      expect(HajjDayService.forDate(DateTime(2026, 12, 22)), isNull);
      expect(HajjDayService.forDate(day(9 - 29)), isNull);
    });
  });
}
