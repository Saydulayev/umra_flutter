import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:umra_flutter/l10n/app_localizations.dart';
import 'package:umra_flutter/widgets/invite_tree_view.dart';

import '../helpers/invite_tree_harness.dart';
import '../helpers/screen_harness.dart';

void main() {
  for (final locale in AppLocalizations.supportedLocales) {
    for (final textScale in [1.0, 2.0]) {
      testWidgets('все тексты на языке $locale, шрифт ×$textScale', (
        tester,
      ) async {
        await openInviteTree(tester, textScale: textScale, locale: locale);
        tester.view.physicalSize =
            const Size(320, 700) * tester.view.devicePixelRatio;
        await tester.pumpAndSettle();
        final l10n = lookupAppLocalizations(locale);
        final sizes = find.byType(CupertinoSlidingSegmentedControl<int>);
        double top() =>
            tester.getTopLeft(find.byType(InviteTreeView)).dy -
            tester.getTopLeft(sizes).dy;
        Future<void> show(int size) async {
          tester
              .widget<CupertinoSlidingSegmentedControl<int>>(sizes)
              .onValueChanged(size);
          await settleTree(tester);
        }

        await show(0);
        expect(find.text(l10n.inviteTreeEmpty), findsOneWidget);
        final before = top();
        for (final (event, title) in [
          ('Открыли ссылку', l10n.inviteTreeFirstBuds(1)),
          ('Открыли ссылку', l10n.inviteTreeFirstBuds(2)),
          ('Скачали', l10n.inviteTreeFirstLeaf),
          ('Сразу 15', l10n.inviteTreeCame(16, '16')),
        ]) {
          await tester.ensureVisible(find.text(event));
          await tester.tap(find.text(event));
          await tester.pump(const Duration(milliseconds: 400));
          expect(find.text(title).hitTestable(), findsOneWidget);
          expect(top(), before, reason: title);
          await settleTree(tester);
        }
        await tester.pump(const Duration(seconds: 6));
        await tester.pumpAndSettle();
        for (final size in [3, 300, 100000]) {
          await show(size);
          expect(top(), before, reason: '$size');
          for (final branch in treePainter(
            tester,
          ).layout.twigs.values.take(12)) {
            tester
                .widget<InviteTreeView>(find.byType(InviteTreeView))
                .onBranchSelected(branch.branch);
            await tester.pumpAndSettle();
            expect(top(), before, reason: '$size, ветвь ${branch.branch}');
          }
        }
        expect(tester.takeException(), isNull);
        await unmountScreen(tester);
      });
    }
  }
}
