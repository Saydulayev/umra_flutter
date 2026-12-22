import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/font_provider.dart';
import '../providers/theme_provider.dart';
import '../utils/responsive_metrics.dart';
import '../widgets/app_card.dart';

class ArabicTextWidget extends StatelessWidget {
  final String text;
  final bool addHorizontalPadding;

  /// Что стоит в карточке под текстом: плеер.
  final Widget? footer;

  const ArabicTextWidget({
    super.key,
    required this.text,
    this.addHorizontalPadding = true,
    this.footer,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Provider.of<ThemeProvider>(context).selectedTheme;
    final metrics = ResponsiveMetrics.of(context);
    final scale = Provider.of<FontProvider>(context).readingScale;
    final footer = this.footer;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: addHorizontalPadding ? 16 : 0),
      child: SizedBox(
        width: double.infinity,
        child: AppCard(
          theme: theme,
          cornerRadius: metrics.arabicCardRadius,
          shadows: [
            BoxShadow(
              color: theme.cardShadowColor,
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
          child: Padding(
            padding: EdgeInsets.all(metrics.arabicContentPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  text,
                  textAlign: TextAlign.center,
                  textDirection: TextDirection.rtl,
                  locale: const Locale('ar'),
                  style: TextStyle(
                    fontFamily: 'KFGQPCUthmanTahaNaskh',
                    fontFamilyFallback: const [
                      'Scheherazade New',
                      'Amiri',
                      'Arial',
                    ],
                    fontSize: metrics.arabicFontSize * scale,
                    color: theme.textColor,
                    height: 1.7,
                    letterSpacing: 0,
                  ),
                ),
                if (footer != null) ...[
                  const SizedBox(height: 12),
                  Divider(height: 1, thickness: 0.5, color: theme.borderColor),
                  const SizedBox(height: 12),
                  footer,
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
