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

  const StepNoteWidget({super.key, required this.text});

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
          Row(
            children: [
              Icon(
                PlatformIcons.info,
                size: 20,
                color: theme.primaryAccentTextColor,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    AppLocalizations.of(context)!.guideNoteTitle,
                    style: style.body.copyWith(
                      fontWeight: FontWeight.bold,
                      color: theme.primaryAccentTextColor,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ReadingText(text),
        ],
      ),
    );
  }
}
