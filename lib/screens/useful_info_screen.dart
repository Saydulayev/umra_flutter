import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:umra_flutter/l10n/app_localizations.dart';
import '../providers/theme_provider.dart';
import '../models/app_theme.dart';
import '../models/dua_model.dart';
import '../models/useful_info_model.dart';
import '../screens/dua_book_screen.dart';
import '../screens/janaza_prayer_screen.dart';
import '../screens/useful_info_detail_screen.dart'
    show UsefulInfoDetailScreen, SubChapterDetailScreen;
import '../theme/app_type.dart';
import '../utils/guide_texts.dart';
import '../utils/platform_icons.dart';
import '../utils/responsive_metrics.dart';
import '../utils/search_text.dart';
import '../widgets/common/list_row.dart';
import '../widgets/common/search_field.dart';

class UsefulInfoScreen extends StatefulWidget {
  const UsefulInfoScreen({super.key});

  @override
  State<UsefulInfoScreen> createState() => _UsefulInfoScreenState();
}

class _UsefulInfoScreenState extends State<UsefulInfoScreen> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _open(Widget screen) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => screen));

  @override
  Widget build(BuildContext context) {
    final theme = Provider.of<ThemeProvider>(context).selectedTheme;
    final l10n = AppLocalizations.of(context)!;
    final metrics = ResponsiveMetrics.of(context);
    final query = _search.text.trim();

    return Scaffold(
      backgroundColor: theme.backgroundColor,
      appBar: AppBar(
        title: Text(
          l10n.usefulInfoTitle,
          style: TextStyle(fontWeight: FontWeight.w600, color: theme.textColor),
        ),
        backgroundColor: theme.backgroundColor,
        elevation: 0,
        iconTheme: IconThemeData(color: theme.primaryColor),
      ),
      body: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: EdgeInsets.fromLTRB(
          metrics.listScreenHPad,
          8,
          metrics.listScreenHPad,
          MediaQuery.of(context).viewPadding.bottom + 32,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: metrics.contentMaxWidth),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppSearchField(
                  theme: theme,
                  controller: _search,
                  onChanged: (_) => setState(() {}),
                ),
                if (query.isEmpty)
                  ..._buildGroups(theme, l10n)
                else
                  _buildResults(query, theme, l10n),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _groupTitle(String title, AppTheme theme) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 26, 16, 10),
    child: Semantics(
      header: true,
      child: Text(
        title,
        style: TextStyle(
          fontSize: AppType.of(context).section,
          fontWeight: FontWeight.w700,
          color: theme.textColor,
        ),
      ),
    ),
  );

  List<Widget> _buildGroups(AppTheme theme, AppLocalizations l10n) => [
    // Джаназа — первой и отдельной карточкой: в Мекке и Медине её совершают
    // почти после каждого обязательного намаза, и найти её нужно быстро.
    Padding(
      padding: const EdgeInsets.only(top: 16),
      child: ListRowsCard(
        theme: theme,
        highlighted: true,
        dividerIndent: ListRow.dividerIndent(hasIcon: true),
        rows: [
          ListRow(
            theme: theme,
            highlighted: true,
            icon: PlatformIcons.chapter('janaza'),
            title: l10n.janazaPrayerGuide,
            subtitle: l10n.janazaPrayerHint,
            onTap: () => _open(const JanazaPrayerScreen()),
          ),
        ],
      ),
    ),
    for (final group in UsefulInfoChapters.getGroups()) ...[
      _groupTitle(_text(group.titleKey, l10n), theme),
      ListRowsCard(
        theme: theme,
        dividerIndent: ListRow.dividerIndent(hasIcon: true),
        rows: [
          for (final chapter in group.chapters)
            ListRow(
              theme: theme,
              icon: PlatformIcons.chapter(chapter.id),
              title: _text(chapter.titleKey, l10n),
              onTap: () => _open(_chapterScreen(chapter, l10n)),
            ),
        ],
      ),
      // Дуа — сразу после обрядов: их читают в тавафе, са'и и на Арафате.
      if (group.titleKey == 'guideGroupRites') ...[
        _groupTitle(l10n.guideGroupDuas, theme),
        ListRowsCard(
          theme: theme,
          dividerIndent: ListRow.dividerIndent(hasIcon: true),
          rows: [
            for (final category in DuaBookData.usefulCategories)
              ListRow(
                theme: theme,
                icon: PlatformIcons.duaCategory(category.id),
                title: duaText(l10n, category.titleKey),
                onTap: () => _open(DuaCategoryScreen(category: category)),
              ),
          ],
        ),
      ],
    ],
  ];

  Widget _chapterScreen(Chapter chapter, AppLocalizations l10n) =>
      chapter.directContentKey == null
      ? UsefulInfoDetailScreen(chapter: chapter)
      : SubChapterDetailScreen(
          subChapter: SubChapter(
            id: chapter.id,
            titleKey: chapter.titleKey,
            contentKey: chapter.directContentKey!,
          ),
          chapterTitle: _text(chapter.titleKey, l10n),
        );

  /// Поиск по заголовкам и текстам; под заголовком — строка с найденным.
  Widget _buildResults(String query, AppTheme theme, AppLocalizations l10n) {
    final rows = <Widget>[];
    void add(String id, String title, String content, Widget screen) {
      if (!matchesQuery(query, [title, content])) return;
      rows.add(
        ListRow(
          theme: theme,
          icon: PlatformIcons.chapter(id),
          title: title,
          subtitle: _snippet(query, content),
          onTap: () => _open(screen),
        ),
      );
    }

    for (final chapter in UsefulInfoChapters.getChapters()) {
      final title = _text(chapter.titleKey, l10n);
      final direct = chapter.directContentKey;
      if (direct != null) {
        add(
          chapter.id,
          title,
          _text(direct, l10n),
          _chapterScreen(chapter, l10n),
        );
        continue;
      }
      for (final sub in chapter.subChapters) {
        add(
          chapter.id,
          _text(sub.titleKey, l10n),
          _text(sub.contentKey, l10n),
          SubChapterDetailScreen(subChapter: sub, chapterTitle: title),
        );
      }
    }
    add(
      'janaza',
      l10n.janazaPrayerGuide,
      [
        l10n.janazaBasicRules,
        l10n.firstTakbirText,
        l10n.secondTakbirText,
        l10n.thirdTakbirText,
        l10n.fourthTakbirText,
        l10n.taslimText,
      ].join('\n'),
      const JanazaPrayerScreen(),
    );
    for (final (category, i) in findDuas(
      query,
      l10n,
      DuaBookData.usefulCategories,
    )) {
      final dua = category.duas[i];
      // На арабском перевода нет — под названием сам текст дуа.
      final text = l10n.localeName == 'ar'
          ? dua.arabic
          : duaText(l10n, dua.transKey);
      rows.add(
        ListRow(
          theme: theme,
          icon: PlatformIcons.duaCategory(category.id),
          title: duaText(l10n, dua.titleKey),
          subtitle: _snippet(query, text) ?? text.split('\n').first,
          onTap: () =>
              _open(DuaPageScreen(category: category, initialIndex: i)),
        ),
      );
    }

    if (rows.isEmpty) {
      return SearchEmptyState(theme: theme, message: l10n.searchNoResults);
    }
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: ListRowsCard(
        theme: theme,
        dividerIndent: ListRow.dividerIndent(hasIcon: true),
        rows: rows,
      ),
    );
  }

  static String? _snippet(String query, String content) {
    for (final line in content.split('\n')) {
      if (line.trim().isNotEmpty && matchesQuery(query, [line])) {
        return line.trim().replaceFirst(RegExp(r'^(•|\d+\))\s*'), '');
      }
    }
    return null;
  }

  static String _text(String key, AppLocalizations l10n) =>
      guideText(key, l10n) ?? key;
}
