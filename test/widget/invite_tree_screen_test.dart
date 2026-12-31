import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/cupertino.dart' show CupertinoSlidingSegmentedControl;
import 'package:flutter/foundation.dart'
    show debugDefaultTargetPlatformOverride;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:umra_flutter/models/app_theme.dart';
import 'package:umra_flutter/models/invite_tree.dart';
import 'package:umra_flutter/screens/invite_tree_screen.dart';
import 'package:umra_flutter/services/invite_service.dart';
import 'package:umra_flutter/widgets/invite_tree/tree_layout.dart';
import 'package:umra_flutter/widgets/invite_tree/tree_motion.dart';
import 'package:umra_flutter/widgets/invite_tree/tree_painter.dart';
import 'package:umra_flutter/widgets/invite_tree_view.dart';

import '../helpers/fake_invite_server.dart';
import '../helpers/screen_harness.dart';

const _most = '100\u00A0тыс.';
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

Future<void> _open(
  WidgetTester tester, {
  double textScale = 1,
  InviteService Function(String key)? createService,
}) async {
  usePhoneViewport(tester);
  stubNotificationsChannel(tester);
  await pumpScreen(
    tester,
    InviteTreeScreen(createService: createService),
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
        ('300', 'По вашей ссылке пришли\nпримерно 300 человек'),
        (_most, 'По вашей ссылке пришли\nпримерно 100\u00A0тыс. человек'),
        ('3', 'По вашей ссылке пришли\nпримерно 3 человека'),
        ('30', 'По вашей ссылке пришли\nпримерно 30 человек'),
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
        'Скачали',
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

      // Самые длинные тексты — у самого большого дерева.
      await tester.ensureVisible(find.text(_most).first);
      await tester.tap(find.text(_most).first);
      await _settle(tester);
      expect(top(), before);
      await tester.ensureVisible(find.text('Сразу 15'));
      await tester.tap(find.text('Сразу 15'));
      await tester.pump(const Duration(milliseconds: 400));
      expect(top(), before);
      if (textScale == 1) {
        final title = tester.renderObject<RenderParagraph>(
          find.textContaining('По вашей ссылке').hitTestable(),
        );
        // Ровно две строки, даже на узком экране.
        final line = title.text.style!.fontSize! * 1.25;
        expect(title.size.height, closeTo(line * 2, 1));
      }
      await tester.pump(const Duration(seconds: 6));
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
    expect(
      find.textContaining('Эта ветвь дошла ещё примерно до'),
      findsOneWidget,
    );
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

    await tester.tap(find.text('Скачали').first);
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Ваше дерево выросло: +1'), findsOneWidget);
    await _settle(tester);

    await tester.tap(find.text('Сразу 15'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Ваше дерево выросло: +15'), findsOneWidget);
    await _settle(tester);
    expect(
      find.text('По вашей ссылке пришли\nпримерно 46 человек'),
      findsOneWidget,
    );

    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
    expect(find.text(_hint), findsOneWidget);
    await unmountScreen(tester);
  });

  testWidgets('под кнопкой сказано, ради чего делиться', (tester) async {
    await _open(tester, textScale: 2);
    final hadith = find.textContaining('Кто указал на');
    await tester.ensureVisible(hadith);
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(hadith).dy,
      greaterThan(tester.getBottomLeft(find.byType(ElevatedButton)).dy),
    );
    expect(find.text('Хадис, Муслим\u00A01893'), findsOneWidget);
    expect(find.textContaining('ради довольства Аллаха'), findsOneWidget);
    expect(find.textContaining('нет имён'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await unmountScreen(tester);
  });

  testWidgets('первого человека встречают свои слова', (tester) async {
    await _open(tester);
    await tester.tap(find.text('0').first);
    await _settle(tester);
    for (final (event, title) in [
      ('Открыли ссылку', 'На вашем дереве\nпервая почка'),
      ('Открыли ссылку', 'На вашем дереве\nпервые почки'),
      ('Скачали', 'На вашем дереве\nпервый лист'),
      ('Скачали', 'По вашей ссылке пришли\nпримерно 2 человека'),
    ]) {
      await tester.tap(find.text(event).first);
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text(title), findsOneWidget);
      await _settle(tester);
    }
    // Слова согласуются с числом.
    for (int count = 3; count <= 22; count++) {
      await tester.tap(find.text('Скачали').first);
      await _settle(tester);
      final title = switch (count) {
        3 || 4 || 22 => 'По вашей ссылке пришли\nпримерно $count человека',
        21 => 'По вашей ссылке пришёл\nпримерно $count человек',
        _ => 'По вашей ссылке пришли\nпримерно $count человек',
      };
      expect(find.text(title), findsOneWidget);
    }
    await tester.pump(const Duration(seconds: 6));
    await unmountScreen(tester);
  });

  testWidgets('подписи чисел короткие, а вслух читаются целиком', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _open(tester);
    for (final (label, spoken) in [
      ('посмотрели', '4\nоткрыли ссылку, но ещё не скачали'),
      ('скачивают', '30\nскачивают приложение'),
      ('поделились', '10\nподелились дальше'),
    ]) {
      expect(tester.getSemantics(find.text(label)).label, spoken);
    }
    handle.dispose();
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
    expect(find.text('Ваше дерево выросло: +15'), findsOneWidget);
    await tester.tap(find.text('Сразу 15'));
    await tester.pumpAndSettle();
    expect(note, findsOneWidget);
    // Новых листьев на рисунке нет, и новость этого не обещает.
    expect(find.text('Приложение скачивают ещё: +15'), findsOneWidget);
    expect(
      find.text('По вашей ссылке пришли\nпримерно 330 человек'),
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
    await tester.tap(find.text('Скачали').first);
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

  for (final (size, event) in [
    ('0', 'Скачали'),
    ('30', 'Открыли ссылку'),
    // Крона раскладывается заново, части кроны меняются.
    ('30', 'Сразу 15'),
  ]) {
    testWidgets('событие не обрывает ветер: $size, $event', (tester) async {
      await _open(tester);
      await tester.tap(find.text('3').first);
      await _settle(tester);
      await tester.tap(find.text(size).first);
      for (int i = 0; i < 5; i++) {
        await tester.pump();
      }
      // Ждём, пока дерево вырастет и заметно качнётся.
      for (int i = 0; i < 100; i++) {
        await tester.pump(const Duration(milliseconds: 100));
        final sway = _painter(tester).sway;
        if (sway != null && sway(0).abs() > 0.01) break;
      }

      // Где листья и верхушка ствола видны на самом деле, вместе с наклоном.
      Map<int, Offset> visible() {
        final painter = _painter(tester);
        final layout = painter.layout;
        final isSprout = layout.params.wood < 1;
        Offset tilted(Offset p, Offset pivot, int group) {
          final angle = painter.sway?.call(isSprout ? 0 : group) ?? 0;
          final d = p - pivot;
          return pivot +
              Offset(
                d.dx * math.cos(angle) - d.dy * math.sin(angle),
                d.dx * math.sin(angle) + d.dy * math.cos(angle),
              );
        }

        return {
          if (isSprout) -1000: tilted(layout.trunk.d, TreeLayout.root, 0),
          for (final twig in layout.people)
            twig.id: tilted(
              twig.tip,
              isSprout ? TreeLayout.root : layout.twigs[twig.group]!.curve.a,
              twig.group,
            ),
        };
      }

      final before = visible();
      expect(_painter(tester).sway!(0).abs(), greaterThan(0.01));
      await tester.tap(find.text(event).first);
      await tester.pump();
      expect(_painter(tester).motion, isNotNull);
      final after = visible();
      for (final MapEntry(:key, :value) in before.entries) {
        expect((after[key]! - value).distance, lessThan(0.2), reason: '$key');
      }
      await _settle(tester);
      await tester.pump(const Duration(seconds: 11));
      await unmountScreen(tester);
    });
  }

  testWidgets('соседние ветви на одном суку сменяются плавно', (tester) async {
    InviteTree tree = InviteTree.empty;
    for (int i = 0; i < 30; i++) {
      tree = tree.adding(parentId: null, installed: true);
    }
    final layout = TreeLayout(tree);
    final first = layout.people.firstWhere((t) => (t.attach ?? 0) < 0);
    final second = layout.people.lastWhere((t) => t.attach == first.attach);
    expect(first.branch, isNot(second.branch));

    int? selected = first.branch;
    late StateSetter update;
    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: SizedBox(
            width: 390,
            child: StatefulBuilder(
              builder: (context, setState) {
                update = setState;
                return InviteTreeView(
                  tree: tree,
                  theme: AppTheme.nur,
                  selectedBranch: selected,
                  onBranchSelected: (_) {},
                  semanticsLabel: '',
                );
              },
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    for (final next in [second.branch, first.branch]) {
      update(() => selected = next);
      await tester.pump();
      final frames = <Uint8List>[];
      for (int i = 0; i < 18; i++) {
        final recorder = ui.PictureRecorder();
        _painter(tester).paint(Canvas(recorder), TreeLayout.size);
        final picture = recorder.endRecording();
        await tester.runAsync(() async {
          final image = await picture.toImage(390, 404);
          final data = await image.toByteData();
          frames.add(data!.buffer.asUint8List());
        });
        await tester.pump(const Duration(milliseconds: 16));
      }
      // Ни одна точка не проходит весь путь за один кадр.
      int jumps = 0;
      for (int i = 0; i < frames.first.length; i++) {
        if (i % 4 == 3) continue;
        int low = 255, high = 0, step = 0;
        for (int f = 0; f < frames.length; f++) {
          final value = frames[f][i];
          low = math.min(low, value);
          high = math.max(high, value);
          if (f > 0) step = math.max(step, (value - frames[f - 1][i]).abs());
        }
        if (high - low >= 12 && step > (high - low) * 0.5) jumps++;
      }
      expect(jumps, 0);
    }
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

  testWidgets('живое дерево растёт, когда приходят люди', (tester) async {
    final server = FakeInviteServer();
    await _open(tester, createService: server.service);
    await tester.tap(find.text('Живое'));
    await _settle(tester);
    expect(find.text('Ваше дерево\nждёт первой ветви'), findsOneWidget);
    expect(server.requests, 0);

    // На Android вопроса нет: магазин сам передаёт приглашение.
    final share = find.text('Поделиться приложением');
    await tester.ensureVisible(share);
    await tester.tap(share);
    await tester.pumpAndSettle();
    expect(find.text('Вас кто-то пригласил?'), findsNothing);
    expect(find.text('Отправьте вашу ссылку'), findsOneWidget);
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    final service = server.service();
    await service.saved();
    final me = inviteCode(service);

    server.open('friend', parent: me);
    await tester.pump(const Duration(seconds: 5));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Кто-то открыл вашу ссылку'), findsOneWidget);
    expect(find.text('На вашем дереве\nпервая почка'), findsOneWidget);

    server.install('friend');
    await tester.pump(const Duration(seconds: 5));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Ваше дерево выросло: +1'), findsOneWidget);
    expect(find.text('На вашем дереве\nпервый лист'), findsOneWidget);

    server.isDown = true;
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    server.isDown = false;
    final retry = find.text('База не запущена. Повторить');
    await tester.ensureVisible(retry);
    await tester.pumpAndSettle();
    await tester.tap(retry);
    await tester.pumpAndSettle();
    expect(retry, findsNothing);

    // В макете база больше не нужна.
    await tester.ensureVisible(find.text('3').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('3').first);
    await _settle(tester);
    final requests = server.requests;
    await tester.pump(const Duration(seconds: 20));
    expect(server.requests, requests);
    expect(tester.takeException(), isNull);
    await unmountScreen(tester);
  });

  for (final textScale in [1.0, 2.0]) {
    testWidgets('друг отвечает, кто его пригласил, шрифт ×$textScale', (
      tester,
    ) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      String clipboard = 'что-то другое';
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async => switch (call.method) {
          'Clipboard.hasStrings' => {'value': clipboard.isNotEmpty},
          'Clipboard.setData' => () {
            clipboard = (call.arguments as Map)['text'] as String;
          }(),
          _ => null,
        },
      );
      int? pasteButton;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform_views,
        (call) async {
          if (call.method == 'create') {
            pasteButton = (call.arguments as Map)['id'] as int;
          }
          return null;
        },
      );
      // Системную кнопку рисует iOS; в тесте нажатие приходит от неё.
      Future<void> paste(String text) async {
        await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
          'umra/paste_button_$pasteButton',
          const StandardMethodCodec().encodeMethodCall(
            MethodCall('pasted', text),
          ),
          (_) {},
        );
        await tester.pumpAndSettle();
      }

      const question = 'Вас кто-то пригласил?';
      const guest = 'Guest1234567';
      final server = FakeInviteServer();
      await _open(tester, textScale: textScale, createService: server.service);
      Future<void> tap(String text) async {
        await tester.ensureVisible(find.text(text));
        await tester.pumpAndSettle();
        await tester.tap(find.text(text));
        await tester.pumpAndSettle();
      }

      await tap('Живое');
      await tap('Поделиться приложением');
      expect(find.text(question), findsOneWidget);
      expect(server.requests, 0);
      Future<void> copyAndClose() async {
        await tap('Скопировать');
        expect(find.text('Скопировано'), findsOneWidget);
        await tester.tapAt(const Offset(5, 5));
        await tester.pump(const Duration(seconds: 3));
        await tester.pumpAndSettle();
        expect(find.text('Отправьте вашу ссылку'), findsNothing);
      }

      await tap('Пропустить');
      expect(find.text(question), findsNothing);
      await copyAndClose();
      final me = clipboard.split('/').last;

      // Второй раз не спрашивает.
      await tap('Поделиться приложением');
      expect(find.text(question), findsNothing);
      await copyAndClose();

      server
        ..open(guest, parent: me)
        ..install(guest);
      await tap('Стать другом');
      clipboard = '';
      await tap('Поделиться приложением');
      expect(find.textContaining('Чтобы кнопка «Вставить»'), findsOneWidget);
      await paste('что-то другое');
      expect(find.textContaining('Приглашение не нашлось'), findsOneWidget);
      server.isDown = true;
      await paste('http://localhost:5002/i/$guest');
      expect(find.textContaining('Нет связи'), findsOneWidget);
      server.isDown = false;
      await paste('http://localhost:5002/i/$guest');
      expect(find.text(question), findsNothing);
      await copyAndClose();
      expect(clipboard, endsWith('/i/$guest'));
      expect(tester.takeException(), isNull);

      server
        ..open('next', parent: guest)
        ..install('next');
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      expect(find.text('На вашем дереве\nпервый лист'), findsOneWidget);

      // Пригласивший видит и друга, и того, кого привёл друг.
      await tap('Вернуться к себе');
      expect(
        find.text('По вашей ссылке пришли\nпримерно 2 человека'),
        findsOneWidget,
      );
      await tester.pump(const Duration(seconds: 6));
      await unmountScreen(tester);
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      );
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform_views,
        null,
      );
      debugDefaultTargetPlatformOverride = null;
    });
  }
}
