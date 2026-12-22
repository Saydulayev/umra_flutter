import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:umra_flutter/l10n/app_localizations.dart';
import '../providers/theme_provider.dart';
import '../models/app_theme.dart';
import '../models/useful_info_model.dart';
import '../utils/guide_texts.dart';
import '../utils/responsive_metrics.dart';
import '../widgets/common/list_row.dart';
import '../widgets/common/reading_text.dart';
import '../widgets/custom_toolbar.dart';

/// Глава из нескольких разделов: список разделов.
class UsefulInfoDetailScreen extends StatelessWidget {
  final Chapter chapter;

  const UsefulInfoDetailScreen({super.key, required this.chapter});

  @override
  Widget build(BuildContext context) {
    final theme = Provider.of<ThemeProvider>(context).selectedTheme;
    final l10n = AppLocalizations.of(context)!;
    final title = guideText(chapter.titleKey, l10n) ?? chapter.titleKey;

    return _InfoScaffold(
      theme: theme,
      title: title,
      child: ListRowsCard(
        theme: theme,
        dividerIndent: ListRow.dividerIndent(hasIcon: false),
        rows: [
          for (final sub in chapter.subChapters)
            ListRow(
              theme: theme,
              title: guideText(sub.titleKey, l10n) ?? sub.titleKey,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => SubChapterDetailScreen(
                    subChapter: sub,
                    chapterTitle: title,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Текст одного раздела.
class SubChapterDetailScreen extends StatelessWidget {
  final SubChapter subChapter;
  final String chapterTitle;

  const SubChapterDetailScreen({
    super.key,
    required this.subChapter,
    required this.chapterTitle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Provider.of<ThemeProvider>(context).selectedTheme;
    final l10n = AppLocalizations.of(context)!;

    return _InfoScaffold(
      theme: theme,
      title: guideText(subChapter.titleKey, l10n) ?? subChapter.titleKey,
      actions: const [CustomToolbar()],
      // Текст можно выделить и скопировать.
      child: SelectionArea(
        child: ReadingText(
          guideText(subChapter.contentKey, l10n) ?? subChapter.contentKey,
        ),
      ),
    );
  }
}

class _InfoScaffold extends StatelessWidget {
  final AppTheme theme;
  final String title;
  final List<Widget> actions;
  final Widget child;

  const _InfoScaffold({
    required this.theme,
    required this.title,
    required this.child,
    this.actions = const [],
  });

  @override
  Widget build(BuildContext context) {
    final metrics = ResponsiveMetrics.of(context);
    return Scaffold(
      backgroundColor: theme.backgroundColor,
      appBar: AppBar(
        title: Text(
          title,
          style: TextStyle(fontWeight: FontWeight.w600, color: theme.textColor),
        ),
        backgroundColor: theme.backgroundColor,
        elevation: 0,
        iconTheme: IconThemeData(color: theme.primaryColor),
        actions: actions,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          metrics.listScreenHPad,
          12,
          metrics.listScreenHPad,
          MediaQuery.of(context).viewPadding.bottom + 32,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: metrics.contentMaxWidth),
            child: SizedBox(width: double.infinity, child: child),
          ),
        ),
      ),
    );
  }
}
