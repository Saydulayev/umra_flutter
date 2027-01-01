import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:umra_flutter/screens/invite_tree_screen.dart';
import 'package:umra_flutter/services/invite_service.dart';
import 'package:umra_flutter/widgets/invite_tree/tree_painter.dart';
import 'package:umra_flutter/widgets/invite_tree_view.dart';

import 'screen_harness.dart';

InviteTreePainter treePainter(WidgetTester tester) => tester
    .widgetList<CustomPaint>(
      find.descendant(
        of: find.byType(InviteTreeView),
        matching: find.byType(CustomPaint),
      ),
    )
    .map((paint) => paint.painter)
    .whereType<InviteTreePainter>()
    .single;

/// Большое дерево раскладывается в изоляте: ждём его по-настоящему.
Future<void> settleTree(WidgetTester tester) async {
  for (int i = 0; i < 100; i++) {
    await tester.pump();
    final view = tester.state<InviteTreeViewState>(find.byType(InviteTreeView));
    if (view.layout?.tree.nodes.length == view.widget.tree.nodes.length) break;
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
  }
  await tester.pumpAndSettle();
}

Future<void> openInviteTree(
  WidgetTester tester, {
  double textScale = 1,
  Locale locale = const Locale('ru'),
  InviteService Function(String key)? createService,
}) async {
  usePhoneViewport(tester);
  stubNotificationsChannel(tester);
  await pumpScreen(
    tester,
    InviteTreeScreen(createService: createService),
    locale: locale,
    textScale: textScale,
  );
  await settleTree(tester);
}
