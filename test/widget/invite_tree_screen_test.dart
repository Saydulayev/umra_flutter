import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/cupertino.dart' show CupertinoSlidingSegmentedControl;
import 'package:flutter/foundation.dart'
    show debugDefaultTargetPlatformOverride;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:umra_flutter/l10n/app_localizations.dart';
import 'package:umra_flutter/models/app_theme.dart';
import 'package:umra_flutter/models/invite_tree.dart';
import 'package:umra_flutter/repositories/preferences_repository.dart';
import 'package:umra_flutter/widgets/invite_tree/tree_layout.dart';
import 'package:umra_flutter/widgets/invite_tree/tree_motion.dart';
import 'package:umra_flutter/widgets/invite_share_sheet.dart';
import 'package:umra_flutter/widgets/invite_tree_view.dart';

import '../helpers/fake_invite_server.dart';
import '../helpers/invite_tree_harness.dart';
import '../helpers/screen_harness.dart';

const _most = '100\u00A0тыс.';
const _hint = 'Нажмите на ветвь, чтобы узнать о ней';

/// Где на экране сейчас видна точка дерева [point].
Offset _onScreen(WidgetTester tester, Offset point) {
  final painter = treePainter(tester);
  final camera = painter.motion?.cameraAt(painter.ms) ?? TreeCamera.home;
  final box = tester.getRect(find.byType(InviteTreeView));
  final middle = TreeLayout.size.center(Offset.zero);
  final onCanvas = (point - camera.center) * camera.zoom + middle;
  return box.topLeft + onCanvas * (box.width / TreeLayout.size.width);
}

/// Google Play, который передаёт приложению [referrer].
void _playAnswers(WidgetTester tester, String? referrer) {
  const channel = MethodChannel('umra/install_referrer');
  final messenger = tester.binding.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(channel, (_) async => referrer);
  addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
}

const _agree = 'Согласиться и создать';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    PreferencesRepository().resetCacheForTesting();
  });

  for (final textScale in [1.0, 1.3, 2.0]) {
    testWidgets('все состояния макета, шрифт ×$textScale', (tester) async {
      await openInviteTree(tester, textScale: textScale);
      for (final (size, title) in [
        ('0', 'Ваше дерево\nждёт первой ветви'),
        ('300', 'По вашей ссылке пришли\nпримерно 300 человек'),
        (_most, 'По вашей ссылке пришли\nпримерно 100\u00A0тыс. человек'),
        ('3', 'По вашей ссылке пришли\nпримерно 3 человека'),
        ('30', 'По вашей ссылке пришли\nпримерно 30 человек'),
      ]) {
        // Переключатель стоит выше чисел под деревом.
        await tester.tap(find.text(size).first);
        await settleTree(tester);
        expect(find.text(title), findsOneWidget);
        expect(treePainter(tester).motion, isNull);
        expect(tester.takeException(), isNull);
      }
      await unmountScreen(tester);
    });
  }

  for (final (width, textScale) in [(402.0, 1.0), (320.0, 1.0), (402.0, 1.3)]) {
    testWidgets('тексты не двигают дерево: $width, шрифт ×$textScale', (
      tester,
    ) async {
      await openInviteTree(tester, textScale: textScale);
      tester.view.physicalSize =
          Size(width, 874) * tester.view.devicePixelRatio;
      await tester.pumpAndSettle();
      double top() =>
          tester.getTopLeft(find.byType(InviteTreeView)).dy -
          tester
              .getTopLeft(find.byType(CupertinoSlidingSegmentedControl<int>))
              .dy;

      await tester.tap(find.text('0').first);
      await settleTree(tester);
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
        await settleTree(tester);
        expect(top(), before, reason: event);
      }
      await tester.pump(const Duration(seconds: 6));
      await tester.pumpAndSettle();
      expect(top(), before);

      // Самые длинные тексты — у самого большого дерева.
      await tester.ensureVisible(find.text(_most).first);
      await tester.tap(find.text(_most).first);
      await settleTree(tester);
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
    await openInviteTree(tester);
    await tester.tap(find.text('300'));
    await settleTree(tester);
    expect(treePainter(tester).dimAlong(null, 1), 0);

    // Ветвь, которая отходит от ствола ниже верхушки.
    final layout = treePainter(tester).layout;
    final branch = layout.twigs.values.firstWhere(
      (t) => t.attach == null && !t.isBough && t.forkAt < 0.7,
    );
    await tester.tapAt(_onScreen(tester, branch.tip));
    await tester.pumpAndSettle();
    final painter = treePainter(tester);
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
    await openInviteTree(tester);
    final painter = treePainter(tester);
    final leaf = painter.layout.people.firstWhere((t) => t.depth == 2);
    final position = _onScreen(tester, leaf.tip);

    await tester.tapAt(position);
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Эта ветвь дошла ещё примерно до').hitTestable(),
      findsOneWidget,
    );
    expect(treePainter(tester).highlightOf(leaf.branch!), 1);

    await tester.tapAt(position);
    await tester.pumpAndSettle();
    expect(find.text(_hint).hitTestable(), findsOneWidget);
    await unmountScreen(tester);
  });

  testWidgets('события: почка, лист и сразу 15 человек', (tester) async {
    await openInviteTree(tester);
    await tester.tap(find.text('Открыли ссылку'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.textContaining('Кто-то открыл').hitTestable(), findsOneWidget);
    await settleTree(tester);

    await tester.tap(find.text('Скачали').first);
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Ваше дерево выросло: +1'), findsOneWidget);
    await settleTree(tester);

    await tester.tap(find.text('Сразу 15'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Ваше дерево выросло: +15'), findsOneWidget);
    await settleTree(tester);
    expect(
      find.text('По вашей ссылке пришли\nпримерно 46 человек'),
      findsOneWidget,
    );

    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
    expect(find.text(_hint).hitTestable(), findsOneWidget);
    await unmountScreen(tester);
  });

  testWidgets('под кнопкой сказано, ради чего делиться', (tester) async {
    await openInviteTree(tester, textScale: 2);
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
    await openInviteTree(tester);
    await tester.tap(find.text('0').first);
    await settleTree(tester);
    for (final (event, title) in [
      ('Открыли ссылку', 'На вашем дереве\nпервая почка'),
      ('Открыли ссылку', 'На вашем дереве\nпервые почки'),
      ('Скачали', 'На вашем дереве\nпервый лист'),
      ('Скачали', 'По вашей ссылке пришли\nпримерно 2 человека'),
    ]) {
      await tester.tap(find.text(event).first);
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text(title), findsOneWidget);
      await settleTree(tester);
    }
    // Слова согласуются с числом.
    for (int count = 3; count <= 22; count++) {
      await tester.tap(find.text('Скачали').first);
      await settleTree(tester);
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
    await openInviteTree(tester);
    for (final (label, spoken) in [
      ('посмотрели', '4\nоткрыли ссылку, но ещё не скачали'),
      ('скачали', '30\nскачали приложение'),
      ('поделились', '10\nподелились дальше'),
    ]) {
      expect(tester.getSemantics(find.text(label)).label, spoken);
    }
    handle.dispose();
    await unmountScreen(tester);
  });

  testWidgets('незрячий переходит по ветвям и слышит о каждой', (tester) async {
    final handle = tester.ensureSemantics();
    await openInviteTree(tester);
    final tree = find.semantics.byLabel(RegExp('^Дерево приглашений'));
    SemanticsData data() => tree.evaluate().single.getSemanticsData();
    bool can(SemanticsAction action) => data().hasAction(action);

    final branches = treePainter(
      tester,
    ).layout.people.map((twig) => twig.branch!).toSet();
    expect(data().value, 'Ветвь не выбрана');
    expect(can(SemanticsAction.decrease), isFalse);

    final heard = <int>{};
    for (int i = 1; i <= branches.length; i++) {
      final promised = data().increasedValue;
      tester.semantics.increase(tree);
      await tester.pumpAndSettle();
      expect(data().value, promised);
      expect(data().value, startsWith('Ветвь $i из ${branches.length}. '));
      // На экране подсвечена та же ветвь и написано то же самое.
      final about = data().value.split('. ').last;
      expect(find.text(about).hitTestable(), findsOneWidget);
      final painter = treePainter(tester);
      heard.add(branches.singleWhere((b) => painter.highlightOf(b) == 1));
      if (i == 1) expect(about, startsWith('Эта ветвь дошла'));
      if (i == branches.length) expect(about, startsWith('Здесь открыли'));
    }
    expect(heard, branches);
    expect(can(SemanticsAction.increase), isFalse);

    for (int i = 0; i < branches.length; i++) {
      tester.semantics.decrease(tree);
      await tester.pumpAndSettle();
    }
    expect(data().value, 'Ветвь не выбрана');

    // На пустом дереве переключать нечего.
    await tester.tap(find.text('0').first);
    await settleTree(tester);
    expect(data().value, isEmpty);
    expect(can(SemanticsAction.increase), isFalse);
    expect(tester.takeException(), isNull);
    handle.dispose();
    await unmountScreen(tester);
  });

  testWidgets('когда на рисунке видны не все, об этом сказано', (tester) async {
    await openInviteTree(tester);
    await tester.tap(find.text('300'));
    await settleTree(tester);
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
    expect(find.text('Приложение скачали ещё: +15'), findsOneWidget);
    expect(
      find.text('По вашей ссылке пришли\nпримерно 330 человек'),
      findsOneWidget,
    );
    await tester.pump(const Duration(seconds: 6));
    await unmountScreen(tester);
  });

  testWidgets('два события подряд не дёргают камеру', (tester) async {
    await openInviteTree(tester);
    double zoom() {
      final painter = treePainter(tester);
      return painter.motion?.cameraAt(painter.ms).zoom ?? 1;
    }

    await tester.tap(find.text('Открыли ссылку'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1000));
    double last = zoom();
    expect(last, greaterThan(1.4));
    await tester.tap(find.text('Скачали').first);
    while (treePainter(tester).motion != null) {
      await tester.pump(const Duration(milliseconds: 16));
      expect((zoom() - last).abs(), lessThan(0.06));
      last = zoom();
    }
    expect(last, 1);
    await tester.pump(const Duration(seconds: 6));
    await unmountScreen(tester);
  });

  testWidgets('во время события выбирается ветвь под пальцем', (tester) async {
    await openInviteTree(tester);
    await tester.tap(find.text('300'));
    await settleTree(tester);
    await tester.tap(find.text('Открыли ссылку'));
    await tester.pump();
    for (int i = 0; i < 100 && treePainter(tester).motion == null; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump();
    }
    await tester.pump(const Duration(milliseconds: 1000));

    final painter = treePainter(tester);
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
    expect(treePainter(tester).highlightOf(nearest.branch!), 1);
    await unmountScreen(tester);
  });

  for (final (size, event) in [
    ('0', 'Скачали'),
    ('30', 'Открыли ссылку'),
    // Крона раскладывается заново, части кроны меняются.
    ('30', 'Сразу 15'),
  ]) {
    testWidgets('событие не обрывает ветер: $size, $event', (tester) async {
      await openInviteTree(tester);
      await tester.tap(find.text('3').first);
      await settleTree(tester);
      await tester.tap(find.text(size).first);
      for (int i = 0; i < 5; i++) {
        await tester.pump();
      }
      // Ждём, пока дерево вырастет и заметно качнётся.
      for (int i = 0; i < 100; i++) {
        await tester.pump(const Duration(milliseconds: 100));
        final sway = treePainter(tester).sway;
        if (sway != null && sway(0).abs() > 0.01) break;
      }

      // Где листья и верхушка ствола видны на самом деле, вместе с наклоном.
      Map<int, Offset> visible() {
        final painter = treePainter(tester);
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
      expect(treePainter(tester).sway!(0).abs(), greaterThan(0.01));
      await tester.tap(find.text(event).first);
      await tester.pump();
      expect(treePainter(tester).motion, isNotNull);
      final after = visible();
      for (final MapEntry(:key, :value) in before.entries) {
        expect((after[key]! - value).distance, lessThan(0.2), reason: '$key');
      }
      await settleTree(tester);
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
        locale: const Locale('ru'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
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
                  describeBranch: (_) => '',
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
        treePainter(tester).paint(Canvas(recorder), TreeLayout.size);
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
    await openInviteTree(tester);
    await tester.tap(find.text('3').first);
    for (int i = 0; i < 10; i++) {
      await tester.pump();
    }
    final growth = treePainter(tester).motion! as TreeGrowth;
    await tester.pump(Duration(milliseconds: growth.duration.ceil()));
    await tester.pump(const Duration(seconds: 3));
    expect(treePainter(tester).sway, isNotNull);
    await tester.pump(const Duration(seconds: 8));
    await tester.pump(const Duration(seconds: 3));
    expect(treePainter(tester).sway, isNull);
    expect(tester.binding.hasScheduledFrame, isFalse);
    await unmountScreen(tester);
  });

  testWidgets('друг из Google Play продолжает ветвь пригласившего', (
    tester,
  ) async {
    const guest = 'Guest1234567';
    final server = FakeInviteServer();
    final inviter = server.service('inviter');
    await inviter.start();
    server.open(guest, parent: inviteCode(inviter));
    _playAnswers(tester, 'invite-$guest');

    await openInviteTree(tester, createService: server.service);
    await tester.tap(find.text('Живое'));
    await settleTree(tester);
    final requests = server.requests;
    final share = find.text('Поделиться приложением');
    await tester.ensureVisible(share);
    expect(server.requests, requests);
    await tester.tap(share);
    await tester.pumpAndSettle();
    // До согласия ничего не отправляем.
    expect(server.requests, requests);
    await tester.ensureVisible(find.text(_agree));
    await tester.pumpAndSettle();
    await tester.tap(find.text(_agree));
    await tester.pumpAndSettle();
    expect(find.text('Вас кто-то пригласил?'), findsNothing);
    expect(find.text('Отправьте вашу ссылку'), findsOneWidget);

    final friend = server.service();
    await friend.saved();
    expect(inviteCode(friend), guest);
    expect(server.isInstalled(guest), isTrue);
    server.open('next', parent: guest);
    expect((await inviter.refresh()).nodes, hasLength(2));
    await unmountScreen(tester);
  });

  testWidgets('целиком дерево вырастает один раз', (tester) async {
    final screen = InviteTreeVisits(tester);
    await screen.start();

    await screen.open();
    expect(treePainter(tester).motion, isA<TreeGrowth>());
    await tester.pump(const Duration(seconds: 1));
    await screen.close();

    // Закрыли раньше, чем оно выросло: покажем ещё раз.
    await screen.open();
    expect(treePainter(tester).motion, isA<TreeGrowth>());
    await settleTree(tester);
    final tips = [
      for (final twig in treePainter(tester).layout.people) twig.tip,
    ];
    await screen.close();

    await screen.open();
    expect(treePainter(tester).motion, isNull);
    for (final (i, twig) in treePainter(tester).layout.people.indexed) {
      expect((twig.tip - tips[i]).distance, lessThan(0.02));
    }
    expect(find.textContaining('выросло'), findsNothing);
    await settleTree(tester);

    // Переключатель макета показывает рост заново.
    await tester.tap(find.text('3').first);
    await settleTree(tester);
    await tester.tap(find.text('30').first);
    for (int i = 0; i < 5; i++) {
      await tester.pump();
    }
    expect(treePainter(tester).motion, isA<TreeGrowth>());
    await unmountScreen(tester);
  });

  testWidgets('почка, которой вышел срок, исчезает без повторного роста', (
    tester,
  ) async {
    final server = FakeInviteServer();
    final screen = InviteTreeVisits(tester);
    await screen.start(createService: server.service);
    final service = server.service();
    await service.start();
    final me = inviteCode(service);
    server.open('old', parent: me);
    for (final code in ['a', 'b', 'c', 'd', 'e', 'f']) {
      server
        ..open(code, parent: me)
        ..install(code);
    }
    await screen.open(live: true);
    await settleTree(tester);
    expect(treePainter(tester).layout.people, hasLength(7));
    final tips = {
      for (final twig in treePainter(tester).layout.people) twig.id: twig.tip,
    };

    // Срок вышел, пока ветвь выбрана на открытом экране.
    tester
        .widget<InviteTreeView>(find.byType(InviteTreeView))
        .onBranchSelected(0);
    await settleTree(tester);
    server.wait(const Duration(days: 31));
    await tester.pump(const Duration(seconds: 5));
    await settleTree(tester);
    expect(tester.takeException(), isNull);
    expect(treePainter(tester).layout.people, hasLength(6));
    expect(
      tester.widget<InviteTreeView>(find.byType(InviteTreeView)).selectedBranch,
      isNull,
    );
    await screen.close();

    // Ещё одна исчезла без нас, и один человек пришёл: растёт только он.
    server.open('late', parent: me);
    await screen.open(live: true);
    await settleTree(tester);
    await screen.close();
    server.wait(const Duration(days: 31));
    await screen.open(live: true);
    expect(treePainter(tester).motion, isNull);
    expect(find.textContaining('выросло'), findsNothing);
    await settleTree(tester);
    for (final twig in treePainter(tester).layout.people) {
      expect((twig.tip - tips[twig.id]!).distance, lessThan(12));
    }
    await screen.close();
    server
      ..open('new', parent: me)
      ..install('new');
    await screen.open(live: true);
    expect(treePainter(tester).motion, isA<TreeChange>());
    expect(find.textContaining('+1'), findsOneWidget);
    await settleTree(tester);
    expect(treePainter(tester).layout.people, hasLength(7));
    await unmountScreen(tester);
  });

  for (final isLoaded in [false, true]) {
    testWidgets('растут только те, кто пришёл без нас, '
        '${isLoaded ? 'уже загружены' : 'ещё на сервере'}', (tester) async {
      final server = FakeInviteServer();
      final screen = InviteTreeVisits(tester);
      await screen.start(createService: server.service);
      final service = server.service();
      await service.start();
      final me = inviteCode(service);
      for (final code in ['a', 'b', 'c', 'd']) {
        server.open(code, parent: me);
        if (code != 'd') server.install(code);
      }
      await service.refresh();

      await screen.open(live: true);
      expect(treePainter(tester).motion, isA<TreeGrowth>());
      await settleTree(tester);
      await screen.close();

      // Один скачал, второй пришёл через друга, третий только посмотрел.
      server.install('d');
      server.open('e', parent: 'a');
      server.install('e');
      server.open('f', parent: me);
      if (isLoaded) {
        await server.service().refresh();
        // Этого приложение узнает уже на экране: число должно быть общим.
        server.install('f');
      }

      await screen.open(live: true);
      final motion = treePainter(tester).motion! as TreeChange;
      for (final id in [0, 1, 2]) {
        expect(motion.twigAt(id, 0).grow, 1);
        expect(motion.twigAt(id, 0).open, 1);
      }
      expect(motion.twigAt(3, 0).open, 0);
      expect(motion.twigAt(4, 0).grow, 0);
      expect(motion.twigAt(5, 0).grow, 0);
      final grown = isLoaded ? 3 : 2;
      expect(find.text('Ваше дерево выросло: +$grown'), findsOneWidget);
      await tester.pump(const Duration(seconds: 6));
      await settleTree(tester);
      expect(find.textContaining('выросло'), findsNothing);
      await screen.close();

      // Всех уже видели.
      await screen.open(live: true);
      expect(treePainter(tester).motion, isNull);
      expect(find.textContaining('выросло'), findsNothing);
      await screen.close();

      server.open('g', parent: me);
      server.open('h', parent: me);
      await screen.open(live: true);
      expect(find.text('Ссылку открыли: +2'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await unmountScreen(tester);
    });
  }

  testWidgets('без согласия ссылка обычная, и о человеке ничего не хранится', (
    tester,
  ) async {
    _playAnswers(tester, null);
    final server = FakeInviteServer();
    await openInviteTree(tester, createService: server.service);
    await tester.tap(find.text('Живое'));
    await settleTree(tester);
    expect(find.text('Удалить моё дерево'), findsNothing);
    final share = find.text('Поделиться приложением');
    await tester.ensureVisible(share);

    // Окно закрыли: ничего не происходит.
    await tester.tap(share);
    await tester.pumpAndSettle();
    expect(find.text('Создать вашу личную ссылку?'), findsOneWidget);
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(find.text('Отправьте вашу ссылку'), findsNothing);

    await tester.tap(share);
    await tester.pumpAndSettle();
    final plain = find.text('Поделиться без дерева');
    await tester.ensureVisible(plain);
    await tester.pumpAndSettle();
    await tester.tap(plain);
    await tester.pumpAndSettle();
    final sheet = tester.widget<InviteShareSheet>(
      find.byType(InviteShareSheet),
    );
    expect('${sheet.link}', endsWith('/i/'));
    expect(server.requests, 0);
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(find.text('Удалить моё дерево'), findsNothing);
    await unmountScreen(tester);
  });

  testWidgets('своё дерево можно удалить', (tester) async {
    final server = FakeInviteServer();
    final screen = InviteTreeVisits(tester);
    await screen.start(createService: server.service);
    final service = server.service();
    await service.start();
    final me = inviteCode(service);
    server.open('a', parent: me);
    server.install('a');
    await screen.open(live: true);
    await settleTree(tester);
    expect(find.text('На вашем дереве\nпервый лист'), findsOneWidget);

    final erase = find.text('Удалить моё дерево');
    Future<void> press(String answer) async {
      await tester.ensureVisible(erase);
      await tester.pumpAndSettle();
      await tester.tap(erase);
      await tester.pumpAndSettle();
      expect(find.text('Удалить ваше дерево?'), findsOneWidget);
      await tester.tap(find.text(answer));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
    }

    await press('Отмена');
    expect(server.has(me), isTrue);

    server.isDown = true;
    await press('Удалить');
    expect(find.textContaining('удалено не полностью'), findsOneWidget);
    expect(erase, findsOneWidget);
    server.isDown = false;
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();

    await press('Удалить');
    expect(find.text('Ваше дерево удалено'), findsOneWidget);
    expect(find.text('Ваше дерево\nждёт первой ветви'), findsOneWidget);
    expect(erase, findsNothing);
    expect(server.has(me), isFalse);
    expect(server.remembers('user1'), isFalse);
    final requests = server.requests;
    await tester.pump(const Duration(seconds: 12));
    expect(server.requests, requests);
    expect(tester.takeException(), isNull);
    await unmountScreen(tester);
  });

  testWidgets('живое дерево растёт, когда приходят люди', (tester) async {
    _playAnswers(tester, null);
    final server = FakeInviteServer();
    await openInviteTree(tester, createService: server.service);
    await tester.tap(find.text('Живое'));
    await settleTree(tester);
    expect(find.text('Ваше дерево\nждёт первой ветви'), findsOneWidget);
    expect(server.requests, 0);

    // На Android вопроса нет: магазин сам передаёт приглашение.
    final before = server.requests;
    final share = find.text('Поделиться приложением');
    await tester.ensureVisible(share);
    await tester.tap(share);
    await tester.pumpAndSettle();
    // До согласия ничего не отправляем.
    expect(server.requests, before);
    await tester.ensureVisible(find.text(_agree));
    await tester.pumpAndSettle();
    await tester.tap(find.text(_agree));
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
    await settleTree(tester);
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
      await openInviteTree(
        tester,
        textScale: textScale,
        createService: server.service,
      );
      Future<void> tap(String text) async {
        await tester.ensureVisible(find.text(text));
        await tester.pumpAndSettle();
        await tester.tap(find.text(text));
        await tester.pumpAndSettle();
      }

      await tap('Живое');
      await tap('Поделиться приложением');
      expect(find.text(question), findsNothing);
      await tap(_agree);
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
      await tap(_agree);
      expect(find.textContaining('Чтобы кнопка заработала'), findsOneWidget);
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
