import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../models/app_theme.dart';
import '../providers/font_provider.dart';
import '../providers/theme_provider.dart';
import '../theme/app_type.dart';
import '../utils/platform_icons.dart';

/// Кнопка «Aa»: размер текста и шрифт для чтения.
class CustomToolbar extends StatelessWidget {
  const CustomToolbar({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Provider.of<ThemeProvider>(context).selectedTheme;
    return IconButton(
      tooltip: AppLocalizations.of(context)!.readingTextSize,
      icon: Icon(PlatformIcons.textFormat, color: theme.primaryColor),
      onPressed: () => showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        // Текст за листом виден: размер меняется на глазах.
        barrierColor: Colors.black.withValues(alpha: 0.15),
        builder: (_) => const _ReadingOptionsSheet(),
      ),
    );
  }
}

class _ReadingOptionsSheet extends StatelessWidget {
  const _ReadingOptionsSheet();

  @override
  Widget build(BuildContext context) {
    final fonts = Provider.of<FontProvider>(context);
    final theme = Provider.of<ThemeProvider>(context).selectedTheme;
    final l10n = AppLocalizations.of(context)!;
    final type = AppType.of(context);
    const scales = FontProvider.readingScales;
    final index = scales.indexOf(fonts.readingScale);

    Widget heading(String text) => Semantics(
      header: true,
      child: Text(
        text,
        style: TextStyle(
          fontSize: type.callout,
          fontWeight: FontWeight.w600,
          color: theme.textColor,
        ),
      ),
    );

    Widget letter(double size) => ExcludeSemantics(
      child: Text(
        'A',
        textScaler: TextScaler.noScaling,
        style: TextStyle(
          fontSize: size,
          fontWeight: FontWeight.w600,
          color: theme.textColor.withValues(alpha: 0.7),
        ),
      ),
    );

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            heading(l10n.readingTextSize),
            Row(
              children: [
                letter(15),
                Expanded(
                  child: Slider(
                    value: index.toDouble(),
                    max: (scales.length - 1).toDouble(),
                    divisions: scales.length - 1,
                    activeColor: theme.primaryColor,
                    inactiveColor: theme.primaryColor.withValues(alpha: 0.2),
                    semanticFormatterCallback: (value) =>
                        '${(scales[value.round()] * 100).round()}%',
                    onChanged: (value) =>
                        fonts.setReadingScale(scales[value.round()]),
                  ),
                ),
                letter(26),
              ],
            ),
            if (fonts.canChooseFont) ...[
              const SizedBox(height: 16),
              heading(l10n.font),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final font in fonts.fonts)
                    _FontOption(
                      theme: theme,
                      name: font,
                      style: fonts.previewStyle(font),
                      selected: fonts.selectedFont == font,
                      onTap: () => fonts.setFont(font),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _FontOption extends StatelessWidget {
  final AppTheme theme;
  final String name;
  final TextStyle style;
  final bool selected;
  final VoidCallback onTap;

  const _FontOption({
    required this.theme,
    required this.name,
    required this.style,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => Semantics(
    selected: selected,
    button: true,
    child: Material(
      color: selected
          ? theme.primaryColor.withValues(alpha: theme.isDark ? 0.22 : 0.12)
          : theme.textColor.withValues(alpha: 0.05),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: selected ? theme.primaryColor : Colors.transparent,
          width: 1.5,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Text(
              name,
              style: style.copyWith(
                fontSize: AppType.of(context).callout,
                color: selected
                    ? theme.primaryAccentTextColor
                    : theme.textColor,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
