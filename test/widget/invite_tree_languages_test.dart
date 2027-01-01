import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:umra_flutter/l10n/app_localizations.dart';
import 'package:umra_flutter/models/invite_tree.dart';
import 'package:umra_flutter/widgets/invite_tree_view.dart';

import '../helpers/invite_tree_harness.dart';
import '../helpers/invite_tree_samples.dart';
import '../helpers/screen_harness.dart';

void main() {
  for (final locale in AppLocalizations.supportedLocales) {
    for (final textScale in [1.0, 2.0]) {
      testWidgets('все тексты на языке $locale, шрифт ×$textScale', (
        tester,
      ) async {
        double top() => tester.getTopLeft(find.byType(InviteTreeView)).dy;
        Future<InviteTreeVisits> show(InviteTree people) async {
          final screen = await openInviteTree(
            tester,
            people: people,
            textScale: textScale,
            locale: locale,
          );
          tester.view.physicalSize =
              const Size(320, 700) * tester.view.devicePixelRatio;
          await tester.pumpAndSettle();
          return screen;
        }

        final l10n = lookupAppLocalizations(locale);
        final screen = await show(InviteTree.empty);
        expect(find.text(l10n.inviteTreeEmpty), findsOneWidget);
        final before = top();
        for (final (event, title) in [
          (screen.openLink, l10n.inviteTreeFirstBuds(1)),
          (screen.openLink, l10n.inviteTreeFirstBuds(2)),
          (screen.install, l10n.inviteTreeFirstLeaf),
          (() => screen.installMany(15), l10n.inviteTreeCame(16, '16')),
        ]) {
          await event();
          await tester.pump(const Duration(milliseconds: 400));
          expect(find.text(title).hitTestable(), findsOneWidget);
          expect(top(), before, reason: title);
          await settleTree(tester);
        }
        await tester.pump(const Duration(seconds: 6));
        await tester.pumpAndSettle();
        for (final people in [demo3, demo300, demo100k]) {
          await unmountScreen(tester);
          await show(people);
          final size = people.installed;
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
