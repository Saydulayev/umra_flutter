import 'dart:math' as math;
import 'dart:ui';

/// Общая геометрия дерева приглашений: векторы, кривые и случайные числа.

Offset unit(Offset v) {
  final length = v.distance;
  return length < 1e-9 ? const Offset(0, -1) : v / length;
}

double dot(Offset a, Offset b) => a.dx * b.dx + a.dy * b.dy;

/// Поворачивает [v] на [angle] радиан.
Offset rotated(Offset v, double angle) {
  final c = math.cos(angle);
  final s = math.sin(angle);
  return Offset(v.dx * c - v.dy * s, v.dx * s + v.dy * c);
}

double mix(double a, double b, double t) => a + (b - a) * t;

Offset mixOffset(Offset a, Offset b, double t) =>
    Offset(mix(a.dx, b.dx, t), mix(a.dy, b.dy, t));

Offset centroid(List<Offset> points) {
  double x = 0;
  double y = 0;
  for (final p in points) {
    x += p.dx;
    y += p.dy;
  }
  return Offset(x / points.length, y / points.length);
}

/// Кубическая кривая Безье: ось ветки или ствола.
class Curve4 {
  final Offset a, b, c, d;

  const Curve4(this.a, this.b, this.c, this.d);

  Offset at(double t) {
    final u = 1 - t;
    final ka = u * u * u,
        kb = 3 * u * u * t,
        kc = 3 * u * t * t,
        kd = t * t * t;
    return Offset(
      a.dx * ka + b.dx * kb + c.dx * kc + d.dx * kd,
      a.dy * ka + b.dy * kb + c.dy * kc + d.dy * kd,
    );
  }

  Offset directionAt(double t) {
    final u = 1 - t;
    return unit((b - a) * (u * u) + (c - b) * (2 * u * t) + (d - c) * (t * t));
  }

  Curve4 shifted(Offset by) => Curve4(a + by, b + by, c + by, d + by);

  /// Кривая, повёрнутая вокруг [pivot] на [angle] радиан.
  Curve4 turned(Offset pivot, double angle) {
    Offset turn(Offset p) => pivot + rotated(p - pivot, angle);
    return Curve4(turn(a), turn(b), turn(c), turn(d));
  }

  /// Начало кривой длиной [t] от целой.
  Curve4 cut(double t) {
    final ab = mixOffset(a, b, t);
    final bc = mixOffset(b, c, t);
    final cd = mixOffset(c, d, t);
    final abc = mixOffset(ab, bc, t);
    final bcd = mixOffset(bc, cd, t);
    return Curve4(a, ab, abc, mixOffset(abc, bcd, t));
  }

  /// Ближайшее к [q] место кривой и расстояние до него.
  (double, double) nearest(Offset q) {
    double best = 0;
    double bestDistance = double.infinity;
    for (int i = 0; i <= 24; i++) {
      final distance = (at(i / 24) - q).distance;
      if (distance < bestDistance) {
        bestDistance = distance;
        best = i / 24;
      }
    }
    return (best, bestDistance);
  }

  static Curve4 lerp(Curve4 x, Curve4 y, double t) => Curve4(
    mixOffset(x.a, y.a, t),
    mixOffset(x.b, y.b, t),
    mixOffset(x.c, y.c, t),
    mixOffset(x.d, y.d, t),
  );
}

/// Генератор случайных чисел mulberry32. Свой, а не [math.Random], чтобы
/// раскладка была одинаковой на всех платформах и версиях Dart.
class TreeRandom {
  static const int _mask = 0xFFFFFFFF;
  int _state;

  TreeRandom(int seed) : _state = seed & _mask;

  double next() {
    _state = (_state + 0x6D2B79F5) & _mask;
    int t = _state;
    t = ((t ^ (t >> 15)) * (t | 1)) & _mask;
    t ^= (t + (((t ^ (t >> 7)) * (t | 61)) & _mask)) & _mask;
    return (t ^ (t >> 14)) / 4294967296;
  }

  int below(int count) => (next() * count).floor();
}

/// Сортировка, которая не меняет порядок равных. Обычная `List.sort` этого не
/// обещает, а от порядка зависит вид дерева.
List<T> stableSorted<T>(Iterable<T> items, double Function(T) key) {
  final keyed = [for (final (i, item) in items.indexed) (key(item), i, item)];
  keyed.sort((x, y) {
    final byKey = x.$1.compareTo(y.$1);
    return byKey != 0 ? byKey : x.$2.compareTo(y.$2);
  });
  return [for (final k in keyed) k.$3];
}
