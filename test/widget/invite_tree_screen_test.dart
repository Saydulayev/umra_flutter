import 'package:flutter/cupertino.dart' show CupertinoSlidingSegmentedControl;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:umra_flutter/screens/invite_tree_screen.dart';
import 'package:umra_flutter/widgets/invite_tree/tree_layout.dart';
import 'package:umra_flutter/widgets/invite_tree/tree_motion.dart';
import 'package:umra_flutter/widgets/invite_tree/tree_painter.dart';
import 'package:umra_flutter/widgets/invite_tree_view.dart';

import '../helpers/screen_harness.dart';

const _hint = 'Нажмите на ветвь, чтобы узнать о ней';

InviteTreePainter _painter(WidgetTester tester) => tester
    .widgetList<CustomPaint>(
      find.descendant(
        of: find.byType(InviteTreeView),
        matching: find.byType(CustomPaint),
      ),
    )
    .map((paint) => paint.painter)
    .whereType<InviteTreePainter>()
    .single;

/// Где на экране сейчас видна точка дерева [point].
Offset _onScreen(WidgetTester tester, Offset point) {
  final painter = _painter(tester);
  final camera = painter.motion?.cameraAt(painter.ms) ?? TreeCamera.home;
  final box = tester.getRect(find.byType(InviteTreeView));
  final middle = TreeLayout.size.center(Offset.zero);
  final onCanvas = (point - camera.center) * camera.zoom + middle;
  return box.topLeft + onCanvas * (box.width / TreeLayout.size.width);
}

/// Большое дерево раскладывается в изоляте: ждём его по-настоящему.
Future<void> _settle(WidgetTester tester) async {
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

Future<void> _open(WidgetTester tester, {double textScale = 1}) async {
  usePhoneViewport(tester);
  stubNotificationsChannel(tester);
  await pumpScreen(
    tester,
    const InviteTreeScreen(),
    locale: const Locale('ru'),
    textScale: textScale,
  );
  await _settle(tester);
}

void main() {
  for (final textScale in [1.0, 1.3, 2.0]) {
    testWidgets('все состояния макета, шрифт ×$textScale', (tester) async {
      await _open(tester, textScale: textScale);
      for (final (size, title) in [
        ('0', 'Ваше дерево\nждёт первой ветви'),
        ('300', 'Приложение дошло\nне менее чем до 300 человек'),
        ('3', 'Приложение дошло\nне менее чем до 3 человек'),
        ('30', 'Приложение дошло\nне менее чем до 30 человек'),
      ]) {
        // Переключатель стоит выше чисел под деревом.
        await tester.tap(find.text(size).first);
        await _settle(tester);
        expect(find.text(title), findsOneWidget);
        expect(_painter(tester).motion, isNull);
        expect(tester.takeException(), isNull);
      }
      await unmountScreen(tester);
    });
  }

  for (final (width, textScale) in [(402.0, 1.0), (320.0, 1.0), (402.0, 1.3)]) {
    testWidgets('тексты не двигают дерево: $width, шрифт ×$textScale', (
      tester,
    ) async {
      await _open(tester, textScale: textScale);
      tester.view.physicalSize =
          Size(width, 874) * tester.view.devicePixelRatio;
      await tester.pumpAndSettle();
      double top() =>
          tester.getTopLeft(find.byType(InviteTreeView)).dy -
          tester
              .getTopLeft(find.byType(CupertinoSlidingSegmentedControl<int>))
              .dy;

      await tester.tap(find.text('0').first);
      await _settle(tester);
      final before = top();
      for (final event in [
        'Открыли ссылку',
        'Установили',
        'Открыли ссылку',
        'Сразу 15',
      ]) {
        await tester.ensureVisible(find.text(event).first);
        await tester.tap(find.text(event).first);
        await tester.pump(const Duration(milliseconds: 400));
        expect(top(), before, reason: event);
        await _settle(tester);
        expect(top(), before, reason: event);
      }
      await tester.pump(const Duration(seconds: 6));
      await tester.pumpAndSettle();
      expect(top(), before);
      await unmountScreen(tester);
    });
  }

  testWidgets('выше выбранной ветви ствол бледнеет плавно', (tester) async {
    await _open(tester);
    await tester.tap(find.text('300'));
    await _settle(tester);
    expect(_painter(tester).dimAlong(null, 1), 0);

    // Ветвь, которая отходит от ствола ниже верхушки.
    final layout = _painter(tester).layout;
    final branch = layout.twigs.values.firstWhere(
      (t) => t.attach == null && !t.isBough && t.forkAt < 0.7,
    );
    await tester.tapAt(_onScreen(tester, branch.tip));
    await tester.pumpAndSettle();
    final painter = _painter(tester);
    expect(painter.highlightOf(branch.id), 1);
    expect(painter.dimAlong(null, branch.forkAt), 0);
    expect(painter.dimAlong(null, 1), 1);
    for (double t = 0; t < 1; t += 0.01) {
      final step = painter.dimAlong(null, t + 0.01) - painter.dimAlong(null, t);
      expect(step, inInclusiveRange(0, 0.1));
    }
    // Сучья с чужими ветвями бледнеют целиком.
    for (final bough in layout.twigs.values.where((t) => t.branch == null)) {
      expect(painter.dimAlong(bough.id, 0), 1);
    }
    await unmountScreen(tester);
  });

  testWidgets('нажатие выделяет ветвь, повторное — снимает', (tester) async {
    await _open(tester);
    final painter = _painter(tester);
    final leaf = painter.layout.people.firstWhere((t) => t.depth == 2);
    final position = _onScreen(tester, leaf.tip);

    await tester.tapAt(position);
    await tester.pumpAndSettle();
    expect(find.textContaining('Эта ветвь дошла ещё до'), findsOneWidget);
    expect(_painter(tester).highlightOf(leaf.branch!), 1);

    await tester.tapAt(position);
    await tester.pumpAndSettle();
    expect(find.text(_hint), findsOneWidget);
    await unmountScreen(tester);
  });

  testWidgets('события: почка, лист и сразу 15 человек', (tester) async {
    await _open(tester);
    await tester.tap(find.text('Открыли ссылку'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.textContaining('Кто-то открыл').hitTestable(), findsOneWidget);
    await _settle(tester);

    await tester.tap(find.text('Установили').first);
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Ваше дерево выросло: +1'), findsOneWidget);
    await _settle(tester);

    await tester.tap(find.text('Сразу 15'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Ваше дерево выросло: +15'), findsOneWidget);
    await _settle(tester);
    expect(
      find.text('Приложение дошло\nне менее чем до 46 человек'),
      findsOneWidget,
    );

    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
    expect(find.text(_hint), findsOneWidget);
    await unmountScreen(tester);
  });

  testWidgets('когда на рисунке видны не все, об этом сказано', (tester) async {
    await _open(tester);
    await tester.tap(find.text('300'));
    await _settle(tester);
    final note = find.textContaining('Дерево стало таким большим');
    // 335 человек с почками, после первых пятнадцати — ровно предел.
    await tester.tap(find.text('Сразу 15'));
    await tester.pumpAndSettle();
    expect(note, findsNothing);
    await tester.tap(find.text('Сразу 15'));
    await tester.pumpAndSettle();
    expect(note, findsOneWidget);
    expect(
      find.text('Приложение дошло\nне менее чем до 330 человек'),
      findsOneWidget,
    );
    await tester.pump(const Duration(seconds: 6));
    await unmountScreen(tester);
  });

  testWidgets('два события подряд не дёргают камеру', (tester) async {
    await _open(tester);
    double zoom() {
      final painter = _painter(tester);
      return painter.motion?.cameraAt(painter.ms).zoom ?? 1;
    }

    await tester.tap(find.text('Открыли ссылку'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1000));
    double last = zoom();
    expect(last, greaterThan(1.4));
    await tester.tap(find.text('Установили').first);
    while (_painter(tester).motion != null) {
      await tester.pump(const Duration(milliseconds: 16));
      expect((zoom() - last).abs(), lessThan(0.06));
      last = zoom();
    }
    expect(last, 1);
    await tester.pump(const Duration(seconds: 6));
    await unmountScreen(tester);
  });

  testWidgets('во время события выбирается ветвь под пальцем', (tester) async {
    await _open(tester);
    await tester.tap(find.text('300'));
    await _settle(tester);
    await tester.tap(find.text('Открыли ссылку'));
    await tester.pump();
    for (int i = 0; i < 100 && _painter(tester).motion == null; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump();
    }
    await tester.pump(const Duration(milliseconds: 1000));

    final painter = _painter(tester);
    final camera = painter.motion!.cameraAt(painter.ms);
    expect(camera.zoom, greaterThan(2));
    final nearest = painter.layout.people.reduce(
      (a, b) =>
          (a.tip - camera.center).distance < (b.tip - camera.center).distance
          ? a
          : b,
    );
    await tester.tapAt(_onScreen(tester, nearest.tip));
    await tester.pumpAndSettle();
    expect(_painter(tester).highlightOf(nearest.branch!), 1);
    await unmountScreen(tester);
  });

  testWidgets('ветер сам затихает', (tester) async {
    await _open(tester);
    await tester.tap(find.text('3').first);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 2900));
    await tester.pump(const Duration(seconds: 3));
    expect(_painter(tester).sway, isNotNull);
    await tester.pump(const Duration(seconds: 8));
    await tester.pump(const Duration(seconds: 3));
    expect(_painter(tester).sway, isNull);
    expect(tester.binding.hasScheduledFrame, isFalse);
    await unmountScreen(tester);
  });
}
