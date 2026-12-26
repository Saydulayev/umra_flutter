import 'package:flutter/material.dart';
import 'package:umra_flutter/l10n/app_localizations.dart';

import '../../utils/platform_icons.dart';
import 'reading_text.dart';

/// Карточка «Важно знать» с короткими уточнениями к шагу.
///
/// Лежит отдельно от основного текста шага, чтобы уточнения было видно сразу
/// и чтобы их можно было убрать, не трогая сами тексты.
class StepNoteWidget extends StatelessWidget {
  final String text;

  /// Разделы со своими заголовками вместо одного «Важно знать».
  final List<({String title, String text})> sections;

  const StepNoteWidget({super.key, required this.text}) : sections = const [];

  const StepNoteWidget.sections({super.key, required this.sections})
    : text = '';

  @override
  Widget build(BuildContext context) {
    final style = ReadingStyle.of(context);
    final theme = style.theme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.primaryColor.withValues(alpha: theme.isDark ? 0.14 : 0.08),
        borderRadius: BorderRadius.circular(style.metrics.secondaryCardRadius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (sections.isEmpty) ...[
            _title(AppLocalizations.of(context)!.guideNoteTitle, style),
            const SizedBox(height: 10),
            ReadingText(text),
          ],
          for (final (i, section) in sections.indexed) ...[
            if (i > 0) const SizedBox(height: 24),
            _title(section.title, style),
            const SizedBox(height: 10),
            ReadingText(section.text, withDuas: true),
          ],
        ],
      ),
    );
  }

  Widget _title(String title, ReadingStyle style) {
    final color = style.theme.primaryAccentTextColor;
    return Row(
      children: [
        Icon(PlatformIcons.info, size: 20, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              title,
              style: style.body.copyWith(
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
