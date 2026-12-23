import 'package:umra_flutter/l10n/app_localizations.dart';

/// День чек-листа: заголовок и пункты.
typedef HajjChecklistDay = ({String title, List<String> items});

/// Состав чек-листа хаджа и подсчёт отметок.
class HajjChecklist {
  HajjChecklist._();

  /// Дни по порядку HajjSteps.allSteps. В переводах пункты идут по одному на
  /// строку.
  static List<HajjChecklistDay> days(AppLocalizations l10n) => [
    (title: l10n.hajj_step1_title, items: l10n.guideChecklist1.split('\n')),
    (title: l10n.hajj_step2_title, items: l10n.guideChecklist2.split('\n')),
    (title: l10n.hajj_step3_title, items: l10n.guideChecklist3.split('\n')),
    (title: l10n.hajj_step4_title, items: l10n.guideChecklist4.split('\n')),
    (title: l10n.hajj_step5_title, items: l10n.guideChecklist5.split('\n')),
  ];

  /// Отметка пункта [item] дня [day] (оба с нуля), например «3:0».
  static String idOf(int day, int item) => '${day + 1}:$item';

  static int total(List<HajjChecklistDay> days) =>
      days.fold(0, (sum, day) => sum + day.items.length);

  /// Отметки, для которых в чек-листе есть пункт.
  static int doneCount(List<HajjChecklistDay> days, Set<String> checked) => [
    for (int d = 0; d < days.length; d++)
      for (int i = 0; i < days[d].items.length; i++)
        if (checked.contains(idOf(d, i))) i,
  ].length;
}
