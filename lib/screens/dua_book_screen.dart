import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/dua_model.dart';
import '../models/app_theme.dart';
import '../providers/theme_provider.dart';
import '../l10n/app_localizations.dart';
import '../utils/platform_icons.dart';
import '../widgets/app_card.dart';
import '../widgets/common/banner_chevron.dart';
import '../screens/settings_screen.dart';
import '../utils/responsive_metrics.dart';
import '../theme/app_type.dart';
import '../constants/app_constants.dart';
import '../providers/dua_favorites_provider.dart';
import '../utils/reading_blocks.dart';
import '../utils/search_text.dart';
import '../widgets/common/content_pager.dart';
import '../widgets/common/scrolled_title.dart';
import '../widgets/common/list_row.dart';
import '../widgets/common/reading_text.dart';
import '../widgets/common/search_field.dart';
import '../widgets/common/step_arabic_section.dart';
import '../widgets/common/step_title_widget.dart';
import '../widgets/custom_toolbar.dart';

// ─── Key → localized string helper ──────────────────────────────────────────

String _localized(AppLocalizations l10n, String key) {
  switch (key) {
    // Category labels
    case 'duaCategoryUmrah':
      return l10n.duaCategoryUmrah;
    case 'duaCategoryHajj':
      return l10n.duaCategoryHajj;
    // UI labels
    case 'duaDetailTranslitLabel':
      return l10n.duaDetailTranslitLabel;
    case 'duaDetailTransLabel':
      return l10n.duaDetailTransLabel;
    // Titles
    case 'duaTalbiyah2Title':
      return l10n.duaTalbiyah2Title;
    case 'duaTalbiyah2Translit':
      return l10n.duaTalbiyah2Translit;
    case 'duaTalbiyah2Trans':
      return l10n.duaTalbiyah2Trans;
    case 'duaMasjidEnter2Title':
      return l10n.duaMasjidEnter2Title;
    case 'duaMasjidEnter2Translit':
      return l10n.duaMasjidEnter2Translit;
    case 'duaMasjidEnter2Trans':
      return l10n.duaMasjidEnter2Trans;
    case 'duaSeeKaabaTitle':
      return l10n.duaSeeKaabaTitle;
    case 'duaSeeKaabaTranslit':
      return l10n.duaSeeKaabaTranslit;
    case 'duaSeeKaabaTrans':
      return l10n.duaSeeKaabaTrans;
    case 'duaSacrificeTitle':
      return l10n.duaSacrificeTitle;
    case 'duaSacrificeTranslit':
      return l10n.duaSacrificeTranslit;
    case 'duaSacrificeTrans':
      return l10n.duaSacrificeTrans;
    case 'duaNiyyahUmrahTitle':
      return l10n.duaNiyyahUmrahTitle;
    case 'duaIhramUmrahTitle':
      return l10n.duaIhramUmrahTitle;
    case 'duaTalbiyahTitle':
      return l10n.duaTalbiyahTitle;
    case 'duaMasjidEnterTitle':
      return l10n.duaMasjidEnterTitle;
    case 'duaConditionTitle':
      return l10n.duaConditionTitle;
    case 'duaRabbanaTitle':
      return l10n.duaRabbanaTitle;
    case 'duaMaqamIbrahimTitle':
      return l10n.duaMaqamIbrahimTitle;
    case 'duaSafaAyahTitle':
      return l10n.duaSafaAyahTitle;
    case 'duaNabdauTitle':
      return l10n.duaNabdauTitle;
    case 'duaZikrSafaTitle':
      return l10n.duaZikrSafaTitle;
    case 'duaRabbiIghfirTitle':
      return l10n.duaRabbiIghfirTitle;
    case 'duaMasjidExitTitle':
      return l10n.duaMasjidExitTitle;
    case 'duaNiyyahHajjTitle':
      return l10n.duaNiyyahHajjTitle;
    case 'duaIhramHajjTitle':
      return l10n.duaIhramHajjTitle;
    case 'duaArafatTitle':
      return l10n.duaArafatTitle;
    // Transliterations (new keys)
    case 'duaNiyyahUmrahTranslit':
      return l10n.duaNiyyahUmrahTranslit;
    case 'duaIhramUmrahTranslit':
      return l10n.duaIhramUmrahTranslit;
    case 'duaTalbiyahTranslit':
      return l10n.duaTalbiyahTranslit;
    case 'duaMasjidEnterTranslit':
      return l10n.duaMasjidEnterTranslit;
    case 'duaConditionTranslit':
      return l10n.duaConditionTranslit;
    case 'duaRabbanaTranslit':
      return l10n.duaRabbanaTranslit;
    case 'duaMaqamIbrahimTranslit':
      return l10n.duaMaqamIbrahimTranslit;
    case 'duaSafaAyahTranslit':
      return l10n.duaSafaAyahTranslit;
    case 'duaNabdauTranslit':
      return l10n.duaNabdauTranslit;
    case 'duaZikrSafaTranslit':
      return l10n.duaZikrSafaTranslit;
    case 'duaRabbiIghfirTranslit':
      return l10n.duaRabbiIghfirTranslit;
    case 'duaMasjidExitTranslit':
      return l10n.duaMasjidExitTranslit;
    // Translations (new keys)
    case 'duaNiyyahUmrahTrans':
      return l10n.duaNiyyahUmrahTrans;
    case 'duaIhramUmrahTrans':
      return l10n.duaIhramUmrahTrans;
    case 'duaTalbiyahTrans':
      return l10n.duaTalbiyahTrans;
    case 'duaMasjidEnterTrans':
      return l10n.duaMasjidEnterTrans;
    case 'duaConditionTrans':
      return l10n.duaConditionTrans;
    case 'duaRabbanaTrans':
      return l10n.duaRabbanaTrans;
    case 'duaMaqamIbrahimTrans':
      return l10n.duaMaqamIbrahimTrans;
    case 'duaSafaAyahTrans':
      return l10n.duaSafaAyahTrans;
    case 'duaNabdauTrans':
      return l10n.duaNabdauTrans;
    case 'duaZikrSafaTrans':
      return l10n.duaZikrSafaTrans;
    case 'duaRabbiIghfirTrans':
      return l10n.duaRabbiIghfirTrans;
    case 'duaMasjidExitTrans':
      return l10n.duaMasjidExitTrans;
    case 'duaNiyyahHajjTrans':
      return l10n.duaNiyyahHajjTrans;
    // Reused Hajj keys
    case 'hajj_step1_ihram_transliteration':
      return l10n.hajj_step1_ihram_transliteration;
    case 'hajj_step1_ihram_dua_transliteration':
      return l10n.hajj_step1_ihram_dua_transliteration;
    case 'hajj_step1_ihram_dua_translation':
      return l10n.hajj_step1_ihram_dua_translation;
    case 'hajj_step1_talbiyah_transliteration':
      return l10n.hajj_step1_talbiyah_transliteration;
    case 'hajj_step1_talbiyah_translation':
      return l10n.hajj_step1_talbiyah_translation;
    case 'hajj_step2_dua_transliteration':
      return l10n.hajj_step2_dua_transliteration;
    case 'hajj_step2_dua_translation':
      return l10n.hajj_step2_dua_translation;
    case 'duaCategoryQuranSunnah':
      return l10n.duaCategoryQuranSunnah;
    case 'duaCategoryTravel':
      return l10n.duaCategoryTravel;
    case 'duaPebbleTitle':
      return l10n.duaPebbleTitle;
    case 'duaPebbleTranslit':
      return l10n.duaPebbleTranslit;
    case 'duaPebbleTrans':
      return l10n.duaPebbleTrans;
    case 'duaIbrahimTitle':
      return l10n.duaIbrahimTitle;
    case 'duaIbrahimTranslit':
      return l10n.duaIbrahimTranslit;
    case 'duaIbrahimTrans':
      return l10n.duaIbrahimTrans;
    case 'duaHeartsTitle':
      return l10n.duaHeartsTitle;
    case 'duaHeartsTranslit':
      return l10n.duaHeartsTranslit;
    case 'duaHeartsTrans':
      return l10n.duaHeartsTrans;
    case 'duaAdamTitle':
      return l10n.duaAdamTitle;
    case 'duaAdamTranslit':
      return l10n.duaAdamTranslit;
    case 'duaAdamTrans':
      return l10n.duaAdamTrans;
    case 'duaBurdenTitle':
      return l10n.duaBurdenTitle;
    case 'duaBurdenTranslit':
      return l10n.duaBurdenTranslit;
    case 'duaBurdenTrans':
      return l10n.duaBurdenTrans;
    case 'duaYunusTitle':
      return l10n.duaYunusTitle;
    case 'duaYunusTranslit':
      return l10n.duaYunusTranslit;
    case 'duaYunusTrans':
      return l10n.duaYunusTrans;
    case 'duaPrayerFamilyTitle':
      return l10n.duaPrayerFamilyTitle;
    case 'duaPrayerFamilyTranslit':
      return l10n.duaPrayerFamilyTranslit;
    case 'duaPrayerFamilyTrans':
      return l10n.duaPrayerFamilyTrans;
    case 'duaParentsTitle':
      return l10n.duaParentsTitle;
    case 'duaParentsTranslit':
      return l10n.duaParentsTranslit;
    case 'duaParentsTrans':
      return l10n.duaParentsTrans;
    case 'duaFamilyTitle':
      return l10n.duaFamilyTitle;
    case 'duaFamilyTranslit':
      return l10n.duaFamilyTranslit;
    case 'duaFamilyTrans':
      return l10n.duaFamilyTrans;
    case 'duaBelieversTitle':
      return l10n.duaBelieversTitle;
    case 'duaBelieversTranslit':
      return l10n.duaBelieversTranslit;
    case 'duaBelieversTrans':
      return l10n.duaBelieversTrans;
    case 'duaSayyidTitle':
      return l10n.duaSayyidTitle;
    case 'duaSayyidTranslit':
      return l10n.duaSayyidTranslit;
    case 'duaSayyidTrans':
      return l10n.duaSayyidTrans;
    case 'duaAbuBakrTitle':
      return l10n.duaAbuBakrTitle;
    case 'duaAbuBakrTranslit':
      return l10n.duaAbuBakrTranslit;
    case 'duaAbuBakrTrans':
      return l10n.duaAbuBakrTrans;
    case 'duaReligionTitle':
      return l10n.duaReligionTitle;
    case 'duaReligionTranslit':
      return l10n.duaReligionTranslit;
    case 'duaReligionTrans':
      return l10n.duaReligionTrans;
    case 'duaGuidanceTitle':
      return l10n.duaGuidanceTitle;
    case 'duaGuidanceTranslit':
      return l10n.duaGuidanceTranslit;
    case 'duaGuidanceTrans':
      return l10n.duaGuidanceTrans;
    case 'duaMercyTitle':
      return l10n.duaMercyTitle;
    case 'duaMercyTranslit':
      return l10n.duaMercyTranslit;
    case 'duaMercyTrans':
      return l10n.duaMercyTrans;
    case 'duaMuqallibTitle':
      return l10n.duaMuqallibTitle;
    case 'duaMuqallibTranslit':
      return l10n.duaMuqallibTranslit;
    case 'duaMuqallibTrans':
      return l10n.duaMuqallibTrans;
    case 'duaWorryTitle':
      return l10n.duaWorryTitle;
    case 'duaWorryTranslit':
      return l10n.duaWorryTranslit;
    case 'duaWorryTrans':
      return l10n.duaWorryTrans;
    case 'duaBlessingLossTitle':
      return l10n.duaBlessingLossTitle;
    case 'duaBlessingLossTranslit':
      return l10n.duaBlessingLossTranslit;
    case 'duaBlessingLossTrans':
      return l10n.duaBlessingLossTrans;
    case 'duaAfuwwTitle':
      return l10n.duaAfuwwTitle;
    case 'duaAfuwwTranslit':
      return l10n.duaAfuwwTranslit;
    case 'duaAfuwwTrans':
      return l10n.duaAfuwwTrans;
    case 'duaTasbihTitle':
      return l10n.duaTasbihTitle;
    case 'duaTasbihTranslit':
      return l10n.duaTasbihTranslit;
    case 'duaTasbihTrans':
      return l10n.duaTasbihTrans;
    case 'duaLeavingHomeTitle':
      return l10n.duaLeavingHomeTitle;
    case 'duaLeavingHomeTranslit':
      return l10n.duaLeavingHomeTranslit;
    case 'duaLeavingHomeTrans':
      return l10n.duaLeavingHomeTrans;
    case 'duaFarewellResidentTitle':
      return l10n.duaFarewellResidentTitle;
    case 'duaFarewellResidentTranslit':
      return l10n.duaFarewellResidentTranslit;
    case 'duaFarewellResidentTrans':
      return l10n.duaFarewellResidentTrans;
    case 'duaFarewellTravelerTitle':
      return l10n.duaFarewellTravelerTitle;
    case 'duaFarewellTravelerTranslit':
      return l10n.duaFarewellTravelerTranslit;
    case 'duaFarewellTravelerTrans':
      return l10n.duaFarewellTravelerTrans;
    case 'duaTravelTitle':
      return l10n.duaTravelTitle;
    case 'duaTravelTranslit':
      return l10n.duaTravelTranslit;
    case 'duaFavorites':
      return l10n.duaFavorites;
    case 'duaTravelTrans':
      return l10n.duaTravelTrans;
    case 'duaLodgingTitle':
      return l10n.duaLodgingTitle;
    case 'duaLodgingTranslit':
      return l10n.duaLodgingTranslit;
    case 'duaLodgingTrans':
      return l10n.duaLodgingTrans;
    case 'duaGravesTitle':
      return l10n.duaGravesTitle;
    case 'duaGravesTranslit':
      return l10n.duaGravesTranslit;
    case 'duaGravesTrans':
      return l10n.duaGravesTrans;
    case 'duaReturnTitle':
      return l10n.duaReturnTitle;
    case 'duaReturnTranslit':
      return l10n.duaReturnTranslit;
    case 'duaReturnTrans':
      return l10n.duaReturnTrans;
    case 'duaNoteIhram':
      return l10n.duaNoteIhram;
    case 'duaNoteSeeKaaba':
      return l10n.duaNoteSeeKaaba;
    case 'duaNoteRabbiIghfir':
      return l10n.duaNoteRabbiIghfir;
    case 'duaNoteCondition':
      return l10n.duaNoteCondition;
    case 'duaNoteSafaAyah':
      return l10n.duaNoteSafaAyah;
    case 'duaNoteArafat':
      return l10n.duaNoteArafat;
    case 'duaNoteSacrifice':
      return l10n.duaNoteSacrifice;
    case 'duaNoteIbrahim':
      return l10n.duaNoteIbrahim;
    case 'duaNoteYunus':
      return l10n.duaNoteYunus;
    case 'duaNoteSayyid':
      return l10n.duaNoteSayyid;
    case 'duaNoteAfuww':
      return l10n.duaNoteAfuww;
    case 'duaNoteTasbih':
      return l10n.duaNoteTasbih;
    case 'duaNoteLeavingHome':
      return l10n.duaNoteLeavingHome;
    case 'duaNoteFarewellResident':
      return l10n.duaNoteFarewellResident;
    case 'duaNoteFarewellTraveler':
      return l10n.duaNoteFarewellTraveler;
    case 'duaNoteTravel':
      return l10n.duaNoteTravel;
    case 'duaNoteLodging':
      return l10n.duaNoteLodging;
    case 'duaNoteReturn':
      return l10n.duaNoteReturn;
    default:
      return key;
  }
}

/// Название категории или текст дуа по ключу перевода.
String duaText(AppLocalizations l10n, String key) => _localized(l10n, key);

/// Дуа, подходящие под запрос: по названию, переводу, транслитерации и
/// арабскому тексту без огласовок. Возвращает категорию и номер дуа в ней.
List<(DuaCategory, int)> findDuas(
  String query,
  AppLocalizations l10n,
  List<DuaCategory> categories,
) => [
  for (final category in categories)
    for (final (i, dua) in category.duas.indexed)
      if (matchesQuery(query, [
        _localized(l10n, dua.titleKey),
        _localized(l10n, dua.transKey),
        _localized(l10n, dua.translitKey),
        dua.arabic,
      ]))
        (category, i),
];

/// «Коран 2:201 · аль-Бухари 1549» и, если есть, пояснение с новой строки.
String? _sourceText(AppLocalizations l10n, Dua dua) {
  String collection(DuaCollection c) => switch (c) {
    DuaCollection.quran => l10n.duaSrcQuran,
    DuaCollection.bukhari => l10n.duaSrcBukhari,
    DuaCollection.muslim => l10n.duaSrcMuslim,
    DuaCollection.abuDawud => l10n.duaSrcAbuDawud,
    DuaCollection.tirmidhi => l10n.duaSrcTirmidhi,
    DuaCollection.nasai => l10n.duaSrcNasai,
    DuaCollection.ibnMajah => l10n.duaSrcIbnMajah,
  };
  final note = dua.noteKey;
  final lines = [
    if (dua.sources.isNotEmpty)
      dua.sources
          .map((s) => '${collection(s.collection)} ${s.reference}')
          .join(' · '),
    if (note != null) _localized(l10n, note),
  ];
  return lines.isEmpty ? null : lines.join('\n');
}

// ─── DuaBookScreen (category list) ──────────────────────────────────────────

class DuaBookScreen extends StatefulWidget {
  /// Когда экран используется как вкладка нижнего таб-бара (а не открыт через
  /// Navigator.push), скрываем кнопку «назад» и резервируем место под
  /// плавающий бар.
  final bool embedded;

  const DuaBookScreen({super.key, this.embedded = false});

  @override
  State<DuaBookScreen> createState() => _DuaBookScreenState();
}

class _DuaBookScreenState extends State<DuaBookScreen> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Widget _buildResults(String query, AppTheme theme, AppLocalizations l10n) {
    final rows = <Widget>[
      for (final (category, i) in findDuas(query, l10n, DuaBookData.categories))
        _DuaRow(
          dua: category.duas[i],
          theme: theme,
          l10n: l10n,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  DuaPageScreen(category: category, initialIndex: i),
            ),
          ),
        ),
    ];
    if (rows.isEmpty) {
      return SearchEmptyState(theme: theme, message: l10n.searchNoResults);
    }
    return ListRowsCard(theme: theme, dividerIndent: 20, rows: rows);
  }

  @override
  Widget build(BuildContext context) {
    final embedded = widget.embedded;
    final favorites = Provider.of<DuaFavoritesProvider>(context).duas;
    final query = _search.text.trim();
    final theme = Provider.of<ThemeProvider>(context).selectedTheme;
    final l10n = AppLocalizations.of(context)!;
    final dividerColor = theme.textColor.withValues(alpha: 0.10);

    final List<Widget> rows = [];
    final categories = DuaBookData.categories;
    for (int i = 0; i < categories.length; i++) {
      final cat = categories[i];
      rows.add(
        _CategoryRow(
          category: cat,
          theme: theme,
          l10n: l10n,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => DuaCategoryScreen(category: cat)),
          ),
        ),
      );
      if (i < categories.length - 1) {
        rows.add(
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Divider(height: 1, thickness: 0.5, color: dividerColor),
          ),
        );
      }
    }

    return Scaffold(
      backgroundColor: theme.backgroundColor,
      appBar: AppBar(
        backgroundColor: theme.backgroundColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        // В режиме вкладки (embedded) заголовок не в AppBar по центру, а крупным
        // текстом слева в теле — как на вкладках «Умра» и «Хадж». В режиме push
        // (открытие через Navigator) остаётся обычный заголовок AppBar.
        title: embedded
            ? ScrolledTitle(text: l10n.duaBookNavTitle, theme: theme)
            : Text(
                l10n.duaBookNavTitle,
                style: TextStyle(
                  color: theme.textColor,
                  fontWeight: FontWeight.w600,
                  fontSize: AppType.of(context).callout,
                ),
              ),
        automaticallyImplyLeading: !embedded,
        leading: embedded
            ? null
            : IconButton(
                icon: Icon(PlatformIcons.arrowBack, color: theme.primaryColor),
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                onPressed: () => Navigator.pop(context),
              ),
        // Во вкладке — шестерёнка настроек справа вверху, как у «Умра»/«Хадж».
        actions: embedded
            ? [
                IconButton(
                  icon: Icon(PlatformIcons.settings, color: theme.textColor),
                  tooltip: l10n.settingsString,
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const SettingsScreen()),
                  ),
                ),
                const SizedBox(width: 4),
              ]
            : null,
      ),
      body: Builder(
        builder: (context) {
          final metrics = ResponsiveMetrics.of(context);
          final bottomPadding = MediaQuery.of(context).viewPadding.bottom;
          return SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            // Горизонтальный отступ задаёт margin самой карточки (как в
            // _GroupedCard у «Умра»/«Хадж»), а НЕ padding скролл-вью. Иначе на
            // планшете карточка тянулась во всю ширину блока 680 без полей и
            // выбивалась из ряда. Сверху во вкладке отступа нет — его задаёт
            // поле заголовка.
            padding: EdgeInsets.only(
              top: embedded ? 0 : 8,
              bottom:
                  bottomPadding + (embedded ? kBottomTabBarReservedSpace : 32),
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: metrics.contentMaxWidth),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Крупный заголовок слева — тот же padding (20,4,20,24),
                    // что у «Умра»/«Хадж». Только во встроенном режиме (вкладке),
                    // где у AppBar нет заголовка.
                    if (embedded)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
                        child: Text(
                          l10n.duaBookNavTitle,
                          style: TextStyle(
                            fontSize: metrics.largeTitleFontSize,
                            fontWeight: FontWeight.bold,
                            letterSpacing: -0.5,
                            color: theme.textColor,
                          ),
                        ),
                      ),
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        metrics.listScreenHPad,
                        0,
                        metrics.listScreenHPad,
                        16,
                      ),
                      child: AppSearchField(
                        theme: theme,
                        controller: _search,
                        onChanged: (_) => setState(() {}),
                      ),
                    ),
                    if (query.isNotEmpty)
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: metrics.listScreenHPad,
                        ),
                        child: _buildResults(query, theme, l10n),
                      )
                    else ...[
                      if (favorites.isNotEmpty)
                        Padding(
                          padding: EdgeInsets.fromLTRB(
                            metrics.listScreenHPad,
                            0,
                            metrics.listScreenHPad,
                            16,
                          ),
                          child: ListRowsCard(
                            theme: theme,
                            dividerIndent: 0,
                            rows: [
                              ListRow(
                                theme: theme,
                                icon: PlatformIcons.heartFill,
                                title:
                                    '${l10n.duaFavorites} · ${favorites.length}',
                                onTap: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const DuaFavoritesScreen(),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      AppCard(
                        theme: theme,
                        cornerRadius: metrics.primaryCardRadius,
                        // Горизонтальные поля карточки — как у _GroupedCard
                        // в «Умра»/«Хадж».
                        margin: EdgeInsets.symmetric(
                          horizontal: metrics.listScreenHPad,
                        ),
                        shadows: [
                          BoxShadow(
                            color: theme.cardShadowColor,
                            blurRadius: 18,
                            offset: const Offset(0, 8),
                          ),
                        ],
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: rows,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _CategoryRow extends StatelessWidget {
  final DuaCategory category;
  final AppTheme theme;
  final AppLocalizations l10n;
  final VoidCallback onTap;

  const _CategoryRow({
    required this.category,
    required this.theme,
    required this.l10n,
    required this.onTap,
  });

  static const _bannerTextShadows = [
    Shadow(color: Color(0x8C000000), blurRadius: 4, offset: Offset(0, 1)),
  ];

  @override
  Widget build(BuildContext context) {
    final metrics = ResponsiveMetrics.of(context);
    final showIllustrations = context.select<ThemeProvider, bool>(
      (p) => p.showsIllustrations,
    );
    final banner = showIllustrations ? category.bannerAsset : null;
    if (banner != null) return _buildBanner(context, metrics, banner);

    final badgeSize = metrics.duaBadgeSize;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Row(
            children: [
              Container(
                width: badgeSize,
                height: badgeSize,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: theme.primaryColor.withValues(
                    alpha: theme.isDark ? 0.18 : 0.10,
                  ),
                ),
                child: Icon(
                  PlatformIcons.duaCategory(category.id),
                  size: badgeSize * 0.52,
                  color: theme.primaryAccentTextColor,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  _localized(l10n, category.titleKey),
                  style: TextStyle(
                    fontSize: metrics.stepItemFontSize,
                    fontWeight: FontWeight.w600,
                    color: theme.textColor,
                  ),
                ),
              ),
              Text(
                '${category.duas.length}',
                style: TextStyle(
                  fontSize: AppType.of(context).caption,
                  fontWeight: FontWeight.w600,
                  color: theme.textColor.withValues(alpha: 0.40),
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                PlatformIcons.chevronRight,
                color: theme.textColor.withValues(alpha: 0.25),
                size: 18,
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Строка категории с иллюстрацией — как строки шагов на главном экране:
  /// картинка во всю строку, затемнение слева, белый текст, без кружка.
  Widget _buildBanner(
    BuildContext context,
    ResponsiveMetrics metrics,
    String banner,
  ) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final content = Padding(
      padding: EdgeInsets.symmetric(
        horizontal: metrics.homeRowHorizontalPadding,
        vertical: metrics.homeRowVerticalPadding + 16,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              _localized(l10n, category.titleKey),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: metrics.stepItemFontSize,
                fontWeight: FontWeight.w600,
                color: Colors.white,
                shadows: _bannerTextShadows,
              ),
            ),
          ),
          BannerChevron(
            count: category.duas.length,
            countStyle: TextStyle(fontSize: AppType.of(context).caption),
          ),
        ],
      ),
    );

    return Material(
      color: Colors.transparent,
      child: Ink(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage(banner),
            fit: BoxFit.cover,
            alignment: Alignment.centerRight,
            matchTextDirection: true,
          ),
        ),
        child: Ink(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: isRtl ? Alignment.centerRight : Alignment.centerLeft,
              end: isRtl ? Alignment.centerLeft : Alignment.centerRight,
              colors: [
                Colors.black.withValues(alpha: 0.55),
                Colors.black.withValues(alpha: 0.30),
                Colors.transparent,
              ],
              stops: const [0.0, 0.5, 0.8],
            ),
          ),
          child: InkWell(
            onTap: onTap,
            // Высота не меньше ширина/4.4 — как у строк шагов, чтобы на iPad
            // иллюстрация не обрезалась сверху и снизу.
            child: LayoutBuilder(
              builder: (context, constraints) => ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxWidth / 4.4,
                ),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  widthFactor: 1,
                  child: content,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─── DuaCategoryScreen (list of duas) ────────────────────────────────────────

class DuaCategoryScreen extends StatelessWidget {
  final DuaCategory category;

  const DuaCategoryScreen({super.key, required this.category});

  @override
  Widget build(BuildContext context) {
    final theme = Provider.of<ThemeProvider>(context).selectedTheme;
    final l10n = AppLocalizations.of(context)!;
    final dividerColor = theme.textColor.withValues(alpha: 0.10);

    final List<Widget> rows = [];
    final duas = category.duas;
    for (int i = 0; i < duas.length; i++) {
      final dua = duas[i];
      rows.add(
        _DuaRow(
          dua: dua,
          theme: theme,
          l10n: l10n,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  DuaPageScreen(category: category, initialIndex: i),
            ),
          ),
        ),
      );
      if (i < duas.length - 1) {
        rows.add(
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Divider(height: 1, thickness: 0.5, color: dividerColor),
          ),
        );
      }
    }

    return Scaffold(
      backgroundColor: theme.backgroundColor,
      appBar: AppBar(
        backgroundColor: theme.backgroundColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text(
          _localized(l10n, category.titleKey),
          style: TextStyle(
            color: theme.textColor,
            fontWeight: FontWeight.w600,
            fontSize: AppType.of(context).callout,
          ),
        ),
        leading: IconButton(
          icon: Icon(PlatformIcons.arrowBack, color: theme.primaryColor),
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Builder(
        builder: (context) {
          final metrics = ResponsiveMetrics.of(context);
          final bottomPadding = MediaQuery.of(context).viewPadding.bottom;
          return SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              metrics.listScreenHPad,
              8,
              metrics.listScreenHPad,
              bottomPadding + 32,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: metrics.contentMaxWidth),
                child: AppCard(
                  theme: theme,
                  cornerRadius: metrics.primaryCardRadius,
                  shadows: [
                    BoxShadow(
                      color: theme.cardShadowColor,
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                  child: Column(mainAxisSize: MainAxisSize.min, children: rows),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Избранные дуа. Список обновляется, если дуа убрали со страницы дуа.
class DuaFavoritesScreen extends StatelessWidget {
  const DuaFavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) => DuaCategoryScreen(
    category: DuaCategory(
      id: 'favorites',
      titleKey: 'duaFavorites',
      duas: Provider.of<DuaFavoritesProvider>(context).duas,
    ),
  );
}

class _DuaRow extends StatelessWidget {
  final Dua dua;
  final AppTheme theme;
  final AppLocalizations l10n;
  final VoidCallback onTap;

  const _DuaRow({
    required this.dua,
    required this.theme,
    required this.l10n,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final metrics = ResponsiveMetrics.of(context);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _localized(l10n, dua.titleKey),
                      style: TextStyle(
                        fontSize: AppType.of(context).callout,
                        height: 1.3,
                        fontWeight: FontWeight.w600,
                        color: theme.textColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      dua.arabic.split('\n').first,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textDirection: TextDirection.rtl,
                      locale: const Locale('ar'),
                      style: TextStyle(
                        fontFamily: 'KFGQPCUthmanTahaNaskh',
                        fontSize: metrics.duaArabicPreviewFontSize,
                        color: theme.primaryAccentTextColor,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
              if (Provider.of<DuaFavoritesProvider>(
                context,
              ).contains(dua.id)) ...[
                const SizedBox(width: 8),
                Icon(
                  PlatformIcons.heartFill,
                  size: 16,
                  color: theme.primaryAccentTextColor,
                  semanticLabel: l10n.duaFavorites,
                ),
              ],
              const SizedBox(width: 8),
              Icon(
                PlatformIcons.chevronRight,
                color: theme.textColor.withValues(alpha: 0.30),
                size: 18,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── DuaPageScreen (horizontal paging) ───────────────────────────────────────

class DuaPageScreen extends StatelessWidget {
  final DuaCategory category;
  final int initialIndex;

  const DuaPageScreen({
    super.key,
    required this.category,
    required this.initialIndex,
  });

  /// Дуа целиком для буфера обмена: название, арабский текст,
  /// транслитерация, перевод и источник.
  static String _plainText(Dua dua, AppLocalizations l10n) {
    final isArabic = l10n.localeName == 'ar';
    final hasTranslit = !isArabic && l10n.localeName != 'ur';
    return [
      _localized(l10n, dua.titleKey),
      dua.arabic,
      if (hasTranslit) _localized(l10n, dua.translitKey),
      if (!isArabic) _localized(l10n, dua.transKey),
      ?_sourceText(l10n, dua),
    ].map((part) => part.trim()).where((part) => part.isNotEmpty).join('\n\n');
  }

  Future<void> _copy(BuildContext context, Dua dua) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(ClipboardData(text: _plainText(dua, l10n)));
    HapticFeedback.selectionClick();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(l10n.duaCopied),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Provider.of<ThemeProvider>(context).selectedTheme;
    final favorites = Provider.of<DuaFavoritesProvider>(context);
    final l10n = AppLocalizations.of(context)!;
    final duas = category.duas;

    return ContentPager(
      itemCount: duas.length,
      initialIndex: initialIndex,
      titleOf: (i) => _localized(l10n, duas[i].titleKey),
      // Название дуа стоит крупно на странице; в панели рядом с тремя
      // кнопками оно бы обрезалось.
      barTitle: _localized(l10n, category.titleKey),
      eyebrowOf: (i) => '${i + 1}/${duas.length}',
      actionsOf: (i) {
        final dua = duas[i];
        final isFavorite = favorites.contains(dua.id);
        return [
          IconButton(
            tooltip: isFavorite ? l10n.duaFavoriteRemove : l10n.duaFavoriteAdd,
            icon: Icon(
              isFavorite ? PlatformIcons.heartFill : PlatformIcons.heart,
              color: theme.primaryColor,
            ),
            onPressed: () {
              HapticFeedback.selectionClick();
              favorites.toggle(dua.id);
            },
          ),
          IconButton(
            tooltip: l10n.feedbackDialogCopy,
            icon: Icon(PlatformIcons.copy, color: theme.primaryColor, size: 21),
            onPressed: () => _copy(context, dua),
          ),
          const CustomToolbar(),
        ];
      },
      contentBuilder: (_, i) => _DuaSinglePage(dua: duas[i]),
    );
  }
}

// ─── Single dua page content ──────────────────────────────────────────────────

class _DuaSinglePage extends StatelessWidget {
  final Dua dua;

  const _DuaSinglePage({required this.dua});

  @override
  Widget build(BuildContext context) {
    final theme = Provider.of<ThemeProvider>(context).selectedTheme;
    final l10n = AppLocalizations.of(context)!;
    final style = ReadingStyle.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final showTranslation = locale != 'ar';
    // Урду читается арабской графикой — транслитерация латиницей не нужна,
    // но перевод показываем.
    final showTransliteration = showTranslation && locale != 'ur';
    final source = _sourceText(l10n, dua);

    final sections = [
      if (showTransliteration)
        (
          _localized(l10n, 'duaDetailTranslitLabel'),
          _localized(l10n, dua.translitKey),
          style.transliteration,
        ),
      if (showTranslation)
        (
          _localized(l10n, 'duaDetailTransLabel'),
          _localized(l10n, dua.transKey),
          style.body,
        ),
      if (source != null) (l10n.duaDetailSourceLabel, source, style.footnote),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        StepTitleWidget(text: _localized(l10n, dua.titleKey)),
        const SizedBox(height: 16),
        StepArabicSection(arabicText: dua.arabic, audioFileName: dua.audioFile),
        if (sections.isNotEmpty) ...[
          const SizedBox(height: 16),
          // Одна карточка на всё: перевод читается вслед за транслитерацией.
          AppCard(
            theme: theme,
            cornerRadius: ResponsiveMetrics.of(context).secondaryCardRadius,
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (int i = 0; i < sections.length; i++) ...[
                    if (i > 0) ...[
                      const SizedBox(height: 16),
                      Divider(
                        height: 1,
                        thickness: 0.5,
                        color: theme.borderColor,
                      ),
                      const SizedBox(height: 16),
                    ],
                    Text(
                      sections[i].$1,
                      style: TextStyle(
                        fontSize: AppType.of(context).scaled(13),
                        fontWeight: FontWeight.w600,
                        color: theme.primaryAccentTextColor,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      bindTypography(sections[i].$2.trim()),
                      style: sections[i].$3,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}
