import 'package:flutter/material.dart';

import '../../models/app_theme.dart';
import '../../theme/app_type.dart';
import '../../utils/platform_icons.dart';
import '../../utils/responsive_metrics.dart';
import '../app_card.dart';

/// Строка сгруппированного списка: значок на подложке, заголовок, стрелка.
class ListRow extends StatelessWidget {
  final AppTheme theme;
  final IconData? icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  /// Важная строка: залитый значок, полужирный заголовок и подпись целиком.
  final bool highlighted;

  const ListRow({
    super.key,
    required this.theme,
    required this.title,
    required this.onTap,
    this.icon,
    this.subtitle,
    this.highlighted = false,
  });

  static const double _hPad = 16;
  static const double _iconBox = 34;
  static const double _iconGap = 14;

  /// Отступ разделителя: он начинается там же, где текст строки.
  static double dividerIndent({required bool hasIcon}) =>
      hasIcon ? _hPad + _iconBox + _iconGap : _hPad;

  @override
  Widget build(BuildContext context) {
    final type = AppType.of(context);
    final icon = this.icon;
    final subtitle = this.subtitle;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 58),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: _hPad,
              vertical: 12,
            ),
            child: Row(
              children: [
                if (icon != null) ...[
                  Container(
                    width: _iconBox,
                    height: _iconBox,
                    decoration: BoxDecoration(
                      color: highlighted
                          ? theme.primaryColor
                          : theme.primaryColor.withValues(
                              alpha: theme.isDark ? 0.18 : 0.10,
                            ),
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Icon(
                      icon,
                      size: 19,
                      color: highlighted
                          ? theme.onPrimaryColor
                          : theme.primaryAccentTextColor,
                    ),
                  ),
                  const SizedBox(width: _iconGap),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: type.callout,
                          fontWeight: highlighted ? FontWeight.w600 : null,
                          height: 1.3,
                          color: theme.textColor,
                        ),
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: 3),
                        Text(
                          subtitle,
                          maxLines: highlighted ? null : 2,
                          overflow: highlighted ? null : TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: type.caption,
                            height: 1.3,
                            color: theme.textColor.withValues(alpha: 0.65),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  PlatformIcons.chevronRight,
                  size: 18,
                  color: theme.textColor.withValues(alpha: 0.30),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Карточка со строками и разделителями между ними.
class ListRowsCard extends StatelessWidget {
  final AppTheme theme;
  final List<Widget> rows;
  final double dividerIndent;

  /// Подложка акцентного цвета — чтобы карточку было видно среди остальных.
  final bool highlighted;

  const ListRowsCard({
    super.key,
    required this.theme,
    required this.rows,
    required this.dividerIndent,
    this.highlighted = false,
  });

  @override
  Widget build(BuildContext context) => AppCard(
    theme: theme,
    cornerRadius: ResponsiveMetrics.of(context).primaryCardRadius,
    shadows: [
      BoxShadow(
        color: theme.cardShadowColor.withValues(
          alpha: theme.isDark ? 0.30 : 0.05,
        ),
        blurRadius: 14,
        offset: const Offset(0, 4),
      ),
    ],
    child: ColoredBox(
      color: highlighted
          ? theme.primaryColor.withValues(alpha: theme.isDark ? 0.18 : 0.10)
          : Colors.transparent,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (int i = 0; i < rows.length; i++) ...[
            if (i > 0)
              Padding(
                padding: EdgeInsetsDirectional.only(start: dividerIndent),
                child: Divider(
                  height: 1,
                  thickness: 0.5,
                  color: theme.borderColor,
                ),
              ),
            rows[i],
          ],
        ],
      ),
    ),
  );
}
