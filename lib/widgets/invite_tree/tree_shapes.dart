import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/animation.dart' show Curves;

import '../../models/app_theme.dart';
import 'tree_geometry.dart';

/// Цвета «бумажного» дерева. Значки под деревом берут их отсюда же.
class InviteTreePalette {
  final Color background;
  final Color green;

  /// Насколько бледнеют ветви, когда выбрана другая.
  final double dimming;

  /// Три тона листвы: крона не выглядит одним пятном. Смысла не несут.
  final List<Color> leaf;
  final Color leafShade;
  final Color bud;
  final Color budShade;
  final Color sepal;

  /// Контур почек и плодов. Нужен на светлом фоне, где им не хватает
  /// контраста; в тёмной теме его нет.
  final Color? budEdge;
  final Color? fruitEdge;
  final Color fruit;
  final Color fruitShade;
  final Color fruitLight;
  final Color bark;
  final Color barkShade;
  final List<Color> pad;
  final Color padShade;
  final Color ground;
  final double _seedLeafFade;

  const InviteTreePalette._({
    required this.background,
    required this.green,
    required this.dimming,
    required this.leaf,
    required this.leafShade,
    required this.bud,
    required this.budShade,
    required this.sepal,
    required this.budEdge,
    required this.fruitEdge,
    required this.fruit,
    required this.fruitShade,
    required this.fruitLight,
    required this.bark,
    required this.barkShade,
    required this.pad,
    required this.padShade,
    required this.ground,
    required double seedLeafFade,
  }) : _seedLeafFade = seedLeafFade;

  Color get seedLeaf => blend(green, background, _seedLeafFade);

  static InviteTreePalette of(AppTheme theme) => theme.isDark ? _dark : _light;

  static const _light = InviteTreePalette._(
    background: Color(0xFFF7F7F7),
    green: Color(0xFF098055),
    dimming: 0.80,
    leaf: [Color(0xFF098055), Color(0xFF1F9468), Color(0xFF0B6F4B)],
    leafShade: Color(0xFF075C3E),
    bud: Color(0xFFA9D6A0),
    budShade: Color(0xFF86C088),
    sepal: Color(0xFF098055),
    budEdge: Color(0xFF098055),
    fruitEdge: Color(0xFF86671A),
    fruit: Color(0xFFCFAF5A),
    fruitShade: Color(0xFFA88732),
    fruitLight: Color(0xFFEBD79E),
    bark: Color(0xFF8A6B4B),
    barkShade: Color(0xFF735739),
    pad: [Color(0xFFE0EEE6), Color(0xFFD3E7DC)],
    padShade: Color(0xFFC3DCCE),
    ground: Color(0xFFE4E9E2),
    seedLeafFade: 0.30,
  );

  static const _dark = InviteTreePalette._(
    background: Color(0xFF101010),
    green: Color(0xFF34D399),
    dimming: 0.70,
    leaf: [Color(0xFF34D399), Color(0xFF2BBF89), Color(0xFF4ADBA7)],
    leafShade: Color(0xFF1E9A6C),
    bud: Color(0xFFCFEFB8),
    budShade: Color(0xFFA5D694),
    sepal: Color(0xFF2BBF89),
    budEdge: null,
    fruitEdge: null,
    fruit: Color(0xFFE6C878),
    fruitShade: Color(0xFFB8964A),
    fruitLight: Color(0xFFFBEBC0),
    bark: Color(0xFFB0926E),
    barkShade: Color(0xFF8E7354),
    pad: [Color(0xFF17261F), Color(0xFF1C3027)],
    padShade: Color(0xFF0B1410),
    ground: Color(0xFF1B211D),
    seedLeafFade: 0.42,
  );
}

Color blend(Color a, Color b, double t) => Color.lerp(a, b, t.clamp(0.0, 1.0))!;

/// Меняет цвет фигуры: так бледнеют ветви, которые сейчас не выбраны.
typedef Tint = Color Function(Color);

Color noTint(Color color) => color;

/// Фигуры дерева: почка, лист, плод, ветка. Одинаковые на дереве и в значках.
abstract final class TreeShapes {
  static void fill(Canvas canvas, Path path, Color color) =>
      canvas.drawPath(path, Paint()..color = color);

  static void stroke(Canvas canvas, Path path, Color color, double width) =>
      canvas.drawPath(
        path,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = width
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );

  /// Почка ([open] = 0), лист ([open] = 1) и всё, что между ними.
  static void budOrLeaf(
    Canvas canvas,
    InviteTreePalette palette, {
    required Offset base,
    required Offset direction,
    required double leafLength,
    required double budLength,
    required double open,
    double scale = 1,
    double squeeze = 0,
    int tone = 0,
    Tint tint = noTint,
  }) {
    if (scale <= 0.01) return;
    final length =
        mix(budLength, leafLength, Curves.easeOutCubic.transform(open)) * scale;
    // Половинки раскрываются по очереди.
    final first = (open * 1.25).clamp(0.0, 1.0);
    final second = (open * 1.25 - 0.25).clamp(0.0, 1.0);
    final across = Offset(-direction.dy, direction.dx);
    Offset at(double u, double v) => base + direction * u + across * v;
    // Светлая половина всегда сверху.
    final upper = direction.dx >= 0 ? -1.0 : 1.0;

    Path half(double side, double opened, {bool closed = true}) {
      final k = Curves.easeOutBack.transform(opened);
      final narrow = 1 - squeeze * 0.35;
      final path = Path()..moveTo(base.dx, base.dy);
      final c1 = at(
        mix(0.02, 0.20, k) * length,
        mix(0.40, 0.33, k) * narrow * length * side,
      );
      final c2 = at(
        mix(0.62, 0.66, k) * length,
        mix(0.34, 0.33, k) * narrow * length * side,
      );
      final end = at(length, 0);
      path.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, end.dx, end.dy);
      if (closed) path.close();
      return path;
    }

    fill(
      canvas,
      half(-upper, second),
      tint(
        blend(
          palette.budShade,
          blend(palette.leaf[tone], palette.leafShade, 0.62),
          second * 1.2,
        ),
      ),
    );
    fill(
      canvas,
      half(upper, first),
      tint(blend(palette.bud, palette.leaf[tone], first * 1.2)),
    );
    final edge = palette.budEdge;
    if (edge != null && open < 0.6) {
      final width = math.max(0.9, budLength * 0.05) * (1 - open / 0.6);
      stroke(canvas, half(-upper, second, closed: false), tint(edge), width);
      stroke(canvas, half(upper, first, closed: false), tint(edge), width);
    }

    // Чашелистики обнимают почку и исчезают, когда лист раскрылся.
    final sepals = 1 - (open * 1.6).clamp(0.0, 1.0);
    if (sepals <= 0) return;
    final k = budLength * scale * mix(0.55, 1, sepals);
    final spread = mix(1.25, 1, sepals);
    for (final side in const [-1.0, 1.0]) {
      final start = at(-0.03 * k, 0);
      final a = at(0, 0.38 * k * side * spread);
      final b = at(0.30 * k, 0.40 * k * side * spread);
      final c = at(0.60 * k * mix(0.5, 1, sepals), 0.24 * k * side * spread);
      final d = at(0.40 * k, 0.16 * k * side);
      final e = at(0.30 * k, 0.06 * k * side);
      final f = at(0.24 * k, 0);
      fill(
        canvas,
        Path()
          ..moveTo(start.dx, start.dy)
          ..cubicTo(a.dx, a.dy, b.dx, b.dy, c.dx, c.dy)
          ..cubicTo(d.dx, d.dy, e.dx, e.dy, f.dx, f.dy)
          ..close(),
        tint(
          side == upper
              ? palette.sepal
              : blend(palette.sepal, palette.leafShade, 0.5),
        ),
      );
    }
  }

  /// Середина плода, который висит под точкой [base]. [shift] отводит его в
  /// сторону; измеряется в радиусах.
  static Offset fruitCenter(Offset base, double radius, double shift) =>
      base + Offset(shift * radius, radius * 1.55);

  /// Плод на короткой ножке: висит под точкой [base].
  static void fruit(
    Canvas canvas,
    InviteTreePalette palette, {
    required Offset base,
    required double radius,
    double shift = 0,
    double scale = 1,
    double ripe = 1,
    Tint tint = noTint,
  }) {
    if (scale <= 0.02) return;
    final r = radius * scale;
    // Пока плод мал, он держится ближе к ветке.
    final center = base + Offset(shift * r, radius * 0.55 + r);
    final x = center.dx;
    final y = center.dy;
    stroke(
      canvas,
      Path()
        ..moveTo(base.dx, base.dy)
        ..quadraticBezierTo(x, base.dy, x, y - r * 0.9),
      tint(palette.bark),
      math.max(0.9, radius * 0.2),
    );
    final color = blend(palette.bud, palette.fruit, ripe);
    final shade = tint(blend(palette.budShade, palette.fruitShade, ripe));
    if (radius > 3) {
      fill(
        canvas,
        Path()..addPolygon([
          Offset(x - r * 0.42, y + r * 0.80),
          Offset(x - r * 0.46, y + r * 1.42),
          Offset(x - r * 0.16, y + r * 1.18),
          Offset(x, y + r * 1.5),
          Offset(x + r * 0.16, y + r * 1.18),
          Offset(x + r * 0.46, y + r * 1.42),
          Offset(x + r * 0.42, y + r * 0.80),
        ], true),
        shade,
      );
    }
    final disc = Path()..addOval(Rect.fromCircle(center: center, radius: r));
    fill(canvas, disc, tint(color));
    final k = 0.5523 * r;
    fill(
      canvas,
      Path()
        ..moveTo(x, y - r)
        ..cubicTo(x + k, y - r, x + r, y - k, x + r, y)
        ..cubicTo(x + r, y + k, x + k, y + r, x, y + r)
        ..cubicTo(
          x + r * 0.55,
          y + r * 0.45,
          x + r * 0.55,
          y - r * 0.45,
          x,
          y - r,
        )
        ..close(),
      shade,
    );
    final edge = palette.fruitEdge;
    if (edge != null) {
      stroke(
        canvas,
        disc,
        tint(blend(palette.budEdge!, edge, ripe)),
        math.max(0.8, r * 0.11),
      );
    }
    if (radius > 4.5) {
      canvas.drawCircle(
        center - Offset(r * 0.38, r * 0.36),
        r * 0.17,
        Paint()..color = tint(blend(color, palette.fruitLight, ripe)),
      );
    }
  }

  /// Семядоля ростка: круглая, чтобы не путать с листом-человеком.
  static void seedLeaf(
    Canvas canvas,
    InviteTreePalette palette, {
    required Offset base,
    required Offset direction,
    required double length,
  }) {
    final across = Offset(-direction.dy, direction.dx);
    final upper = direction.dx >= 0 ? -1.0 : 1.0;
    Path half(double side) {
      Offset at(double u, double v) =>
          base + direction * (u * length) + across * (v * length * side);
      final a = at(0.10, 0.40);
      final b = at(0.98, 0.52);
      final end = at(1, 0);
      return Path()
        ..moveTo(base.dx, base.dy)
        ..cubicTo(a.dx, a.dy, b.dx, b.dy, end.dx, end.dy)
        ..close();
    }

    final color = palette.seedLeaf;
    fill(canvas, half(-upper), blend(color, palette.leafShade, 0.22));
    fill(canvas, half(upper), color);
  }

  /// Ветка, которая сужается к концу. [grow] — какая её часть уже выросла,
  /// [flare] — расширение у корня, [sharp] — заострение растущего конца.
  static Path limb(
    Curve4 axis, {
    required double grow,
    required double startWidth,
    required double endWidth,
    double flare = 0,
    double sharp = 0,
  }) {
    // Тонким веточкам хватает меньшего числа точек.
    final steps = startWidth < 2.5 ? 6 : 12;
    final left = <Offset>[];
    final right = <Offset>[];
    for (int i = 0; i <= steps; i++) {
      final t = grow * i / steps;
      final p = axis.at(t);
      final d = axis.directionAt(t);
      final half =
          mix(startWidth, endWidth, t) /
          2 *
          (1 + flare * math.exp(-t * 16)) *
          (1 - sharp * 0.92 * (i / steps) * (i / steps));
      final side = Offset(-d.dy, d.dx) * half;
      left.add(p + side);
      right.add(p - side);
    }
    final path = Path()..moveTo(left.first.dx, left.first.dy);
    _smooth(path, left);
    final back = right.reversed.toList();
    path.lineTo(back.first.dx, back.first.dy);
    _smooth(path, back);
    return path..close();
  }

  static void _smooth(Path path, List<Offset> points) {
    for (int i = 1; i < points.length; i++) {
      final p0 = points[math.max(0, i - 2)];
      final p1 = points[i - 1];
      final p2 = points[i];
      final p3 = points[math.min(points.length - 1, i + 1)];
      final a = p1 + (p2 - p0) / 6;
      final b = p2 - (p3 - p1) / 6;
      path.cubicTo(a.dx, a.dy, b.dx, b.dy, p2.dx, p2.dy);
    }
  }
}
