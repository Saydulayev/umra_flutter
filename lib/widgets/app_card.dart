import 'package:flutter/material.dart';
import '../models/app_theme.dart';

/// Универсальный виджет-карточка: фон поверхности, рамка, тень и скругление.
class AppCard extends StatelessWidget {
  final AppTheme theme;
  final double cornerRadius;
  final double borderWidth;
  final List<BoxShadow> shadows;
  final EdgeInsetsGeometry? margin;
  final Widget child;

  const AppCard({
    super.key,
    required this.theme,
    required this.cornerRadius,
    required this.child,
    this.borderWidth = 1.0,
    this.shadows = const [],
    this.margin,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(cornerRadius);

    final Widget card = Container(
      decoration: BoxDecoration(
        color: theme.lightBackgroundColor,
        borderRadius: radius,
        border: Border.all(color: theme.borderColor, width: borderWidth),
        boxShadow: shadows,
      ),
      child: ClipRRect(borderRadius: radius, child: child),
    );

    if (margin != null) {
      return Padding(padding: margin!, child: card);
    }
    return card;
  }
}
