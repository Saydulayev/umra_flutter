import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../../constants/app_constants.dart';
import '../../models/app_theme.dart';

/// Точки-индикатор страниц внизу экрана поверх прокручиваемого текста.
///
/// Точки лежат в небольшой капсуле — как `UIPageControl` с
/// `backgroundStyle = .prominent`: текст идёт на весь экран, а под точками
/// он отделён подложкой и не мешает их читать. На iOS капсула стеклянная
/// (размытие того, что под ней), на Android — сплошная, как пилюля таб-бара
/// (причина — см. useLiquidGlass). Касания пропускаются к тексту.
///
/// Кладётся в `Stack` как `Positioned(left: 0, right: 0, bottom: 0)`.
class PageDotsIndicator extends StatelessWidget {
  final int count;
  final int currentIndex;
  final AppTheme theme;

  /// Переход на страницу — для скринридера: сами точки касания не ловят.
  final ValueChanged<int> onSelect;

  /// Сколько места снизу (над безопасной зоной) занимает индикатор вместе с
  /// отступом: столько же должен оставлять под последней строкой текст.
  static const double reservedHeight = 56;

  /// Больше точек глаз не считает: длинный ряд показываем окном вокруг
  /// текущей страницы, а точки у края окна — мельче, как в UIPageControl.
  static const int _maxDots = 10;
  static const int _windowSize = 7;

  static const double _capsuleHeight = 24;
  static const BorderRadius _radius = BorderRadius.all(
    Radius.circular(_capsuleHeight / 2),
  );

  const PageDotsIndicator({
    super.key,
    required this.count,
    required this.currentIndex,
    required this.theme,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).viewPadding.bottom;
    final isDark = theme.isDark;

    final visible = count > _maxDots ? _windowSize : count;
    final first = (currentIndex - visible ~/ 2).clamp(0, count - visible);

    final dots = Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(visible, (slot) {
        final i = first + slot;
        final isActive = i == currentIndex;
        final hidesMore =
            (slot == 0 && first > 0) || (slot == visible - 1 && i < count - 1);
        final double size = isActive ? 8 : (hidesMore ? 4 : 6);
        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
          width: size,
          height: size,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isActive
                ? theme.primaryColor
                : theme.textColor.withValues(alpha: 0.35),
          ),
        );
      }),
    );

    // Стекло: фон полупрозрачный, текст под ним размыт. Без стекла фон
    // почти сплошной — иначе строки под капсулой просвечивали бы чётко.
    final Color fill = useLiquidGlass
        ? theme.backgroundColor.withValues(alpha: isDark ? 0.78 : 0.85)
        : (isDark ? const Color(0xFF1E1F21) : Colors.white);

    Widget capsule = Container(
      height: _capsuleHeight,
      // Без alignment: с ним Container растягивается на всю ширину, а
      // капсула должна облегать точки.
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(color: fill, borderRadius: _radius),
      foregroundDecoration: BoxDecoration(
        borderRadius: _radius,
        border: Border.all(
          color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.10),
          width: 0.5,
        ),
      ),
      child: dots,
    );

    if (useLiquidGlass) {
      capsule = ClipRRect(
        borderRadius: _radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: capsule,
        ),
      );
    }

    final hasNext = currentIndex < count - 1;
    final hasPrevious = currentIndex > 0;
    return Semantics(
      container: true,
      value: '${currentIndex + 1}/$count',
      increasedValue: hasNext ? '${currentIndex + 2}/$count' : null,
      decreasedValue: hasPrevious ? '$currentIndex/$count' : null,
      onIncrease: hasNext ? () => onSelect(currentIndex + 1) : null,
      onDecrease: hasPrevious ? () => onSelect(currentIndex - 1) : null,
      child: IgnorePointer(
        child: Padding(
          padding: EdgeInsets.only(bottom: bottomPadding + 12),
          child: Center(
            // Тень — только у сплошной капсулы: под полупрозрачным стеклом
            // она просвечивала бы и делала его серым.
            child: useLiquidGlass
                ? capsule
                : DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: _radius,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(
                            alpha: isDark ? 0.35 : 0.10,
                          ),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: capsule,
                  ),
          ),
        ),
      ),
    );
  }
}
