import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import '../../models/invite_tree.dart';
import 'tree_geometry.dart';
import 'tree_shapes.dart';

/// Размеры кроны, листьев и ствола. Зависят только от числа людей.
class TreeParams {
  /// 0 — людей почти нет, 1 — триста и больше.
  final double fullness;
  final double crownWidth;
  final double crownTop;
  final double crownBottom;
  final Offset crownCenter;

  /// Среднее расстояние между соседними листьями.
  final double spacing;
  final double leaf;
  final double bud;
  final double fruitRadius;
  final double trunkWidth;
  final double minWidth;

  /// 0 — зелёный росток, 1 — дерево с корой и кроной.
  final double wood;

  /// Где на стебле ростка сидят семядоли.
  final double seedLeavesAt;

  const TreeParams._({
    required this.fullness,
    required this.crownWidth,
    required this.crownTop,
    required this.crownBottom,
    required this.crownCenter,
    required this.spacing,
    required this.leaf,
    required this.bud,
    required this.fruitRadius,
    required this.trunkWidth,
    required this.minWidth,
    required this.wood,
    required this.seedLeavesAt,
  });

  factory TreeParams.tree(int count) {
    final f = (math.log(math.max(count, 2)) / math.log(335)).clamp(0.0, 1.0);
    final width = 70 + 110 * f;
    final top = 122 + 96 * f;
    final bottom = 12 + 60 * f;
    final area = math.pi / 2 * width * (top + bottom);
    final spacing = math.min(76.0, math.sqrt(area / math.max(count, 1)));
    final leaf = math.max(12.0, 1.9 * math.pow(spacing, 0.77));
    return TreeParams._(
      fullness: f,
      crownWidth: width,
      crownTop: top,
      crownBottom: bottom,
      crownCenter: Offset(
        TreeLayout.root.dx,
        TreeLayout.root.dy - 108 - 42 * f,
      ),
      spacing: spacing,
      leaf: leaf,
      bud: math.max(8, 0.6 * leaf),
      fruitRadius: math.max(3.5, 0.195 * leaf),
      trunkWidth: 9 + 13 * f,
      minWidth: math.max(1.1, 0.07 * leaf),
      wood: 1,
      seedLeavesAt: 0.6,
    );
  }

  factory TreeParams.sprout(int count, {required double seedLeavesAt}) {
    final p = TreeParams.tree(math.max(count, 1));
    return TreeParams._(
      fullness: p.fullness,
      crownWidth: p.crownWidth,
      crownTop: p.crownTop,
      crownBottom: p.crownBottom,
      crownCenter: p.crownCenter,
      spacing: p.spacing,
      leaf: 50 * TreeLayout.sproutScale,
      bud: 30 * TreeLayout.sproutScale,
      fruitRadius: 9.5 * TreeLayout.sproutScale,
      trunkWidth: 8 * TreeLayout.sproutScale,
      minWidth: 3 * TreeLayout.sproutScale,
      wood: 0,
      seedLeavesAt: seedLeavesAt,
    );
  }

  /// 1 — листьев мало и они крупные: ствол под ними не прячется, поэтому
  /// место вокруг него оставляем свободным. 0 — крона уже густая.
  double get openness => 1 - ((fullness - 0.5) / 0.1).clamp(0.0, 1.0);

  static TreeParams lerp(TreeParams a, TreeParams b, double t) => TreeParams._(
    fullness: mix(a.fullness, b.fullness, t),
    crownWidth: mix(a.crownWidth, b.crownWidth, t),
    crownTop: mix(a.crownTop, b.crownTop, t),
    crownBottom: mix(a.crownBottom, b.crownBottom, t),
    crownCenter: mixOffset(a.crownCenter, b.crownCenter, t),
    spacing: mix(a.spacing, b.spacing, t),
    leaf: mix(a.leaf, b.leaf, t),
    bud: mix(a.bud, b.bud, t),
    fruitRadius: mix(a.fruitRadius, b.fruitRadius, t),
    trunkWidth: mix(a.trunkWidth, b.trunkWidth, t),
    minWidth: mix(a.minWidth, b.minWidth, t),
    wood: mix(a.wood, b.wood, t),
    seedLeavesAt: mix(a.seedLeavesAt, b.seedLeavesAt, t),
  );
}

/// Ветка на рисунке: человек или общий сук.
///
/// Сук ([isBough]) — развилка ствола или ветви. На него собираются те, кто
/// никого не привёл, чтобы от одного места не отходили десятки прутиков.
class TreeTwig {
  /// Для человека — его id, для сука — отрицательное число.
  final int id;

  /// На какой ветке растёт; `null` — на стволе.
  final int? attach;

  /// `null` у сука.
  final InviteStage? stage;

  /// Уровень на рисунке, вместе с сучьями. По нему идёт анимация роста.
  final int level;

  /// Уровень приглашения человека; у сука — того, чья это развилка.
  final int depth;

  /// Ветвь первого уровня; `null` у сука, растущего из ствола.
  final int? branch;

  /// Часть кроны: ветка от ствола, на которой всё это растёт.
  final int group;

  final Curve4 curve;

  /// Куда смотрит лист.
  final Offset direction;

  /// Середина листа.
  final Offset tip;

  final double startWidth;
  final double endWidth;

  /// Место на ветке-родителе, от 0 до 1.
  final double forkAt;

  /// Насколько плод отведён в сторону, чтобы не закрывать листья и ствол.
  final double fruitShift;

  /// Место плода на ветке, от 0 до 1.
  static const double fruitAt = 0.97;

  const TreeTwig({
    required this.id,
    required this.attach,
    required this.stage,
    required this.level,
    required this.depth,
    required this.branch,
    required this.group,
    required this.curve,
    required this.direction,
    required this.tip,
    required this.startWidth,
    required this.endWidth,
    required this.forkAt,
    this.fruitShift = 0,
  });

  bool get isBough => id < 0;

  TreeTwig _with({
    Curve4? curve,
    Offset? direction,
    Offset? tip,
    double? startWidth,
    double? endWidth,
    double? fruitShift,
  }) => TreeTwig(
    id: id,
    attach: attach,
    stage: stage,
    level: level,
    depth: depth,
    branch: branch,
    group: group,
    curve: curve ?? this.curve,
    direction: direction ?? this.direction,
    tip: tip ?? this.tip,
    startWidth: startWidth ?? this.startWidth,
    endWidth: endWidth ?? this.endWidth,
    forkAt: forkAt,
    fruitShift: fruitShift ?? this.fruitShift,
  );
}

/// Кто на чём растёт. Порядок списка: родитель раньше детей.
typedef TreeAttachment = ({int id, int? attach});

/// Участок кроны, который делят между собой ветки одного родителя.
class _Share {
  final int id;
  final int weight;
  Offset center = Offset.zero;

  _Share(this.id, this.weight);
}

class _Fork {
  final int id;
  final List<Offset> set;
  double t;

  _Fork(this.id, this.set, this.t);
}

/// Раскладка дерева на холсте [size]: ось Y направлена вниз, ствол растёт из
/// [root]. От размера экрана не зависит — рисунок потом масштабируется.
///
/// Расчёт для трёхсот человек тяжёлый: вызывайте его в отдельном изоляте.
class TreeLayout {
  static const Size size = Size(390, 404);
  static const Offset root = Offset(195, 380);

  /// Росток рисуем крупнее, чем он был бы рядом с деревом: на пустом холсте
  /// маленький теряется.
  static const double sproutScale = 1.4;

  final InviteTree tree;
  final TreeParams params;
  final Curve4 trunk;

  /// Ветки в порядке [attachments].
  final Map<int, TreeTwig> twigs;
  final List<TreeAttachment> attachments;
  final Map<int, Offset> points;
  final Map<int, double> forks;
  final int maxLevel;

  /// Сколько людей было, когда крону раскладывали целиком. Пока их не стало
  /// заметно больше, новые люди добавляются без перестройки.
  final int settledCount;

  /// Насколько росток наклонён ветром, в радианах: см. [swayed].
  final double tilt;

  const TreeLayout._({
    required this.tree,
    required this.params,
    required this.trunk,
    required this.twigs,
    required this.attachments,
    required this.points,
    required this.forks,
    required this.maxLevel,
    required this.settledCount,
    this.tilt = 0,
  });

  Iterable<TreeTwig> get people => twigs.values.where((t) => !t.isBough);

  // ─── Новая раскладка ──────────────────────────────────────────────────────

  factory TreeLayout(InviteTree tree) {
    final count = tree.nodes.length;
    if (count <= 2) return TreeLayout._sprout(tree);

    final p = TreeParams.tree(count);
    final trunk = _trunkCurve(p);
    final planner = _Planner(tree, p, trunk)..plan();
    return TreeLayout._build(
      tree: tree,
      params: p,
      trunk: trunk,
      attachments: planner.attachments,
      points: planner.points,
      forks: planner.forks,
      settledCount: count,
    );
  }

  /// Росток: 0, 1 и 2 человека. Семядоли круглые и светлые — это не люди.
  factory TreeLayout._sprout(InviteTree tree) {
    final nodes = tree.nodes;
    final trunk = _sproutStem(nodes.length);
    final points = <int, Offset>{};
    final forks = <int, double>{};
    if (nodes.length == 1) {
      points[nodes[0].id] = _sproutPoint(5, 204);
      forks[nodes[0].id] = 1;
    } else if (nodes.length == 2) {
      points[nodes[0].id] = _sproutPoint(-29, 212);
      points[nodes[1].id] = _sproutPoint(51, 194);
      forks[nodes[0].id] = 1;
      forks[nodes[1].id] = nodes[1].parentId == null ? 0.86 : 0.34;
    }
    return TreeLayout._build(
      tree: tree,
      params: _paramsFor(nodes.length),
      trunk: trunk,
      attachments: [for (final n in nodes) (id: n.id, attach: n.parentId)],
      points: points,
      forks: forks,
      settledCount: nodes.length,
    );
  }

  /// Точка ростка: [right] — вправо от корня, [up] — вверх.
  static Offset _sproutPoint(double right, double up) =>
      root + Offset(right, -up) * sproutScale;

  static Curve4 _sproutStem(int count) {
    final height = count > 0 ? 152.0 : 104.0;
    return Curve4(
      root,
      _sproutPoint(-7, height * 0.35),
      _sproutPoint(6, height * 0.7),
      _sproutPoint(3, height),
    );
  }

  static TreeParams _paramsFor(int settledCount) {
    if (settledCount > 2) return TreeParams.tree(settledCount);
    return TreeParams.sprout(
      settledCount,
      seedLeavesAt: settledCount == 0
          ? 1
          : _sproutStem(settledCount).nearest(_sproutPoint(0, 104)).$1,
    );
  }

  static Curve4 _trunkCurve(TreeParams p) {
    final top = Offset(
      root.dx,
      p.crownCenter.dy - p.crownTop * (0.10 + 0.22 * p.fullness),
    );
    final height = root.dy - top.dy;
    return Curve4(
      root,
      root - Offset(0, height * 0.35),
      root + Offset(4 + 3 * p.fullness, -height * 0.7),
      top,
    );
  }

  /// Ветка от [start] до листа в точке [tip]: кривая и направление листа.
  static (Curve4, Offset) _limb(
    Offset start,
    Offset leaving,
    Offset tip,
    TreeParams p,
  ) {
    final direction = unit(
      unit(tip - start) +
          const Offset(0, -0.28) +
          unit(tip - p.crownCenter) * 0.30,
    );
    final end = tip - direction * (p.leaf * 0.46);
    final length = (end - start).distance;
    return (
      Curve4(
        start,
        start + leaving * (length * 0.36),
        end - direction * (length * 0.32),
        end,
      ),
      direction,
    );
  }

  static const double _boughCut = 0.62;

  factory TreeLayout._build({
    required InviteTree tree,
    required TreeParams params,
    required Curve4 trunk,
    required List<TreeAttachment> attachments,
    required Map<int, Offset> points,
    required Map<int, double> forks,
    required int settledCount,
  }) {
    final byId = {for (final n in tree.nodes) n.id: n};
    final stages = tree.stages;
    final branches = tree.branchOf;
    final weights = _weights(tree);
    // Сук тянет на себе всех, кто на нём растёт.
    for (final a in attachments.reversed) {
      final attach = a.attach;
      if (attach != null && attach < 0) {
        weights[attach] = (weights[attach] ?? 0) + weights[a.id]!;
      }
    }

    final twigs = <int, TreeTwig>{};
    int maxLevel = 0;
    for (final a in attachments) {
      final isBough = a.id < 0;
      final parent = a.attach == null ? null : twigs[a.attach]!;
      final axis = parent?.curve ?? trunk;
      final t = forks[a.id]!;
      final tip = points[a.id]!;
      final start = axis.at(t);
      final follow = parent != null || params.wood < 1 ? 0.7 : 0.45;
      final (limb, direction) = _limb(
        start,
        unit(axis.directionAt(t) * follow + unit(tip - start)),
        tip,
        params,
      );
      // Ветка не шире того места, откуда растёт, иначе на стыке ступенька.
      final widthHere = parent != null
          ? mix(parent.startWidth, parent.endWidth, t)
          : mix(params.trunkWidth, params.trunkWidth * 0.42, t);
      final width = math.min(
        widthHere,
        math.max(
          params.minWidth,
          params.trunkWidth *
              0.82 *
              math.sqrt(weights[a.id]! / math.max(tree.nodes.length, 1)),
        ),
      );
      final level = (parent?.level ?? 0) + 1;
      maxLevel = math.max(maxLevel, level);
      twigs[a.id] = TreeTwig(
        id: a.id,
        attach: a.attach,
        stage: stages[a.id],
        level: level,
        depth: byId[a.id]?.depth ?? parent?.depth ?? 0,
        branch: isBough ? parent?.branch : branches[a.id],
        group: parent?.group ?? a.id,
        curve: isBough ? limb.cut(_boughCut) : limb,
        direction: direction,
        tip: tip,
        startWidth: width,
        endWidth: isBough
            ? math.max(math.min(width, params.minWidth), width * 0.55)
            : math.min(width, math.max(params.minWidth * 0.75, width * 0.42)),
        forkAt: t,
      );
    }
    _placeFruits(twigs, params, trunk);
    return TreeLayout._(
      tree: tree,
      params: params,
      trunk: trunk,
      twigs: twigs,
      attachments: attachments,
      points: points,
      forks: forks,
      maxLevel: maxLevel,
      settledCount: settledCount,
    );
  }

  /// Отводит плоды в сторону там, где они закрыли бы лист, ствол или друг
  /// друга.
  static void _placeFruits(
    Map<int, TreeTwig> twigs,
    TreeParams p,
    Curve4 trunk,
  ) {
    final r = p.fruitRadius;
    final reach = r * 3.5 + p.leaf;
    final placed = <Offset>[];
    for (final twig in twigs.values.toList()) {
      if (twig.stage != InviteStage.fruit) continue;
      final base = twig.curve.at(TreeTwig.fruitAt);
      final near = [
        for (final other in twigs.values)
          if (!other.isBough && (other.tip - base).distance < reach) other,
      ];
      final wood = [
        for (int i = 0; i <= 16; i++) ...[
          (trunk.at(i / 16), mix(p.trunkWidth, p.trunkWidth * 0.42, i / 16)),
          (
            twig.curve.at(i / 16 * 0.9),
            mix(twig.startWidth, twig.endWidth, i / 16),
          ),
        ],
      ];
      double best = double.infinity;
      double shift = 0;
      for (final s in const [0.0, -1.2, 1.2, -2.0, 2.0]) {
        final center = TreeShapes.fruitCenter(base, r, s);
        // Насколько плод заходит на соседей, в радиусах.
        double cost = s.abs() * 0.12;
        for (final other in near) {
          final half = other.direction * (p.leaf * 0.4);
          final gap =
              _toSegment(center, other.tip - half, other.tip + half) -
              r -
              p.leaf * 0.2;
          if (gap < 0) cost += -gap / r;
        }
        double onWood = 0;
        for (final (point, width) in wood) {
          onWood = math.max(onWood, r + width / 2 - (center - point).distance);
        }
        cost += onWood / r * 0.6;
        for (final other in placed) {
          final gap = (center - other).distance - 2.1 * r;
          if (gap < 0) cost += -gap / r;
        }
        if (cost < best - 1e-9) {
          best = cost;
          shift = s;
        }
      }
      placed.add(TreeShapes.fruitCenter(base, r, shift));
      if (shift != 0) twigs[twig.id] = twig._with(fruitShift: shift);
    }
  }

  static double _toSegment(Offset q, Offset a, Offset b) {
    final ab = b - a;
    final t = (dot(q - a, ab) / ab.distanceSquared).clamp(0.0, 1.0);
    return (q - a - ab * t).distance;
  }

  /// Сколько людей на каждой ветке, считая её начало.
  static Map<int, int> _weights(InviteTree tree) {
    final weights = {for (final n in tree.nodes) n.id: 1};
    for (final n in tree.nodes.reversed) {
      final parent = n.parentId;
      if (parent != null) weights[parent] = weights[parent]! + weights[n.id]!;
    }
    return weights;
  }

  // ─── Новые люди ───────────────────────────────────────────────────────────

  /// Раскладка для [tree], в которой прежние листья остаются на местах.
  ///
  /// Целиком крона раскладывается заново, только если людей стало больше
  /// примерно на треть или [previous] — от другого дерева.
  static TreeLayout update(TreeLayout? previous, InviteTree tree) {
    final count = tree.nodes.length;
    previous = previous?.keeping(tree);
    if (previous == null || !previous.isStartOf(tree)) return TreeLayout(tree);

    final settled = previous.settledCount;
    if (count > previous.tree.nodes.length &&
        (count <= 3 || count > math.max(settled + 2, settled * 1.35))) {
      return TreeLayout(tree)._facing(previous);
    }
    TreeLayout layout = previous;
    for (int i = previous.tree.nodes.length; i < count; i++) {
      layout = layout._insert(tree, i);
    }
    return TreeLayout._build(
      tree: tree,
      params: layout.params,
      trunk: layout.trunk,
      attachments: layout.attachments,
      points: layout.points,
      forks: layout.forks,
      settledCount: settled,
    );
  }

  /// Та же крона или её зеркальное отражение — смотря где прежним листьям
  /// ближе до новых мест.
  TreeLayout _facing(TreeLayout previous) {
    Offset mirrored(Offset p) => Offset(2 * root.dx - p.dx, p.dy);
    double straight = 0;
    double flipped = 0;
    for (final n in previous.tree.nodes) {
      final old = previous.points[n.id]!;
      straight += (points[n.id]! - old).distance;
      flipped += (mirrored(points[n.id]!) - old).distance;
    }
    if (straight <= flipped) return this;
    return TreeLayout._build(
      tree: tree,
      params: params,
      trunk: trunk,
      attachments: attachments,
      points: points.map((id, p) => MapEntry(id, mirrored(p))),
      forks: forks,
      settledCount: settledCount,
    );
  }

  /// Эта же крона без почек, которых в [other] больше нет: прежние листья
  /// остаются на местах. Если исчез не только тот, кто открыл ссылку, это
  /// другое дерево, и раскладка возвращается как есть.
  TreeLayout keeping(InviteTree other) {
    final stayed = tree.keeping(other);
    if (identical(stayed, tree)) return this;
    if (stayed.installed != tree.installed) return this;
    final count = stayed.nodes.length;
    if (count <= 3) return TreeLayout(stayed);

    // Сук, на котором никого не осталось, убираем: голых веток на дереве нет.
    final used = {for (final n in stayed.nodes) n.id};
    final kept = <TreeAttachment>[];
    for (final a in attachments.reversed) {
      if (!used.contains(a.id)) continue;
      kept.add(a);
      if (a.attach case final host?) used.add(host);
    }
    final trimmed = TreeLayout._build(
      tree: stayed,
      params: params,
      trunk: trunk,
      attachments: kept.reversed.toList(),
      points: {for (final a in kept) a.id: points[a.id]!},
      forks: {for (final a in kept) a.id: forks[a.id]!},
      settledCount: settledCount,
    );
    // Без многих почек крона стала бы редкой: собираем её заново.
    return count * 1.35 < settledCount
        ? TreeLayout(stayed)._facing(trimmed)
        : trimmed;
  }

  /// [other] — это же дерево, на котором могли появиться новые люди.
  bool isStartOf(InviteTree other) {
    final mine = tree.nodes;
    if (mine.length > other.nodes.length) return false;
    for (int i = 0; i < mine.length; i++) {
      if (mine[i].id != other.nodes[i].id ||
          mine[i].parentId != other.nodes[i].parentId) {
        return false;
      }
    }
    return true;
  }

  /// Находит место человеку номер [index] из [full]: соседи лишь слегка
  /// расступаются.
  TreeLayout _insert(InviteTree full, int index) {
    final node = full.nodes[index];
    final p = params;
    final step = p.spacing;
    final others = [for (final n in tree.nodes) points[n.id]!];

    // Человека можно посадить на ветку пригласившего или на её сучья.
    int? ownerOf(int boughId) {
      TreeTwig twig = twigs[boughId]!;
      while (twig.isBough && twig.attach != null) {
        twig = twigs[twig.attach]!;
      }
      return twig.isBough ? null : twig.id;
    }

    final hosts = <(int?, Curve4)>[
      (
        node.parentId,
        node.parentId == null ? trunk : twigs[node.parentId]!.curve,
      ),
      for (final a in attachments)
        if (a.id < 0 && ownerOf(a.id) == node.parentId)
          (a.id, twigs[a.id]!.curve),
    ];

    double best = double.negativeInfinity;
    Offset place = Offset.zero;
    double fork = 0.7;
    int? host = node.parentId;
    for (final (hostId, axis) in hosts) {
      final onTrunk = hostId == null;
      final taken = [
        for (final a in attachments)
          if (a.attach == hostId) forks[a.id]!,
      ];
      for (int i = 0; i <= 12; i++) {
        final t = mix(onTrunk ? 0.5 : 0.3, onTrunk ? 0.95 : 0.85, i / 12);
        final start = axis.at(t);
        final along = axis.directionAt(t);
        double free = 0.1;
        for (final other in taken) {
          free = math.min(free, (other - t).abs());
        }
        for (final side in const [-1, 1]) {
          for (final angle in const [0.6, 0.9, 1.2]) {
            final ca = math.cos(angle * side);
            final sa = math.sin(angle * side);
            final direction = Offset(
              along.dx * ca - along.dy * sa,
              along.dx * sa + along.dy * ca,
            );
            for (final reach in const [1.0, 1.35, 1.7]) {
              final q =
                  start + direction * (reach * math.min(step, p.leaf * 1.5));
              double gap = 1.1 * step;
              for (final o in others) {
                gap = math.min(gap, (o - q).distance);
              }
              double score = gap - reach * step * 0.12 + free * step * 1.2;
              if (q.dy > p.crownCenter.dy + p.crownBottom * 0.9) score -= 50;
              if ((q.dx - root.dx).abs() > 184 - p.leaf * 0.5) score -= 80;
              if (q.dy < 14 + p.leaf * 0.5) score -= 80;
              if (p.openness > 0) {
                final gap = trunk.nearest(q).$2 - p.leaf * 0.55;
                if (gap < 0) score += gap * 2 * p.openness;
              }
              if (score > best) {
                best = score;
                place = q;
                fork = t;
                host = hostId;
              }
            }
          }
        }
      }
    }

    final ids = [for (final n in tree.nodes) n.id, node.id];
    final spots = [...others, place];
    final near = 3.2 * step;
    final apart = 0.84 * math.min(step, p.leaf * 1.25);
    for (int pass = 0; pass < 14; pass++) {
      for (int i = 0; i < spots.length; i++) {
        for (int j = i + 1; j < spots.length; j++) {
          final a = spots[i];
          final b = spots[j];
          final delta = b - a;
          final distance = delta.distance;
          if (distance >= apart) continue;
          if ((a - place).distance > near && (b - place).distance > near) {
            continue;
          }
          final push = unit(delta) * ((apart - distance) * 0.3);
          spots[i] = _inside(a - push, p);
          spots[j] = _inside(b + push, p);
        }
      }
    }

    final grown = InviteTree(full.nodes.sublist(0, index + 1));
    return TreeLayout._build(
      tree: grown,
      params: p,
      trunk: trunk,
      attachments: [...attachments, (id: node.id, attach: host)],
      points: {
        ...points,
        for (int i = 0; i < ids.length; i++) ids[i]: spots[i],
      },
      forks: {...forks, node.id: fork},
      settledCount: settledCount,
    );
  }

  /// Не даёт листу выйти за край холста.
  static Offset _inside(Offset q, TreeParams p) {
    final margin = p.leaf * 0.65;
    return Offset(
      q.dx.clamp(margin, size.width - margin),
      math.max(q.dy, margin),
    );
  }

  // ─── Ветер ────────────────────────────────────────────────────────────────

  /// Дерево таким, каким его застал ветер: части кроны повёрнуты вокруг мест,
  /// где они отходят от ствола, а росток согнут целиком. С этого кадра
  /// начинается событие, поэтому крона возвращается на место плавно.
  TreeLayout swayed(double Function(int group) angleOf) {
    final isSprout = params.wood < 1;
    final tilt = isSprout ? angleOf(0) : 0.0;
    return TreeLayout._(
      tree: tree,
      params: params,
      trunk: trunk.turned(root, tilt),
      twigs: twigs.map((id, twig) {
        final pivot = isSprout ? root : twigs[twig.group]!.curve.a;
        final angle = isSprout ? tilt : angleOf(twig.group);
        return MapEntry(
          id,
          twig._with(
            curve: twig.curve.turned(pivot, angle),
            direction: rotated(twig.direction, angle),
            tip: pivot + rotated(twig.tip - pivot, angle),
          ),
        );
      }),
      attachments: attachments,
      points: points,
      forks: forks,
      maxLevel: maxLevel,
      settledCount: settledCount,
      tilt: tilt,
    );
  }

  // ─── Плавный переход ──────────────────────────────────────────────────────

  static TreeLayout lerp(TreeLayout a, TreeLayout b, double t) {
    if (t >= 1 || identical(a, b)) return b;
    final trunk = Curve4.lerp(a.trunk, b.trunk, t);

    // Опора новой ветки ещё в пути. Ветка держится за неё, а не ждёт на том
    // месте, куда опора придёт: иначе почка повисла бы в воздухе.
    final shifts = <int, Offset>{};
    Offset shiftOf(TreeTwig twig) => shifts[twig.id] ??= () {
      final support = b.twigs[twig.attach];
      if (support == null) {
        return trunk.at(twig.forkAt) - b.trunk.at(twig.forkAt);
      }
      final old = a.twigs[support.id];
      if (old == null) return shiftOf(support);
      return Curve4.lerp(old.curve, support.curve, t).at(twig.forkAt) -
          support.curve.at(twig.forkAt);
    }();

    return TreeLayout._(
      tree: b.tree,
      params: TreeParams.lerp(a.params, b.params, t),
      trunk: trunk,
      twigs: b.twigs.map((id, to) {
        final from = a.twigs[id];
        if (from == null) {
          // Новый сук утолщается с нуля; новый человек растёт сам.
          final k = to.isBough ? t : 1.0;
          final shift = shiftOf(to);
          return MapEntry(
            id,
            to._with(
              curve: to.curve.shifted(shift),
              tip: to.tip + shift,
              startWidth: to.startWidth * k,
              endWidth: to.endWidth * k,
            ),
          );
        }
        return MapEntry(
          id,
          to._with(
            curve: Curve4.lerp(from.curve, to.curve, t),
            direction: unit(mixOffset(from.direction, to.direction, t)),
            tip: mixOffset(from.tip, to.tip, t),
            startWidth: mix(from.startWidth, to.startWidth, t),
            endWidth: mix(from.endWidth, to.endWidth, t),
            fruitShift: mix(from.fruitShift, to.fruitShift, t),
          ),
        );
      }),
      attachments: b.attachments,
      points: b.points,
      forks: b.forks,
      maxLevel: b.maxLevel,
      settledCount: b.settledCount,
      tilt: mix(a.tilt, b.tilt, t),
    );
  }

  // ─── Хранение на устройстве ───────────────────────────────────────────────

  static const int _format = 2;

  Map<String, Object?> toJson() => {
    'v': _format,
    'settled': settledCount,
    'people': [
      for (final n in tree.nodes) [n.id, n.parentId, n.installed ? 1 : 0],
    ],
    'twigs': [
      for (final a in attachments)
        [
          a.id,
          a.attach,
          _rounded(points[a.id]!.dx, 100),
          _rounded(points[a.id]!.dy, 100),
          _rounded(forks[a.id]!, 10000),
        ],
    ],
  };

  static double _rounded(double value, int precision) =>
      (value * precision).round() / precision;

  /// Восстанавливает раскладку такой, какой она была записана: без тех, кто
  /// появился в [tree] позже, и без исчезнувших почек. Если запись не от этого
  /// дерева — `null`.
  static TreeLayout? fromJson(Map<String, Object?> json, InviteTree tree) {
    if (json['v'] != _format) return null;
    final people = (json['people']! as List).cast<List>();
    final known = {for (final n in tree.nodes) n.id: n};
    final depths = <int?, int>{null: 0};
    final nodes = <InviteNode>[];
    for (final person in people) {
      final id = person[0] as int;
      final parentId = person[1] as int?;
      // В старых записях не отмечено, кто уже скачал приложение.
      final wasInstalled = person.length < 3 || person[2] == 1;
      final node = known[id];
      if (node == null ? wasInstalled : node.parentId != parentId) return null;
      nodes.add(
        InviteNode(
          id: id,
          parentId: parentId,
          installed: wasInstalled && node!.installed,
          depth: depths[id] = depths[parentId]! + 1,
        ),
      );
    }
    final settled = json['settled']! as int;
    final params = _paramsFor(settled);
    final attachments = <TreeAttachment>[];
    final points = <int, Offset>{};
    final forks = <int, double>{};
    for (final twig in (json['twigs']! as List).cast<List>()) {
      final id = twig[0] as int;
      attachments.add((id: id, attach: twig[1] as int?));
      points[id] = Offset(
        (twig[2] as num).toDouble(),
        (twig[3] as num).toDouble(),
      );
      forks[id] = (twig[4] as num).toDouble();
    }
    final layout = TreeLayout._build(
      tree: InviteTree(nodes),
      params: params,
      trunk: settled > 2 ? _trunkCurve(params) : _sproutStem(settled),
      attachments: attachments,
      points: points,
      forks: forks,
      settledCount: settled,
    ).keeping(tree);
    return layout.isStartOf(tree) ? layout : null;
  }
}

/// Раскладывает крону целиком: равномерно расставляет листья, а потом делит их
/// между ветвями так, чтобы у каждой был свой цельный участок.
class _Planner {
  final InviteTree tree;
  final TreeParams p;
  final Curve4 trunk;

  final attachments = <TreeAttachment>[];
  final points = <int, Offset>{};
  final forks = <int, double>{};

  final Map<int, int> _weights;
  final _children = <int?, List<int>>{};
  final _boughs = <int, List<int>>{};

  _Planner(this.tree, this.p, this.trunk)
    : _weights = TreeLayout._weights(tree) {
    for (final n in tree.nodes) {
      _children.putIfAbsent(n.parentId, () => []).add(n.id);
    }
  }

  void plan() {
    final count = tree.nodes.length;
    final roots = _gather(_children[null]!);
    final sets = <int, List<Offset>>{};
    List<Offset> pool = _evenPoints(count);

    // Короткие веточки — ближе к стволу; густые ветви делят крону на секторы.
    final smallMax = count > 12 ? math.max(2, (count * 0.012).round()) : 0;
    final small = roots.where((r) => _weights[r]! <= smallMax).toList();
    final big = roots.where((r) => _weights[r]! > smallMax).toList();
    if (small.isNotEmpty) {
      final taken = small.fold(0, (sum, r) => sum + _weights[r]!);
      pool = stableSorted(pool, (q) {
        double nearest = double.infinity;
        for (double t = 0.5; t <= 1; t += 0.05) {
          nearest = math.min(nearest, (trunk.at(t) - q).distance);
        }
        return nearest;
      });
      final inner = pool.sublist(0, taken);
      pool = pool.sublist(taken);
      for (final (share, set) in _split(
        inner,
        small,
        trunk.at(0.45),
        trunk.at(1),
      )) {
        sets[share.id] = set;
      }
    }
    pool = stableSorted(pool, _angle);
    final left = <int>[];
    final right = <int>[];
    for (final (i, id) in big.indexed) {
      (i.isOdd ? left : right).add(id);
    }
    int next = 0;
    for (final id in [...left.reversed, ...right]) {
      sets[id] = pool.sublist(next, next += _weights[id]!);
    }

    // Дальние ветви отходят от ствола ниже, верхняя продолжает ствол.
    final rootForks = _spaced(
      [
        for (final id in roots)
          _Fork(id, sets[id]!, () {
            final center = centroid(sets[id]!);
            return small.contains(id)
                ? trunk.nearest(center).$1 - 0.08
                : mix(1, 0.42, (_angle(center).abs() / 1.9).clamp(0.0, 1.0));
          }()),
      ],
      0.42,
      1,
    );
    rootForks.last.t = 1;
    for (final f in rootForks) {
      forks[f.id] = f.t;
    }
    for (final id in roots) {
      final t = forks[id]!;
      _grow(id, sets[id]!, trunk.at(t), trunk.directionAt(t), null);
    }

    if (count > 12) _tighten(big);
  }

  /// Чуть стягивает каждую густую ветвь к её середине: между ветвями
  /// появляется воздух.
  void _tighten(List<int> big) {
    final top = <int, int>{};
    for (final a in attachments) {
      top[a.id] = a.attach == null ? a.id : top[a.attach]!;
    }
    for (final root in big) {
      final ids = [
        for (final a in attachments)
          if (top[a.id] == root) a.id,
      ];
      final center = centroid([for (final id in ids) points[id]!]);
      final k = ids.length > 5 ? 0.035 + 0.055 * p.fullness : 0.03;
      for (final id in ids) {
        points[id] = mixOffset(points[id]!, center, k);
      }
    }
  }

  /// Если одиночек много, собирает их на общие сучья по 4–8.
  List<int> _gather(List<int> ids) {
    final single = ids.where((i) => _weights[i]! <= 2).toList();
    if (single.length < 8) return ids;
    List<int> group = single;
    do {
      final perBough = math.sqrt(group.length).round().clamp(4, 8);
      final boughCount = (group.length / perBough).ceil();
      final next = <int>[];
      for (int b = 0; b < boughCount; b++) {
        final members = [
          for (int i = b; i < group.length; i += boughCount) group[i],
        ];
        final id = -(_boughs.length + 1);
        _boughs[id] = members;
        _weights[id] = members.fold(0, (sum, m) => sum + _weights[m]!);
        next.add(id);
      }
      group = next;
    } while (group.length > 8);
    final gathered = single.toSet();
    return [...ids.where((i) => !gathered.contains(i)), ...group];
  }

  void _grow(
    int id,
    List<Offset> set,
    Offset start,
    Offset leaving,
    int? attach,
  ) {
    final isBough = id < 0;
    attachments.add((id: id, attach: attach));

    // Лист самой ветки — на дальнем конце её участка.
    final toCenter = unit(centroid(set) - start);
    Offset tip = set.first;
    double best = double.negativeInfinity;
    for (final q in set) {
      final r = q - start;
      final score =
          dot(r, toCenter) -
          0.55 * (r.dx * toCenter.dy - r.dy * toCenter.dx).abs();
      if (score > best) {
        best = score;
        tip = q;
      }
    }
    points[id] = tip;

    final children = isBough
        ? _boughs[id]
        : _children[id] == null
        ? null
        : _gather(_children[id]!);
    if (children == null) return;

    Curve4 axis = TreeLayout._limb(
      start,
      unit(leaving * 0.7 + unit(tip - start)),
      tip,
      p,
    ).$1;
    if (isBough) axis = axis.cut(TreeLayout._boughCut);

    List<int> rest = children;
    List<Offset> free = [
      for (final q in set)
        if (!identical(q, tip)) q,
    ];
    _Fork? lead;
    if (isBough) {
      // Сук заканчивается веточкой одного из своих людей, а не обрубком.
      int leadId = children.first;
      for (final c in children) {
        if (_weights[c]! < _weights[leadId]!) leadId = c;
      }
      free = stableSorted(free, (q) => (q - tip).distance);
      final extra = _weights[leadId]! - 1;
      lead = _Fork(leadId, [tip, ...free.take(extra)], 1);
      free = free.sublist(extra);
      rest = [
        for (final c in children)
          if (c != leadId) c,
      ];
    }
    final childForks = rest.isEmpty
        ? <_Fork>[]
        : _spaced(
            [
              for (final (share, part) in _split(free, rest, start, tip))
                _Fork(share.id, part, () {
                  final (t, distance) = axis.nearest(centroid(part));
                  final length = (axis.d - axis.a).distance;
                  return t - distance * 0.75 / (length == 0 ? 1 : length);
                }()),
            ],
            isBough ? 0.3 : 0.16,
            isBough ? 0.94 : 0.88,
          );
    if (lead != null) childForks.add(lead);
    for (final f in childForks) {
      forks[f.id] = f.t;
      _grow(f.id, f.set, axis.at(f.t), axis.directionAt(f.t), id);
    }
  }

  double _angle(Offset q) {
    final d = q - p.crownCenter;
    return math.atan2(d.dx, -d.dy);
  }

  bool _inCrown(double x, double y) {
    final dx = x - p.crownCenter.dx;
    final dy = y - p.crownCenter.dy;
    final wave = 1 + math.sin(math.atan2(dx, -dy) * 5.5 + 0.6);
    final k = 1 - 0.045 * p.fullness * wave;
    final rx = dx / p.crownWidth / k;
    final double reach;
    if (dy < 0) {
      final ry = dy / p.crownTop / k;
      reach = rx * rx + ry * ry;
    } else {
      final ry = dy / p.crownBottom / k;
      reach = math.pow(rx.abs(), 1.7).toDouble() + math.pow(ry, 1.7).toDouble();
    }
    if (reach > 1) return false;
    // Место вокруг ствола остаётся свободным, у редкой кроны — до верхушки.
    final free = mix(
      -p.crownBottom * 0.25,
      trunk.d.dy - p.crownCenter.dy - p.leaf * 0.45,
      p.openness,
    );
    return !(dy > free && dx.abs() < p.trunkWidth * 0.7 + p.leaf * 0.55);
  }

  /// Равномерно расставляет [count] точек по кроне (метод Ллойда).
  List<Offset> _evenPoints(int count) {
    final random = TreeRandom(count * 7 + 3);
    final area = math.pi / 2 * p.crownWidth * (p.crownTop + p.crownBottom);
    final step = math.sqrt(area / math.max(900, count * 14));
    final xs = <double>[];
    final ys = <double>[];
    final center = p.crownCenter;
    for (
      double y = center.dy - p.crownTop;
      y < center.dy + p.crownBottom;
      y += step
    ) {
      for (
        double x = center.dx - p.crownWidth;
        x < center.dx + p.crownWidth;
        x += step
      ) {
        if (!_inCrown(x, y)) continue;
        xs.add(x + (random.next() - 0.5) * step * 0.5);
        ys.add(y + (random.next() - 0.5) * step * 0.5);
      }
    }
    final sampleX = Float64List.fromList(xs);
    final sampleY = Float64List.fromList(ys);
    final px = Float64List(count);
    final py = Float64List(count);
    for (int i = 0; i < count; i++) {
      final s = random.below(sampleX.length);
      px[i] = sampleX[s] + random.next();
      py[i] = sampleY[s] + random.next();
    }
    final sumX = Float64List(count);
    final sumY = Float64List(count);
    final hits = Int32List(count);
    for (int pass = 0; pass < 45; pass++) {
      sumX.fillRange(0, count, 0);
      sumY.fillRange(0, count, 0);
      hits.fillRange(0, count, 0);
      for (int s = 0; s < sampleX.length; s++) {
        final x = sampleX[s];
        final y = sampleY[s];
        int nearest = 0;
        double best = double.infinity;
        for (int i = 0; i < count; i++) {
          final dx = x - px[i];
          final dy = y - py[i];
          final d = dx * dx + dy * dy;
          if (d < best) {
            best = d;
            nearest = i;
          }
        }
        sumX[nearest] += x;
        sumY[nearest] += y;
        hits[nearest]++;
      }
      for (int i = 0; i < count; i++) {
        if (hits[i] > 0) {
          px[i] = sumX[i] / hits[i];
          py[i] = sumY[i] / hits[i];
        } else {
          final s = random.below(sampleX.length);
          px[i] = sampleX[s];
          py[i] = sampleY[s];
        }
      }
    }
    return [for (int i = 0; i < count; i++) Offset(px[i], py[i])];
  }

  /// Делит [set] между [ids]: каждому столько точек, сколько на нём людей, и
  /// так, чтобы участок был цельным.
  List<(_Share, List<Offset>)> _split(
    List<Offset> set,
    List<int> ids,
    Offset start,
    Offset tip,
  ) {
    final shares = [for (final id in ids) _Share(id, _weights[id]!)];
    final along = unit(tip - start);
    final across = Offset(-along.dy, along.dx);
    final length = (tip - start).distance;
    final count = set.length;

    // Сначала делим на левую и правую половину, потом меняемся точками, пока
    // это уменьшает разброс.
    final left = [for (int i = 0; i < shares.length; i += 2) i];
    final right = [for (int i = 1; i < shares.length; i += 2) i];
    final leftSize = left.fold(0, (sum, i) => sum + shares[i].weight);
    final byside = stableSorted(
      List.generate(count, (i) => i),
      (i) => dot(set[i] - start, across),
    );
    final owner = Int32List(count);
    final order = <int>[];
    for (final (side, part) in [
      (left, byside.sublist(0, leftSize)),
      (right, byside.sublist(leftSize)),
    ]) {
      final sorted = stableSorted(part, (i) => dot(set[i] - start, along));
      int next = 0;
      for (final s in side) {
        for (int k = 0; k < shares[s].weight; k++) {
          owner[sorted[next]] = s;
          order.add(sorted[next]);
          next++;
        }
      }
    }

    // Одиночным листьям выгодно держаться ближе к ветке.
    final offAxis = Float64List(count);
    for (int i = 0; i < count; i++) {
      final r = set[i] - start;
      final onAxis = along * dot(r, along).clamp(0.0, length);
      offAxis[i] = 1.2 * (r - onAxis).distanceSquared;
    }
    List<Offset> partOf(int s) => [
      for (final i in order)
        if (owner[i] == s) set[i],
    ];

    final width = shares.length;
    final cost = Float64List(count * width);
    for (int pass = 0; pass < 14; pass++) {
      for (int s = 0; s < width; s++) {
        shares[s].center = centroid(partOf(s));
      }
      for (int i = 0; i < count; i++) {
        for (int s = 0; s < width; s++) {
          final d = (set[i] - shares[s].center).distanceSquared;
          cost[i * width + s] = d + (shares[s].weight <= 2 ? offAxis[i] : 0);
        }
      }
      bool moved = false;
      for (int i = 0; i < count; i++) {
        for (int j = i + 1; j < count; j++) {
          final a = owner[i];
          final b = owner[j];
          if (a == b) continue;
          final swapped = cost[i * width + b] + cost[j * width + a];
          final current = cost[i * width + a] + cost[j * width + b];
          if (swapped < current - 1e-6) {
            owner[i] = b;
            owner[j] = a;
            moved = true;
          }
        }
      }
      if (!moved) break;
    }
    return [for (int s = 0; s < width; s++) (shares[s], partOf(s))];
  }

  /// Разносит места, где ветки отходят от родителя, чтобы не было пучков.
  static List<_Fork> _spaced(List<_Fork> items, double low, double high) {
    final sorted = stableSorted(items, (f) => f.t);
    final count = sorted.length;
    if (count == 0) return sorted;
    final gap = math.min(0.16, (high - low) / count);
    for (int i = 0; i < count; i++) {
      final from = low + gap * i;
      sorted[i].t = math.min(high, math.max(from, sorted[i].t));
      if (i > 0) sorted[i].t = math.max(sorted[i].t, sorted[i - 1].t + gap);
    }
    for (int i = count - 1; i >= 0; i--) {
      sorted[i].t = math.min(sorted[i].t, high - gap * (count - 1 - i));
    }
    return sorted;
  }
}
