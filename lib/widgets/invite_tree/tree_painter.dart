import 'dart:math' as math;
import 'dart:ui' as ui show Gradient, Picture, PictureRecorder;

import 'package:flutter/animation.dart' show Curves;
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:flutter/rendering.dart';

import '../../models/invite_tree.dart';
import 'tree_geometry.dart';
import 'tree_layout.dart';
import 'tree_motion.dart';
import 'tree_shapes.dart';

/// Готовые рисунки ветвей. Пока дерево не меняется, ветер только поворачивает
/// их, а не рисует сотни листьев заново.
class TreePictures {
  final _pictures = <(int, int), ui.Picture>{};

  void clear() {
    for (final picture in _pictures.values) {
      picture.dispose();
    }
    _pictures.clear();
  }
}

/// Рисует один кадр дерева.
class InviteTreePainter extends CustomPainter {
  final TreeLayout layout;
  final InviteTreePalette palette;

  /// Идущая анимация и её время; `null` — дерево выросло целиком.
  final TreeMotion? motion;
  final double ms;

  /// Насколько ветвь поблёкла, от 0 до 1. У сучьев из ствола ветви нет.
  final double Function(int branch) dimOf;

  /// Насколько ветвь выделена, от 0 до 1.
  final double Function(int branch) highlightOf;

  /// Наклон части кроны от ветра, в радианах. `null` — ветра нет.
  final double Function(int group)? sway;

  /// `null` — рисовать заново: дерево сейчас меняется.
  final TreePictures? pictures;

  InviteTreePainter({
    required this.layout,
    required this.palette,
    required this.dimOf,
    required this.highlightOf,
    this.motion,
    this.ms = 0,
    this.sway,
    this.pictures,
  });

  late final Map<int, List<TreeTwig>> _groups = () {
    final groups = <int, List<TreeTwig>>{};
    for (final twig in layout.twigs.values) {
      groups.putIfAbsent(twig.group, () => []).add(twig);
    }
    return groups;
  }();

  late final Map<int, TwigState> _states = {
    for (final id in layout.twigs.keys)
      id: motion?.twigAt(id, ms) ?? TwigState.full,
  };

  /// Что растёт на стволе (`null`) и на общих сучьях.
  late final Map<int?, List<TreeTwig>> _onShared = () {
    final result = <int?, List<TreeTwig>>{};
    for (final twig in layout.twigs.values) {
      if (twig.attach == null || layout.twigs[twig.attach]!.branch == null) {
        result.putIfAbsent(twig.attach, () => []).add(twig);
      }
    }
    return result;
  }();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.scale(size.width / TreeLayout.size.width);

    final camera = motion?.cameraAt(ms) ?? TreeCamera.home;
    canvas.save();
    final middle = TreeLayout.size.center(Offset.zero);
    canvas.translate(middle.dx, middle.dy);
    canvas.scale(camera.zoom);
    canvas.translate(-camera.center.dx, -camera.center.dy);
    _paintTree(canvas);
    canvas.restore();
    if (camera.zoom > 1.01) _paintSoftEdges(canvas, camera.zoom);

    canvas.restore();
  }

  void _paintTree(Canvas canvas) {
    final trunk = motion?.trunkAt(ms) ?? 1;
    _paintGround(canvas, trunk);

    final isSprout = layout.params.wood < 1;
    if (isSprout && sway != null) {
      // Росток гнётся целиком.
      canvas.save();
      _rotate(canvas, TreeLayout.root, sway!(0));
    }
    final ids = _groups.keys.toList();
    final bySize = stableSorted(ids, (id) => -_groups[id]!.length.toDouble());
    for (final id in bySize) {
      _layer(canvas, 0, id, (c) => _paintPads(c, id, ids.indexOf(id)));
    }
    // Выбранную ветвь рисуем последней, чтобы её не закрывали чужие листья.
    final chosen = {
      for (final twig in layout.twigs.values)
        if (_highlight(twig.branch) > 0.01) twig.group,
    };
    for (final id in chosen) {
      _layer(canvas, 4, id, (c) => _paintChosenPads(c, id, ids.indexOf(id)));
    }
    final others = ids.where((id) => !chosen.contains(id)).toList();
    for (final id in others) {
      _layer(canvas, 1, id, (c) => _paintLimbs(c, id));
    }
    if (trunk > 0.01) _paintTrunk(canvas, trunk);
    if (isSprout && trunk > 0.9) _paintSeedLeaves(canvas);
    _paintFoliage(canvas, others);
    for (final id in chosen) {
      _layer(canvas, 1, id, (c) => _paintLimbs(c, id));
    }
    _paintFoliage(canvas, chosen.toList());
    if (isSprout && sway != null) canvas.restore();
  }

  void _paintFoliage(Canvas canvas, List<int> groups) {
    for (final id in groups.reversed) {
      _layer(canvas, 2, id, (c) => _paintLeaves(c, id));
    }
    for (final id in groups) {
      _layer(canvas, 3, id, (c) => _paintFruits(c, id));
    }
  }

  void _layer(
    Canvas canvas,
    int layer,
    int group,
    void Function(Canvas canvas) draw,
  ) {
    final angle = layout.params.wood < 1 ? 0.0 : sway?.call(group) ?? 0.0;
    if (angle != 0) {
      canvas.save();
      _rotate(canvas, layout.twigs[group]!.curve.a, angle);
    }
    final cache = pictures;
    if (cache == null) {
      draw(canvas);
    } else {
      final picture = cache._pictures.putIfAbsent((layer, group), () {
        final recorder = ui.PictureRecorder();
        draw(Canvas(recorder));
        return recorder.endRecording();
      });
      canvas.drawPicture(picture);
    }
    if (angle != 0) canvas.restore();
  }

  static void _rotate(Canvas canvas, Offset pivot, double angle) {
    canvas.translate(pivot.dx, pivot.dy);
    canvas.rotate(angle);
    canvas.translate(-pivot.dx, -pivot.dy);
  }

  double _dim(int? branch) => branch == null ? 0 : dimOf(branch);

  double _highlight(int? branch) => branch == null ? 0 : highlightOf(branch);

  Color _faded(Color color, double dim) => dim < 0.004
      ? color
      : blend(color, palette.background, palette.dimming * dim);

  Tint _tint(TreeTwig twig) {
    final dim = _dim(twig.branch);
    return dim < 0.004 ? noTint : (color) => _faded(color, dim);
  }

  /// Насколько поблёкла ветка у своего основания. Общий сук остаётся ярким,
  /// пока на нём есть хоть одна яркая ветвь.
  double _dimAtBase(TreeTwig twig) => twig.branch != null
      ? dimOf(twig.branch!)
      : (_onShared[twig.id] ?? const []).map(_dimAtBase).fold(1.0, math.min);

  /// Насколько поблёк ствол или общий сук [id] в точке [t]: до выбранной
  /// ветви он яркий, а выше плавно бледнеет вместе с остальными.
  @visibleForTesting
  double dimAlong(int? id, double t) {
    double dim = 1;
    for (final twig in _onShared[id]!) {
      final from = math.min(1.0, twig.forkAt + 0.02);
      final fade = from >= 1
          ? 0.0
          : ((t - from) / math.min(0.16, 1 - from)).clamp(0.0, 1.0);
      dim = math.min(dim, mix(_dimAtBase(twig), 1, fade));
    }
    return dim;
  }

  /// Краска для ствола или общего сука [id] вдоль его оси.
  Paint _sharedWood(int? id, Curve4 axis, Color color) {
    final shared = _onShared[id];
    if (shared == null || shared.every((t) => _dimAtBase(t) < 0.004)) {
      return Paint()..color = color;
    }
    const steps = 24;
    final chord = axis.d - axis.a;
    final colors = <Color>[];
    final stops = <double>[];
    for (int i = 0; i <= steps; i++) {
      final t = i / steps;
      final place = dot(axis.at(t) - axis.a, chord) / chord.distanceSquared;
      colors.add(_faded(color, dimAlong(id, t)));
      stops.add(
        math.max(stops.isEmpty ? 0.0 : stops.last, place.clamp(0.0, 1.0)),
      );
    }
    return Paint()..shader = ui.Gradient.linear(axis.a, axis.d, colors, stops);
  }

  /// Кора у дерева, зелёный стебель у ростка.
  Color _wood(Color bark) =>
      blend(blend(palette.green, palette.bark, 0.25), bark, layout.params.wood);

  void _paintGround(Canvas canvas, double trunk) {
    final p = layout.params;
    final x = TreeLayout.root.dx;
    final y = TreeLayout.root.dy + 3;
    final half =
        mix(58 * TreeLayout.sproutScale, 70 + 42 * p.fullness, p.wood) *
        (trunk * 1.6).clamp(0.0, 1.0);
    TreeShapes.fill(
      canvas,
      Path()
        ..moveTo(x - half, y)
        ..cubicTo(x - half * 0.55, y - 11, x + half * 0.55, y - 11, x + half, y)
        ..cubicTo(x + half * 0.5, y + 7, x - half * 0.5, y + 7, x - half, y)
        ..close(),
      palette.ground,
    );
  }

  /// Бумажное «облако» за листьями одной части кроны.
  void _paintPads(Canvas canvas, int group, int index) {
    // На общем суку растут разные ветви: облако бледнеет вместе с ними.
    final dim = _groups[group]!
        .where((t) => !t.isBough)
        .map((t) => _dim(t.branch))
        .fold(0.0, math.max);
    final twigs = _groups[group]!;
    _paintCloud(canvas, twigs, 1.8, _faded(palette.padShade, dim));
    _paintCloud(canvas, twigs, 0, _faded(palette.pad[index % 2], dim));
  }

  /// Облако выбранной ветви — ещё раз, поверх соседних: у маленькой ветви они
  /// закрыли бы его почти целиком.
  void _paintChosenPads(Canvas canvas, int group, int index) {
    final color = blend(palette.pad[index % 2], palette.green, 0.10);
    // На общем суку одна ветвь может гаснуть, пока загорается другая: у каждой
    // своя прозрачность.
    final byBranch = <int, List<TreeTwig>>{};
    for (final twig in _groups[group]!) {
      if (_highlight(twig.branch) > 0) {
        byBranch.putIfAbsent(twig.branch!, () => []).add(twig);
      }
    }
    for (final MapEntry(key: branch, value: twigs) in byBranch.entries) {
      final alpha = _highlight(branch).clamp(0.0, 1.0);
      final shade = palette.padShade.withValues(alpha: alpha);
      _paintCloud(canvas, twigs, 1.8, shade);
      _paintCloud(canvas, twigs, 0, color.withValues(alpha: alpha));
    }
  }

  void _paintCloud(
    Canvas canvas,
    Iterable<TreeTwig> twigs,
    double shift,
    Color color,
  ) {
    final p = layout.params;
    if (p.wood <= 0.01) return;
    final radius = math.min(p.spacing * 0.86, p.leaf * 1.12) * p.wood;
    final path = Path();
    for (final twig in twigs) {
      if (twig.isBough) continue;
      final state = _states[twig.id]!;
      final open = twig.stage == InviteStage.bud ? 0.6 : state.open;
      final r = radius * state.bud * mix(0.45, 1, open);
      if (r < 1) continue;
      final center = state.grow < 1
          ? twig.curve.at(state.grow) +
                twig.curve.directionAt(state.grow) *
                    (p.leaf * 0.46 * state.open)
          : twig.tip;
      path.addOval(
        Rect.fromCircle(center: center + Offset(0, shift), radius: r),
      );
    }
    TreeShapes.fill(canvas, path, color);
  }

  void _paintLimbs(Canvas canvas, int group) {
    final twigs = stableSorted(
      _groups[group]!,
      (t) => -t.level * 1000 - t.startWidth,
    );
    for (final twig in twigs) {
      final grow = _states[twig.id]!.grow;
      if (grow <= 0.01) continue;
      final light = (twig.isBough && twig.branch == null) || twig.depth.isOdd;
      final bark = light
          ? palette.bark
          : blend(palette.bark, palette.barkShade, 0.35);
      final paint = twig.branch == null
          ? _sharedWood(twig.id, twig.curve, _wood(bark))
          : (Paint()..color = _tint(twig)(_wood(bark)));
      canvas.drawPath(
        TreeShapes.limb(
          twig.curve,
          grow: grow,
          startWidth: twig.startWidth,
          endWidth: twig.endWidth,
        ),
        paint,
      );
      if (twig.forkAt > 0.95) {
        // Ветка продолжает ту, из которой растёт: закрываем стык, чтобы не
        // было щели.
        canvas.drawCircle(twig.curve.a, twig.startWidth / 2, paint);
      }
    }
  }

  void _paintTrunk(Canvas canvas, double grow) {
    final p = layout.params;
    canvas.drawPath(
      TreeShapes.limb(
        layout.trunk,
        grow: grow,
        startWidth: p.trunkWidth,
        endWidth: p.trunkWidth * 0.42,
        flare: 1.05 * p.wood,
        sharp: 1 - ((grow - 0.8) / 0.2).clamp(0.0, 1.0),
      ),
      _sharedWood(null, layout.trunk, _wood(palette.bark)),
    );
  }

  void _paintSeedLeaves(Canvas canvas) {
    final p = layout.params;
    final opened = motion?.seedLeavesAt(ms) ?? 1;
    final base = layout.trunk.at(p.seedLeavesAt);
    for (final (direction, length, delay) in const [
      (Offset(-0.88, -0.42), 46.0, 0.15),
      (Offset(0.90, -0.44), 52.0, 0.0),
    ]) {
      final scale =
          Curves.easeInOutCubic.transform(
            (opened * 1.3 - delay).clamp(0.0, 1.0),
          ) *
          (1 - p.wood);
      if (scale <= 0.02) continue;
      TreeShapes.seedLeaf(
        canvas,
        palette,
        base: base,
        direction: rotated(unit(direction), layout.tilt),
        length: length * TreeLayout.sproutScale * scale,
      );
    }
  }

  void _paintLeaves(Canvas canvas, int group) {
    final p = layout.params;
    for (final twig in _groups[group]!.reversed) {
      if (twig.isBough) continue;
      final state = _states[twig.id]!;
      TreeShapes.budOrLeaf(
        canvas,
        palette,
        base: twig.curve.at(state.grow),
        direction: twig.curve.directionAt(state.grow),
        // Приглашённые напрямую чуть крупнее.
        leafLength: p.leaf * (twig.depth == 1 ? 1.08 : 1),
        budLength: p.bud,
        open: twig.stage == InviteStage.bud ? 0 : state.open,
        scale: state.bud,
        squeeze: state.squeeze,
        tone: twig.id * 7 % 3,
        tint: _tint(twig),
      );
    }
  }

  void _paintFruits(Canvas canvas, int group) {
    for (final twig in _groups[group]!) {
      if (twig.stage != InviteStage.fruit) continue;
      final state = _states[twig.id]!;
      TreeShapes.fruit(
        canvas,
        palette,
        base: twig.curve.at(TreeTwig.fruitAt),
        shift: twig.fruitShift,
        radius: layout.params.fruitRadius,
        scale: state.fruit,
        ripe: state.ripe,
        tint: _tint(twig),
      );
    }
  }

  /// Приближенное дерево плавно уходит в фон, а не обрезается по линейке.
  void _paintSoftEdges(Canvas canvas, double zoom) {
    const depth = 36.0;
    final size = TreeLayout.size;
    final color = palette.background.withValues(
      alpha: ((zoom - 1) * 8).clamp(0.0, 1.0),
    );
    final clear = palette.background.withValues(alpha: 0);
    for (final (rect, begin, end) in [
      (
        Rect.fromLTWH(0, 0, size.width, depth),
        Alignment.topCenter,
        Alignment.bottomCenter,
      ),
      (
        Rect.fromLTWH(0, size.height - depth, size.width, depth),
        Alignment.bottomCenter,
        Alignment.topCenter,
      ),
      (
        Rect.fromLTWH(0, 0, depth, size.height),
        Alignment.centerLeft,
        Alignment.centerRight,
      ),
      (
        Rect.fromLTWH(size.width - depth, 0, depth, size.height),
        Alignment.centerRight,
        Alignment.centerLeft,
      ),
    ]) {
      canvas.drawRect(
        rect,
        Paint()
          ..shader = LinearGradient(
            begin: begin,
            end: end,
            colors: [color, clear],
          ).createShader(rect),
      );
    }
  }

  @override
  bool shouldRepaint(InviteTreePainter oldDelegate) => true;
}
