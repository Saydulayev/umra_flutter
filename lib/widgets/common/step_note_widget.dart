import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:umra_flutter/l10n/app_localizations.dart';
import '../../providers/font_provider.dart';
import '../../providers/theme_provider.dart';
import '../../utils/platform_icons.dart';
import '../../utils/responsive_metrics.dart';

/// Карточка «Важно знать» с короткими уточнениями к шагу.
///
/// Лежит отдельно от основного текста шага, чтобы уточнения было видно сразу
/// и чтобы их можно было убрать, не трогая сами тексты.
class StepNoteWidget extends StatelessWidget {
  final String text;

  const StepNoteWidget({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    final fontProvider = Provider.of<FontProvider>(context);
    final theme = Provider.of<ThemeProvider>(context).selectedTheme;
    final metrics = ResponsiveMetrics.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.primaryColor.withValues(alpha: theme.isDark ? 0.14 : 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.primaryColor.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                PlatformIcons.info,
                size: 20,
                color: theme.primaryAccentTextColor,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  AppLocalizations.of(context)!.guideNoteTitle,
                  style: fontProvider.getTextStyle(
                    fontSize: metrics.bodyFontSize,
                    fontWeight: FontWeight.bold,
                    color: theme.primaryAccentTextColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            text,
            style: fontProvider.getTextStyle(
              fontSize: metrics.bodyFontSize,
              color: theme.textColor,
            ),
          ),
        ],
      ),
    );
  }
}
