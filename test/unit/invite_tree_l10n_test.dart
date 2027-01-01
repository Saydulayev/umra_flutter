import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:umra_flutter/l10n/app_localizations.dart';

void main() {
  test('слово «человек» склоняется по числу', () {
    for (final (language, count, came) in [
      ('ru', 21, 'По вашей ссылке пришёл\nпримерно 21 человек'),
      ('ru', 2, 'По вашей ссылке пришли\nпримерно 2 человека'),
      ('ru', 11, 'По вашей ссылке пришли\nпримерно 11 человек'),
      ('ru', 24, 'По вашей ссылке пришли\nпримерно 24 человека'),
      ('ru', 10000, 'По вашей ссылке пришли\nпримерно 10000 человек'),
      ('ar', 2, 'وصل عبر رابطك\nشخصان تقريبًا'),
      ('ar', 5, 'وصل عبر رابطك\nنحو 5 أشخاص'),
      ('ar', 16, 'وصل عبر رابطك\nنحو 16 شخصًا'),
      ('ar', 10000, 'وصل عبر رابطك\nنحو 10000 شخص'),
    ]) {
      final l10n = lookupAppLocalizations(Locale(language));
      expect(l10n.inviteTreeCame(count, '$count'), came);
    }
    final ru = lookupAppLocalizations(const Locale('ru'));
    expect(
      ru.inviteTreeBranchReached(1, '1'),
      endsWith('до\u00A01\u00A0человека'),
    );
    expect(
      ru.inviteTreeBranchReached(3, '3'),
      endsWith('до\u00A03\u00A0человек'),
    );
    expect(
      ru.inviteTreeBranchReached(21, '21'),
      endsWith('до\u00A021\u00A0человека'),
    );
  });

  test('заголовок дерева на каждом языке ровно в две строки', () {
    for (final locale in AppLocalizations.supportedLocales) {
      final l10n = lookupAppLocalizations(locale);
      for (final title in [
        l10n.inviteTreeEmpty,
        l10n.inviteTreeFirstBuds(1),
        l10n.inviteTreeFirstBuds(2),
        l10n.inviteTreeFirstLeaf,
        for (final count in [2, 5, 16, 100, 10000])
          l10n.inviteTreeCame(count, '$count'),
      ]) {
        expect(title.split('\n'), hasLength(2), reason: '$locale: $title');
      }
    }
  });
}
