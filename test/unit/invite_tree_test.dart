import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:umra_flutter/models/invite_tree.dart';
import 'package:umra_flutter/widgets/invite_tree/tree_layout.dart';
import 'package:umra_flutter/widgets/invite_tree/tree_motion.dart';
import 'package:umra_flutter/widgets/invite_tree/tree_shapes.dart';

/// [direct] человек по ссылке пользователя, из них [sharers] привели ещё
/// [further].
InviteTree _group(int direct, {int sharers = 1, int further = 0}) {
  InviteTree tree = InviteTree.empty;
  for (int i = 0; i < direct; i++) {
    tree = tree.adding(parentId: null, installed: true);
  }
  for (int i = 0; i < further; i++) {
    tree = tree.adding(parentId: i % sharers, installed: true);
  }
  return tree;
}

final _demo300 = InviteTree.demo(
  direct: 18,
  further: 282,
  buds: 9,
  furtherBuds: 26,
);

void _expectSound(TreeLayout layout) {
  expect(layout.people, hasLength(layout.tree.nodes.length));
  for (final twig in layout.twigs.values) {
    final parent = twig.attach == null ? null : layout.twigs[twig.attach]!;
    final from = parent?.startWidth ?? layout.params.trunkWidth;
    final to = parent?.endWidth ?? layout.params.trunkWidth * 0.42;
    expect(
      twig.startWidth,
      lessThanOrEqualTo(from + (to - from) * twig.forkAt + 1e-6),
      reason: 'ветка ${twig.id} шире места, откуда растёт',
    );
    if (twig.isBough) continue;
    final end = twig.curve.d + twig.direction * layout.params.leaf * 1.08;
    expect(end.dx, inInclusiveRange(0, TreeLayout.size.width));
    expect(end.dy, inInclusiveRange(0, TreeLayout.size.height));
  }
}

void main() {
  group('модель', () {
    test('пустое дерево', () {
      expect(InviteTree.empty.waiting, 0);
      expect(InviteTree.empty.installed, 0);
      expect(InviteTree.empty.shared, 0);
    });

    test('почка, лист и плод', () {
      InviteTree tree = InviteTree.empty
          .adding(parentId: null, installed: false)
          .adding(parentId: null, installed: true)
          .adding(parentId: null, installed: true)
          .adding(parentId: null, installed: true)
          .adding(parentId: 2, installed: false)
          .adding(parentId: 3, installed: true);
      expect(tree.stages, {
        0: InviteStage.bud,
        1: InviteStage.leaf,
        // По ссылке открыли, но не установили — плода ещё нет.
        2: InviteStage.leaf,
        3: InviteStage.fruit,
        4: InviteStage.bud,
        5: InviteStage.leaf,
      });
      expect((tree.waiting, tree.installed, tree.shared), (2, 4, 1));

      tree = tree.installing(4);
      expect(tree.stages[4], InviteStage.leaf);
      expect(tree.stages[2], InviteStage.fruit);
      expect((tree.waiting, tree.installed, tree.shared), (1, 5, 2));
    });

    test('числа и ветви сходятся', () {
      expect(_demo300.waiting, 35);
      expect(_demo300.installed, 300);
      final byBranches = _demo300.nodes
          .where((n) => n.depth == 1)
          .fold(0, (sum, n) => sum + _demo300.furtherInBranch(n.id));
      expect(byBranches, 282);
    });

    test('ветви идут от самой большой, почки в конце', () {
      final branches = _demo300.branches;
      expect(
        branches,
        hasLength(_demo300.nodes.where((n) => n.depth == 1).length),
      );
      for (final branch in branches) {
        expect(branch.further, _demo300.furtherInBranch(branch.id));
      }
      final sizes = [for (final b in branches) b.installed ? b.further : -1];
      expect(sizes, [...sizes]..sort((a, b) => b.compareTo(a)));
      expect(InviteTree.empty.branches, isEmpty);
    });
  });

  group('раскладка', () {
    for (final (name, tree) in [
      ('пусто', InviteTree.empty),
      (
        'первая почка',
        InviteTree.empty.adding(parentId: null, installed: false),
      ),
      ('первый друг', _group(1)),
      ('друг и его друг', _group(1, further: 1)),
      ('трое', _group(3)),
      ('30 напрямую', _group(30)),
      ('40 через одного', _group(1, further: 40)),
      ('300 напрямую', _group(300)),
      ('300 человек', _demo300),
    ]) {
      test('листья на холсте, ветки без ступенек: $name', () {
        _expectSound(TreeLayout(tree));
      });
    }

    test('у маленького дерева листья не сидят на стволе', () {
      for (int count = 3; count <= 18; count++) {
        final layout = TreeLayout(_group(count));
        for (final twig in layout.people) {
          expect(
            layout.trunk.nearest(twig.tip).$2,
            greaterThan(layout.params.leaf * 0.5),
            reason: '$count человек, лист ${twig.id}',
          );
        }
      }
    });

    test('плод отходит от ствола и чужого листа', () {
      // Верхняя ветвь продолжает ствол: плод под её листом закрыл бы его.
      final layout = TreeLayout(
        InviteTree.demo(direct: 2, further: 1, buds: 2),
      );
      final sharer = layout.people.singleWhere(
        (t) => t.stage == InviteStage.fruit,
      );
      final r = layout.params.fruitRadius;
      final center = TreeShapes.fruitCenter(
        sharer.curve.at(TreeTwig.fruitAt),
        r,
        sharer.fruitShift,
      );
      expect(layout.trunk.nearest(center).$2, greaterThan(r));
      for (final twig in layout.people) {
        expect((twig.tip - center).distance, greaterThan(r * 1.5));
      }
    });

    test('приглашённые напрямую не торчат из ствола метлой', () {
      final layout = TreeLayout(_group(60, sharers: 10, further: 240));
      final fromTrunk = layout.attachments.where((a) => a.attach == null);
      // Десять густых ветвей и сучья, на которых собрались остальные.
      expect(fromTrunk.length, lessThanOrEqualTo(18));
      _expectSound(layout);
    });

    test('новые люди не сдвигают прежние листья', () {
      final before = TreeLayout(_demo300);
      InviteTree tree = _demo300;
      for (int i = 0; i < 5; i++) {
        tree = tree.adding(parentId: i, installed: true);
      }
      final after = TreeLayout.update(before, tree);
      expect(after.people, hasLength(340));
      final shift = _demo300.nodes
          .map((n) => (after.points[n.id]! - before.points[n.id]!).distance)
          .reduce(math.max);
      expect(shift, lessThan(12));
    });

    test('дерево растёт по одному от ростка', () {
      final random = math.Random(4);
      InviteTree tree = InviteTree.empty;
      TreeLayout layout = TreeLayout(tree);
      for (int i = 0; i < 60; i++) {
        tree = tree.adding(
          parentId: i == 0 || random.nextInt(4) == 0 ? null : random.nextInt(i),
          installed: true,
        );
        layout = TreeLayout.update(layout, tree);
        _expectSound(layout);
      }
    });

    test('новая ветка всё время держится за свою опору', () {
      InviteTree more(InviteTree tree, int count) {
        for (int i = 0; i < count; i++) {
          final id = tree.nodes.length;
          tree = tree.adding(
            parentId: i.isEven ? null : id ~/ 2,
            installed: true,
          );
        }
        return tree;
      }

      for (final (start, count) in [
        (0, 1),
        (1, 1),
        (2, 1),
        (0, 15),
        (30, 15),
      ]) {
        final tree = more(InviteTree.empty, start);
        final before = TreeLayout(tree);
        final after = TreeLayout.update(before, more(tree, count));
        for (double t = 0; t <= 1; t += 0.05) {
          final now = TreeLayout.lerp(before, after, t);
          Offset gap(TreeLayout layout, TreeTwig twig) {
            final support = twig.attach == null
                ? layout.trunk
                : layout.twigs[twig.attach]!.curve;
            return twig.curve.a - support.at(twig.forkAt);
          }

          for (final twig in after.twigs.values) {
            if (before.twigs.containsKey(twig.id)) continue;
            expect(
              (gap(now, now.twigs[twig.id]!) - gap(after, twig)).distance,
              lessThan(0.01),
              reason: '$start+$count, ветка ${twig.id}, t=$t',
            );
          }
        }
      }
    });

    test('места листьев переживают перезапуск', () {
      final grown = _demo300.adding(parentId: 3, installed: true);
      final layout = TreeLayout.update(TreeLayout(_demo300), grown);
      final json =
          jsonDecode(jsonEncode(layout.toJson())) as Map<String, Object?>;
      final restored = TreeLayout.fromJson(json, grown)!;
      for (final twig in layout.twigs.values) {
        final other = restored.twigs[twig.id]!;
        expect((other.tip - twig.tip).distance, lessThan(0.02));
        expect((other.curve.d - twig.curve.d).distance, lessThan(0.1));
      }
      // Кто пришёл и кто скачал уже после записи, на ней не отмечен.
      final bud = grown.nodes.firstWhere((n) => !n.installed).id;
      final later = grown
          .installing(bud)
          .adding(parentId: null, installed: true);
      final seen = TreeLayout.fromJson(json, later)!;
      expect(seen.tree.nodes, hasLength(grown.nodes.length));
      expect(seen.tree.installed, grown.installed);
      expect(seen.twigs[bud]!.stage, InviteStage.bud);
      // Запись от другого дерева не подходит.
      expect(TreeLayout.fromJson(json, _group(400)), isNull);
    });
  });

  group('почка исчезла', () {
    /// Дерево без [ids].
    InviteTree without(InviteTree tree, Set<int> ids) =>
        InviteTree([...tree.nodes.where((n) => !ids.contains(n.id))]);

    void expectNoBareBoughs(TreeLayout layout) {
      final hosts = {for (final a in layout.attachments) a.attach};
      for (final twig in layout.twigs.values.where((t) => t.isBough)) {
        expect(hosts, contains(twig.id), reason: 'голый сук ${twig.id}');
      }
    }

    for (final (name, tree) in [('300', _demo300), ('12', _group(9))]) {
      test('остальные листья на местах: $name', () {
        InviteTree full = tree;
        for (int i = 0; i < 3; i++) {
          full = full.adding(parentId: null, installed: false);
        }
        final before = TreeLayout(full);
        final buds = [
          for (final n in full.nodes)
            if (!n.installed) n.id,
        ];
        for (final gone in [
          {buds.first},
          {buds.last},
          buds.take(3).toSet(),
        ]) {
          final less = without(full, gone);
          final after = TreeLayout.update(before, less);
          expect(after.isStartOf(less), isTrue);
          expect(after.people, hasLength(less.nodes.length));
          expectNoBareBoughs(after);
          for (final n in less.nodes) {
            expect(after.points[n.id], before.points[n.id]);
          }

          // Из записи — так же, и новый человек добавляется как обычно.
          final json =
              jsonDecode(jsonEncode(before.toJson())) as Map<String, Object?>;
          final more = without(
            full.adding(parentId: null, installed: true),
            gone,
          );
          final seen = TreeLayout.fromJson(json, more)!;
          expect(seen.tree.nodes, hasLength(less.nodes.length));
          expect(
            TreeLayout.update(seen, more).people,
            hasLength(more.nodes.length),
          );
        }
      });
    }

    test('все почки: крона собирается заново, росток остаётся ростком', () {
      InviteTree tree = _group(4);
      for (int i = 0; i < 20; i++) {
        tree = tree.adding(parentId: null, installed: false);
      }
      final before = TreeLayout(tree);
      final less = without(tree, {
        for (final n in tree.nodes)
          if (!n.installed) n.id,
      });
      final after = TreeLayout.update(before, less);
      expect(after.settledCount, less.nodes.length);
      expectNoBareBoughs(after);

      final sprout = InviteTree.empty.adding(parentId: null, installed: false);
      final empty = TreeLayout.update(TreeLayout(sprout), InviteTree.empty);
      expect(empty.people, isEmpty);
    });

    test('исчез не только открывший ссылку — это другое дерево', () {
      final before = TreeLayout(_group(9));
      final json =
          jsonDecode(jsonEncode(before.toJson())) as Map<String, Object?>;
      expect(TreeLayout.fromJson(json, without(_group(9), {8})), isNull);
    });
  });

  group('анимация', () {
    test('к концу роста всё выросло', () {
      final motion = TreeGrowth(TreeLayout(_demo300));
      for (final id in motion.target.twigs.keys) {
        final start = motion.twigAt(id, 0);
        final end = motion.twigAt(id, motion.duration);
        expect((start.grow, start.bud), (0, 0));
        expect((end.grow, end.bud, end.open, end.fruit), (1, 1, 1, 1));
      }
    });

    test('событие показывает только новое', () {
      final tree = _demo300;
      final before = TreeLayout(tree);
      final bud = tree.nodes.last;
      expect(bud.installed, isFalse);
      final after = TreeLayout.update(before, tree.installing(bud.id));
      final motion = TreeChange(before: before, from: before, to: after);
      expect(motion.twigAt(bud.id, 0).open, 0);
      expect(motion.twigAt(bud.id, motion.duration).open, 1);
      expect(motion.twigAt(0, 0).open, 1);
      // Приближается к человеку и возвращается.
      expect(motion.cameraAt(1000).zoom, greaterThan(2));
      expect(motion.cameraAt(motion.duration).zoom, 1);
    });

    for (final (name, start) in [
      ('30', InviteTree.demo(direct: 8, further: 22, buds: 1, furtherBuds: 3)),
      ('300', _demo300),
    ]) {
      test('событие во время другого продолжает с того же кадра: $name', () {
        final opened = start.adding(parentId: 0, installed: false);
        final first = TreeLayout(start);
        final second = TreeLayout.update(first, opened);
        final growth = TreeGrowth(first);
        for (final (before, running, ms, next) in [
          // Во время первого роста.
          (first, growth as TreeMotion, 900.0, opened),
          // Во время приближения, на крупном плане и на обратном пути.
          for (final ms in [300.0, 1000.0, 2100.0, 2600.0])
            (
              second,
              TreeChange(before: first, from: first, to: second) as TreeMotion,
              ms,
              opened.installing(opened.nodes.last.id),
            ),
        ]) {
          final motion = TreeChange(
            before: before,
            from: running.layoutAt(ms),
            to: TreeLayout.update(before, next),
            running: running,
            runningMs: ms,
          );
          final was = running.cameraAt(ms);
          final now = motion.cameraAt(0);
          expect(now.zoom, closeTo(was.zoom, 1e-9));
          expect((now.center - was.center).distance, lessThan(1e-6));
          expect(motion.trunkAt(0), running.trunkAt(ms));
          for (final twig in before.people) {
            final a = running.twigAt(twig.id, ms);
            final b = motion.twigAt(twig.id, 0);
            expect((b.grow, b.bud), (a.grow, a.bud));
          }
          // И без скачков доходит до конца.
          double zoom = now.zoom;
          for (double t = 0; t <= motion.duration; t += 16) {
            final next = motion.cameraAt(t).zoom;
            expect((next - zoom).abs(), lessThan(0.1));
            zoom = next;
          }
          expect(motion.cameraAt(motion.duration).zoom, 1);
          for (final id in motion.target.twigs.keys) {
            final end = motion.twigAt(id, motion.duration);
            expect((end.grow, end.bud, end.open, end.fruit), (1, 1, 1, 1));
          }
        }
      });
    }

    test('листья, почки и плоды появляются по очереди', () {
      InviteTree many = _group(8);
      final before = TreeLayout(many);
      for (int i = 0; i < 12; i++) {
        many = many.adding(parentId: i % 8, installed: i.isEven);
      }
      for (final motion in <TreeMotion>[
        TreeGrowth(TreeLayout(_demo300)),
        TreeChange(
          before: before,
          from: before,
          to: TreeLayout.update(before, many),
        ),
      ]) {
        // Когда всё из шага `of` уже видно и когда появляется первое.
        (double, double) step(
          bool Function(TreeTwig) isIn,
          double Function(TwigState) of,
        ) {
          final people = motion.target.people.where(isIn).toList();
          expect(people, isNotEmpty);
          double first = double.infinity, last = 0;
          for (double ms = 0; ms <= motion.duration; ms += 10) {
            for (final twig in people) {
              final shown = of(motion.twigAt(twig.id, ms));
              if (shown > 0) first = math.min(first, ms);
              if (shown < 1) last = ms;
            }
          }
          return (first, last);
        }

        final (_, leavesDone) = step(
          (t) => t.stage != InviteStage.bud,
          (s) => s.open,
        );
        final (budsStart, budsDone) = step(
          (t) => t.stage == InviteStage.bud,
          (s) => s.bud,
        );
        final (fruitsStart, fruitsDone) = step(
          (t) => t.stage == InviteStage.fruit,
          (s) => s.fruit,
        );
        expect(budsStart, greaterThan(leavesDone));
        expect(fruitsStart, greaterThan(budsDone));
        expect(fruitsDone, lessThan(motion.duration));
      }
    });

    test('много людей сразу — одна короткая анимация без приближения', () {
      InviteTree tree = _demo300;
      for (int i = 0; i < 15; i++) {
        tree = tree.adding(parentId: i, installed: true);
      }
      final before = TreeLayout(_demo300);
      final motion = TreeChange(
        before: before,
        from: before,
        to: TreeLayout.update(before, tree),
      );
      expect(motion.duration, lessThan(6000));
      for (double ms = 0; ms < motion.duration; ms += 200) {
        expect(motion.cameraAt(ms).zoom, 1);
      }
    });
  });
}
