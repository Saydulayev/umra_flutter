import 'dart:math' as math;

import 'package:flutter/animation.dart';

import '../../models/invite_tree.dart';
import 'tree_geometry.dart';
import 'tree_layout.dart';

/// Насколько выросла ветка человека и всё, что на ней. Везде 0 — ещё нет,
/// 1 — готово.
class TwigState {
  final double grow;
  final double bud;

  /// 0 — закрытая почка, 1 — раскрытый лист.
  final double open;
  final double fruit;
  final double ripe;

  /// Почка сжимается перед тем, как раскрыться.
  final double squeeze;

  const TwigState({
    this.grow = 1,
    this.bud = 1,
    this.open = 1,
    this.fruit = 1,
    this.ripe = 1,
    this.squeeze = 0,
  });

  static const TwigState full = TwigState();
}

/// Какая часть дерева видна: приближение к точке [focus].
class TreeCamera {
  final Offset focus;
  final double zoom;

  const TreeCamera(this.focus, this.zoom);

  static final TreeCamera home = TreeCamera(
    TreeLayout.size.center(Offset.zero),
    1,
  );

  /// Середина видимой части. За край холста камера не выходит.
  Offset get center {
    final half = TreeLayout.size.center(Offset.zero);
    final mx = half.dx - half.dx / zoom;
    final my = half.dy - half.dy / zoom;
    return Offset(
      focus.dx.clamp(half.dx - mx, half.dx + mx),
      focus.dy.clamp(half.dy - my, half.dy + my),
    );
  }

  /// Место на дереве, которое видно в точке [p] холста.
  Offset toTree(Offset p) =>
      center + (p - TreeLayout.size.center(Offset.zero)) / zoom;

  static TreeCamera lerp(TreeCamera a, TreeCamera b, double t) =>
      TreeCamera(mixOffset(a.focus, b.focus, t), mix(a.zoom, b.zoom, t));
}

double _phase(
  double ms,
  double start,
  double duration, [
  Curve curve = Curves.linear,
]) => curve.transform(((ms - start) / duration).clamp(0.0, 1.0));

/// Анимация дерева: состояние каждой ветки в момент `ms` от начала.
abstract class TreeMotion {
  /// Передышка между шагами: листья, потом почки, потом плоды.
  static const double pause = 250;

  /// Каким дерево станет в конце.
  final TreeLayout target;

  const TreeMotion(this.target);

  double get duration;

  /// Когда всё выросло. Дальше может двигаться только камера.
  double get grownAt => duration;

  double trunkAt(double ms) => 1;
  double seedLeavesAt(double ms) => 1;
  TwigState twigAt(int id, double ms);

  /// Когда ветка человека уже целиком видна.
  double shownAt(int id);
  TreeLayout layoutAt(double ms) => target;
  TreeCamera cameraAt(double ms) => TreeCamera.home;
}

/// Дерево вырастает целиком: ствол и ветви с листьями, потом почки, потом плоды.
/// Шаги идут по очереди, чтобы каждый было видно отдельно.
class TreeGrowth extends TreeMotion {
  static const double _trunkDuration = 700;
  static const double _seedLeavesStart = 600;
  static const double _seedLeavesDuration = 1000;

  final _start = <int, double>{};
  late final double _twigDuration;
  late final double _fruitStart;
  late final double _duration;

  TreeGrowth(super.target) {
    final levels = math.max(1, target.maxLevel);
    final step = 1050 / levels;
    _twigDuration = levels <= 2 ? 650 : 460;
    double last = 0;
    for (final a in target.attachments) {
      final twig = target.twigs[a.id]!;
      double start = 450 + step * (twig.level - 1) + 90 * (1 - twig.forkAt);
      if (a.attach != null) {
        // Ветка появляется, когда родитель дорос до её места.
        final reached = 1 - math.pow(1 - twig.forkAt, 1 / 3);
        start = math.max(start, _start[a.attach]! + _twigDuration * reached);
      } else {
        final reached = 1 - math.pow(1 - twig.forkAt, 1 / 3);
        start = math.max(start, _trunkDuration * reached);
      }
      _start[a.id] = start;
      last = math.max(last, start);
    }
    // Самые дальние ветки тоже успевают вырасти до конца анимации.
    if (last > 1500) {
      final squash = (1500 - _trunkDuration) / (last - _trunkDuration);
      _start.updateAll(
        (_, start) => start <= _trunkDuration
            ? start
            : _trunkDuration + (start - _trunkDuration) * squash,
      );
    }

    double end = _seedLeavesStart + _seedLeavesDuration;
    final buds = <TreeTwig>[];
    final fruits = <TreeTwig>[];
    for (final twig in target.people) {
      if (twig.stage == InviteStage.bud) {
        buds.add(twig);
        continue;
      }
      if (twig.stage == InviteStage.fruit) fruits.add(twig);
      end = math.max(end, _start[twig.id]! + _twigDuration * 0.6 + 520);
    }
    if (buds.isNotEmpty) {
      final start = end + TreeMotion.pause;
      for (final bud in buds) {
        _start[bud.id] = start + _scatter(bud.id);
      }
      end = start + 300 + _twigDuration;
    }
    _fruitStart = end + TreeMotion.pause;
    if (fruits.isNotEmpty) {
      end = _fruitStart + 300 + 450;
    }
    _duration = end;
  }

  /// Почки и плоды появляются почти вместе, но не строем.
  static double _scatter(int id) => (id.abs() * 53 % 300).toDouble();

  @override
  double get duration => _duration;

  @override
  double trunkAt(double ms) =>
      _phase(ms, 0, _trunkDuration, Curves.easeOutCubic);

  @override
  double seedLeavesAt(double ms) =>
      _phase(ms, _seedLeavesStart, _seedLeavesDuration);

  @override
  TwigState twigAt(int id, double ms) {
    final start = _start[id]!;
    return TwigState(
      grow: _phase(ms, start, _twigDuration, Curves.easeOutCubic),
      bud: _phase(ms, start, 200, Curves.easeOutCubic),
      open: _phase(ms, start + _twigDuration * 0.6, 520, Curves.easeInOutCubic),
      fruit: target.twigs[id]!.stage == InviteStage.fruit
          ? _phase(ms, _fruitStart + _scatter(id), 450, Curves.easeOutBack)
          : 1,
    );
  }

  @override
  double shownAt(int id) => _start[id]! + _twigDuration;
}

/// На дереве что-то изменилось: раскрылись листья, появились почки, завязались
/// плоды. Сколько бы людей ни пришло, каждый шаг показывается однажды.
class TreeChange extends TreeMotion {
  /// Что было на экране в начале.
  final TreeLayout from;

  /// Анимация, которую это событие застало, и её время. Всё, что тогда ещё
  /// росло, дорастает, а камера отправляется с того места, где была.
  final TreeMotion? running;
  final double runningMs;

  final _born = <int, double>{};
  final _opened = <int, double>{};
  final _ripened = <int>{};
  final _cameraMoves = <(double, double, TreeCamera)>[];

  late final double _layoutStart;
  late final double _layoutDuration;
  late final double _fruitStart;
  late final double _grownAt;
  late final double _duration;

  /// [before] — дерево до изменения.
  TreeChange({
    required TreeLayout before,
    required this.from,
    required TreeLayout to,
    this.running,
    this.runningMs = 0,
  }) : super(to) {
    final added = <TreeTwig>[];
    final installed = <TreeTwig>[];
    for (final twig in to.people) {
      final old = before.twigs[twig.id];
      if (old == null) {
        added.add(twig);
      } else if (old.stage == InviteStage.bud && twig.stage != old.stage) {
        installed.add(twig);
      }
      if (twig.stage == InviteStage.fruit && old?.stage != InviteStage.fruit) {
        _ripened.add(twig.id);
      }
    }

    // К одному человеку дерево приближается, ради многих — нет.
    final single = added.length + installed.length == 1;
    final isSprout = to.params.wood < 1;
    final zooms = single && !isSprout;
    _layoutStart = zooms ? 350 : 0;
    _layoutDuration = isSprout
        ? 900
        : single
        ? 700
        : 1000;

    double end = _layoutStart + _layoutDuration;
    void bear(List<TreeTwig> people, double from, double lasts) {
      if (people.isEmpty) return;
      final firstLevel = people.map((t) => t.level).reduce(math.min);
      final gap = math.min(25.0, 600 / people.length);
      for (final (i, twig) in people.indexed) {
        final start = from + (twig.level - firstLevel) * 180 + i * gap;
        _born[twig.id] = start;
        end = math.max(end, start + lasts);
      }
    }

    final buds = <TreeTwig>[];
    final leaves = <TreeTwig>[];
    for (final twig in added) {
      (twig.stage == InviteStage.bud ? buds : leaves).add(twig);
    }
    bear(leaves, _layoutStart + 250, 1150);
    for (final twig in installed) {
      // Почка, которую ещё не успели показать, сначала появляется.
      final start = math.max(
        zooms ? 300.0 : 0.0,
        (running?.shownAt(twig.id) ?? 0) - runningMs,
      );
      _opened[twig.id] = start;
      end = math.max(end, start + 1400);
    }
    if (buds.isNotEmpty) {
      final isAlone = leaves.isEmpty && installed.isEmpty;
      final start = isAlone ? _layoutStart + 250 : end + TreeMotion.pause;
      bear(buds, start, 600);
    }
    _fruitStart = end + TreeMotion.pause;
    if (_ripened.isNotEmpty) {
      end = _fruitStart + 1250;
    }
    final stillGrows = running;
    if (stillGrows != null) {
      end = math.max(end, stillGrows.grownAt - runningMs);
    }
    _grownAt = end;

    if (zooms) {
      final zoom = _zoomFor(to.params.fullness);
      final person = (added.isEmpty ? installed : added).single;
      _cameraMoves.add((0, 700, TreeCamera(person.tip, zoom)));
      if (_ripened.isNotEmpty) {
        final sharer = to.twigs[_ripened.first]!;
        _cameraMoves.add((_fruitStart, 500, TreeCamera(sharer.tip, zoom)));
      }
      _cameraMoves.add((end + 900, 800, TreeCamera.home));
      end += 1700;
    } else {
      _cameraMoves.add((0, 700, TreeCamera.home));
    }
    _duration = end;
  }

  static double _zoomFor(double fullness) => fullness < 0.4
      ? 1.12
      : mix(1.15, 2.5, ((fullness - 0.4) / 0.6).clamp(0.0, 1.0));

  @override
  double get duration => _duration;

  @override
  double get grownAt => _grownAt;

  @override
  double trunkAt(double ms) => running?.trunkAt(runningMs + ms) ?? 1;

  @override
  double seedLeavesAt(double ms) => running?.seedLeavesAt(runningMs + ms) ?? 1;

  @override
  TreeLayout layoutAt(double ms) => TreeLayout.lerp(
    from,
    target,
    _phase(ms, _layoutStart, _layoutDuration, Curves.easeInOutCubic),
  );

  @override
  TreeCamera cameraAt(double ms) {
    TreeCamera camera = running?.cameraAt(runningMs) ?? TreeCamera.home;
    for (final (start, duration, to) in _cameraMoves) {
      camera = TreeCamera.lerp(
        camera,
        to,
        _phase(ms, start, duration, Curves.easeInOutCubic),
      );
    }
    return camera;
  }

  @override
  double shownAt(int id) {
    final born = _born[id];
    if (born != null) return born + 600;
    final running = this.running;
    return running != null && running.target.twigs.containsKey(id)
        ? running.shownAt(id) - runningMs
        : 0;
  }

  @override
  TwigState twigAt(int id, double ms) {
    final running = this.running;
    final old = running != null && running.target.twigs.containsKey(id)
        ? running.twigAt(id, runningMs + ms)
        : TwigState.full;
    double fruit = old.fruit;
    double ripe = old.ripe;
    if (_ripened.contains(id)) {
      fruit = _phase(ms, _fruitStart, 800, Curves.easeOutCubic);
      ripe = _phase(ms, _fruitStart + 350, 900, Curves.easeInOutSine);
    }
    final born = _born[id];
    if (born != null) {
      return TwigState(
        grow: _phase(ms, born, 600, Curves.easeOutCubic),
        bud: _phase(ms, born, 500, Curves.easeOutCubic),
        open: _phase(ms, born + 450, 700, Curves.easeInOutCubic),
        fruit: fruit,
        ripe: ripe,
      );
    }
    final opened = _opened[id];
    if (opened != null) {
      final squeeze =
          _phase(ms, opened, 300, Curves.easeInOutSine) -
          _phase(ms, opened + 300, 500, Curves.easeOutCubic);
      return TwigState(
        grow: old.grow,
        bud: old.bud * (1 - 0.06 * squeeze),
        squeeze: squeeze,
        open: _phase(ms, opened + 300, 1100),
        fruit: fruit,
        ripe: ripe,
      );
    }
    return TwigState(
      grow: old.grow,
      bud: old.bud,
      open: old.open,
      squeeze: old.squeeze,
      fruit: fruit,
      ripe: ripe,
    );
  }
}
