import 'dart:async';

import 'package:app_settings/app_settings.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:provider/provider.dart';
import 'package:umra_flutter/l10n/app_localizations.dart';
import '../providers/theme_provider.dart';
import '../utils/platform_icons.dart';
import '../widgets/common/banner_chevron.dart';
import '../providers/user_preferences_provider.dart';
import '../providers/notification_preferences_provider.dart';
import '../services/notification_service.dart';
import '../services/invite_service.dart';
import '../services/play_invitation.dart';
import '../services/prayer_time_service.dart';
import '../services/tree_switch.dart';
import '../services/app_usage_tracker.dart';
import '../models/step_model.dart';
import '../models/app_theme.dart';
import '../screens/step_detail_screen.dart';
import '../screens/hajj_step_detail_screen.dart';
import '../screens/useful_info_screen.dart';
import '../screens/settings_screen.dart';
import '../screens/invite_tree_screen.dart';
import '../screens/prayer_time_screen.dart';
import '../screens/dua_book_screen.dart';
import '../utils/app_logger.dart';
import '../utils/responsive_metrics.dart';
import '../theme/app_type.dart';
import '../widgets/app_card.dart';
import '../widgets/common/confirm_dialog.dart';
import '../widgets/common/scrolled_title.dart';
import '../constants/app_constants.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  bool _isCheckingReview = false;
  bool _isOfferingNotifications = false;
  int _selectedTab = 0;

  /// Показывать ли «Моё дерево», см. [TreeSwitch].
  bool _hasTree = false;
  DateTime? _treeCheckedAt;

  /// У каждой вкладки своя прокрутка: общий контроллер маршрута двигал бы все
  /// четыре списка сразу.
  final _tabScrolls = List.generate(4, (_) => ScrollController());

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Залитая Кааба впервые нужна при нажатии на вкладку: загружаем заранее,
    // чтобы на её месте не мелькнула пустота.
    const kaabaFill = SvgAssetLoader(_kaabaFill);
    svg.cache.putIfAbsent(
      kaabaFill.cacheKey(null),
      () => kaabaFill.loadBytes(null),
    );
    // Одноразовая проверка при открытии экрана с небольшой задержкой,
    // чтобы не блокировать первый рендер.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Перепланируем уведомления при запуске: гарантирует актуальный язык
      // и пересчёт под сегодняшние времена намаза (на случай суточного сдвига).
      _refreshPrayerNotifications();
      if (TreeSwitch.isReleased) unawaited(PlayInvitation().remember());
      unawaited(_checkTree());
      unawaited(_erasePastBuds());
      _offerNotificationPermission();
      Future.delayed(const Duration(seconds: 2), _checkAndShowReviewDialog);
    });
  }

  /// Показывает или прячет дерево: сразу по прошлому ответу выключателя, затем
  /// по новому. Возвращаются в приложение часто, спрашивать чаще раза в час
  /// незачем.
  Future<void> _checkTree() async {
    if (!TreeSwitch.isReleased) return;
    final now = DateTime.now();
    final checkedAt = _treeCheckedAt;
    if (checkedAt != null &&
        now.difference(checkedAt).abs() < const Duration(hours: 1)) {
      return;
    }
    _treeCheckedAt = now;
    final treeSwitch = TreeSwitch();
    for (final answer in [treeSwitch.isOn, treeSwitch.refresh]) {
      final isOn = await answer();
      if (!mounted) return;
      if (isOn != _hasTree) setState(() => _hasTree = isOn);
    }
  }

  /// Стирает с сервера записи тех, кто давно открыл ссылку пользователя и не
  /// скачал приложение. Здесь, а не на экране дерева: его могут не открывать,
  /// а срок действует и тогда, когда дерево выключено.
  Future<void> _erasePastBuds() async {
    if (!TreeSwitch.isReleased) return;
    try {
      await InviteService(server: InviteServer.current).erasePastBuds();
    } on Exception catch (error) {
      AppLogger.e('Записи с вышедшим сроком не стёрты', error);
    }
  }

  /// Перепланирует уведомления о намазе с актуальными языком, городом и
  /// настройками. Если уведомления выключены — scheduleAll просто ничего не
  /// ставит. Вызывается при запуске и возврате приложения из фона.
  void _refreshPrayerNotifications() {
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    if (l10n == null) return;
    final notifPrefs = context.read<NotificationPreferencesProvider>();
    // Если флаги ещё не загружены — НЕ трогаем: иначе scheduleAll увидит
    // false/false и сотрёт уже запланированные уведомления. Перепланируем
    // позже (при следующем возврате приложения).
    if (!notifPrefs.isLoaded) return;
    notifPrefs.rescheduleForCity(
      prayerCityFromString(context.read<UserPreferencesProvider>().prayerCity),
      PrayerNotificationTexts.of(l10n),
    );
  }

  /// По версию 4.4.5 включительно приложение на iPhone не спрашивало
  /// разрешение: напоминания включались, но не приходили. Предлагает его таким
  /// людям один раз.
  Future<void> _offerNotificationPermission() async {
    if (defaultTargetPlatform != TargetPlatform.iOS) return;
    final notifPrefs = context.read<NotificationPreferencesProvider>();
    if (!await notifPrefs.shouldOfferPermission()) return;
    final canAsk = await NotificationService.canAskPermission();
    if (!mounted || context.read<UserPreferencesProvider>().isShowingDialog) {
      return;
    }
    final l10n = AppLocalizations.of(context)!;
    _isOfferingNotifications = true;
    try {
      await notifPrefs.markPermissionOffered();
      if (!mounted) return;
      final isAccepted = await showConfirmDialog(
        context,
        title: l10n.notificationsOfferTitle,
        message: l10n.notificationsOfferBody,
        actionLabel: canAsk ? l10n.notificationsAllow : l10n.qiblaOpenSettings,
        cancelLabel: l10n.notificationsLater,
        isDestructive: false,
      );
      if (!isAccepted) return;
      if (canAsk) {
        await NotificationService.requestPermission();
        _refreshPrayerNotifications();
      } else {
        await AppSettings.openAppSettings(type: AppSettingsType.notification);
      }
    } finally {
      _isOfferingNotifications = false;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    for (final scroll in _tabScrolls) {
      scroll.dispose();
    }
    super.dispose();
  }

  /// Повторное нажатие на открытую вкладку возвращает её список к началу.
  void _onTabSelected(int index) {
    if (index != _selectedTab) {
      setState(() => _selectedTab = index);
      return;
    }
    final scroll = _tabScrolls[index];
    if (!scroll.hasClients) return;
    if (MediaQuery.of(context).disableAnimations) {
      scroll.jumpTo(0);
      return;
    }
    scroll.animateTo(
      0,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    // Проверяем при возвращении из фона — подходящий нейтральный момент.
    if (state == AppLifecycleState.resumed) {
      AppUsageTracker().resumeTracking();
      _refreshPrayerNotifications();
      _checkAndShowReviewDialog();
      unawaited(_checkTree());
      unawaited(_erasePastBuds());
    } else if (state == AppLifecycleState.paused) {
      // Уходим в фон — фиксируем время сессии и глушим 30-сек таймер,
      // чтобы не писать в SharedPreferences и не накручивать время в фоне.
      AppUsageTracker().stopTracking();
    }
  }

  Future<void> _checkAndShowReviewDialog() async {
    if (!mounted || _isCheckingReview || _isOfferingNotifications) return;
    final prefsProvider = Provider.of<UserPreferencesProvider>(
      context,
      listen: false,
    );
    if (prefsProvider.isShowingDialog || prefsProvider.hasRatedApp) return;

    _isCheckingReview = true;
    try {
      await prefsProvider.checkAndShowReviewIfNeeded();
      if (prefsProvider.hasShownReviewDialog &&
          !prefsProvider.hasRatedApp &&
          !prefsProvider.isShowingDialog) {
        await Future.delayed(const Duration(milliseconds: 500));
        if (mounted && !prefsProvider.isShowingDialog) {
          await prefsProvider.showReviewDialog(context);
        }
      }
    } finally {
      _isCheckingReview = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Provider.of<ThemeProvider>(context).selectedTheme;
    final l10n = AppLocalizations.of(context)!;

    // Каждая вкладка — самостоятельный экран со своим Scaffold/AppBar
    // (как в Instagram: состояние каждой вкладки сохраняется).
    final screens = <Widget>[
      _StepsScaffold(
        theme: theme,
        title: l10n.umra,
        hasTree: _hasTree,
        body: _UmraTabBody(theme: theme, l10n: l10n),
      ),
      _StepsScaffold(
        theme: theme,
        title: l10n.hajj,
        hasTree: _hasTree,
        body: _HajjTabBody(theme: theme, l10n: l10n),
      ),
      const DuaBookScreen(embedded: true),
      const PrayerTimeScreen(embedded: true),
    ];
    final tabs = IndexedStack(
      index: _selectedTab,
      children: [
        for (int i = 0; i < screens.length; i++)
          PrimaryScrollController(
            controller: _tabScrolls[i],
            child: screens[i],
          ),
      ],
    );

    // Android: та же плавающая пилюля поверх контента, что и GlassScaffold на
    // iOS, но без шейдеров (причина — см. useLiquidGlass). Контент вкладок
    // резервирует снизу kBottomTabBarReservedSpace, как и на iOS.
    if (!useLiquidGlass) {
      return Scaffold(
        backgroundColor: theme.backgroundColor,
        body: Stack(
          children: [
            Positioned.fill(child: tabs),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              // SafeArea поднимает пилюлю над системной навигацией Android.
              child: SafeArea(
                top: false,
                child: _PillTabBar(
                  theme: theme,
                  selectedIndex: _selectedTab,
                  l10n: l10n,
                  onTap: _onTabSelected,
                ),
              ),
            ),
          ],
        ),
      );
    }

    // GlassScaffold (iOS 26): сам выставляет z-order бара над контентом,
    // изоляцию бэкдропа (GlassIsolationScope → premium-качество для бара),
    // edge-fade у краёв и content-aware brightness (иконки бара адаптируют
    // цвет под контент, который скроллится под ним). Раньше это собиралось
    // вручную через Scaffold + Stack + Positioned.
    return GlassScaffold(
      backgroundColor: theme.backgroundColor,
      extendBody: true,
      // Нижний edge-fade выключен: его fallback-градиент берёт цвет из
      // CupertinoTheme.scaffoldBackgroundColor (системный светло-серый), а не
      // из theme.backgroundColor, из-за чего внизу появлялась светлая полоса.
      // GlassScaffold не даёт задать цвет фейда, поэтому просто отключаем его —
      // фон остаётся однородным. (Верхний и так off: appBar не задан.)
      bottomEdgeFade: false,
      // content-aware brightness НЕ используем: фон плоский (theme.backgroundColor,
      // без обоев), пользы ноль, а scope пересэмплит яркость только после
      // layout-события — из-за чего при смене темы цвет иконок бара «залипал»
      // до первого касания/скролла. Цвет иконок ведём явно по теме (см. ниже).
      body: tabs,
      bottomBar: _BottomTabBar(
        selectedIndex: _selectedTab,
        l10n: l10n,
        onTap: _onTabSelected,
      ),
    );
  }
}

// ─── Steps tab shell (Umra / Hajj) — AppBar with tree and settings ───────────

class _StepsScaffold extends StatelessWidget {
  final AppTheme theme;
  final String title;
  final bool hasTree;
  final Widget body;

  const _StepsScaffold({
    required this.theme,
    required this.title,
    required this.hasTree,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: theme.backgroundColor,
      appBar: AppBar(
        backgroundColor: theme.backgroundColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        automaticallyImplyLeading: false,
        leading: !hasTree
            ? null
            : IconButton(
                icon: PlatformIcons.tree(color: theme.textColor),
                tooltip: l10n.inviteTreeTitle,
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const InviteTreeScreen()),
                ),
              ),
        title: ScrolledTitle(text: title, theme: theme),
        actions: [
          IconButton(
            icon: Icon(PlatformIcons.settings, color: theme.textColor),
            tooltip: l10n.settingsString,
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: body,
    );
  }
}

// ─── Umra Tab ────────────────────────────────────────────────────────────────

class _UmraTabBody extends StatelessWidget {
  final AppTheme theme;
  final AppLocalizations l10n;

  const _UmraTabBody({required this.theme, required this.l10n});

  List<UmraStep> get _numberedSteps =>
      UmraSteps.allSteps.where((s) => s.id != 'useful').toList();

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).viewPadding.bottom;
    final metrics = ResponsiveMetrics.of(context);
    final showIllustrations = context.select<ThemeProvider, bool>(
      (p) => p.showsIllustrations,
    );

    return SingleChildScrollView(
      padding: EdgeInsets.only(
        bottom: bottomPadding + kBottomTabBarReservedSpace,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: metrics.contentMaxWidth),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Large title
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                child: Text(
                  l10n.umra,
                  style: TextStyle(
                    fontSize: metrics.largeTitleFontSize,
                    fontWeight: FontWeight.bold,
                    letterSpacing: -0.5,
                    color: theme.textColor,
                  ),
                ),
              ),

              // Steps grouped card
              _GroupedCard(
                theme: theme,
                cardRadius: metrics.primaryCardRadius,
                padding: metrics.listScreenHPad,
                children: List.generate(_numberedSteps.length, (i) {
                  final step = _numberedSteps[i];
                  // В светлой теме — светлый вариант картинки, если он есть.
                  final lightBanner = theme.isDark
                      ? null
                      : step.bannerAssetLight;
                  final banner = showIllustrations
                      ? lightBanner ?? step.bannerAsset
                      : null;
                  final term = step.iconText.replaceAll('\n', ' ');
                  return _StepRowItem(
                    key: ValueKey(step.id),
                    badge: _StepBadge(
                      stepNumber: step.stepNumber,
                      theme: theme,
                    ),
                    title: _localizedTitle(step.titleKey),
                    subtitle: null,
                    // На иллюстрации номер шага уходит в подпись вместо
                    // кружка, чтобы не спорить с картинкой.
                    stepLabel: banner != null
                        ? '${step.stepNumber} · $term'
                        : term,
                    bannerAsset: banner,
                    isLightBanner: lightBanner != null,
                    theme: theme,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => StepDetailScreen(step: step),
                      ),
                    ),
                  );
                }),
              ),

              const SizedBox(height: 16),
              _UsefulCard(theme: theme),

              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  String _localizedTitle(String key) {
    switch (key) {
      case 'titleIhramScreen':
        return l10n.titleIhramScreen;
      case 'titleRoundKaabaScreen':
        return l10n.titleRoundKaabaScreen;
      case 'titlePlaceIbrohimStandScreen':
        return l10n.titlePlaceIbrohimStandScreen;
      case 'titleWaterZamzamScreen':
        return l10n.titleWaterZamzamScreen;
      case 'titleBlackStoneScreen':
        return l10n.titleBlackStoneScreen;
      case 'titleSafaAndMarvaScreen':
        return l10n.titleSafaAndMarvaScreen;
      case 'titleShaveHeadScreen':
        return l10n.titleShaveHeadScreen;
      default:
        return key;
    }
  }
}

// ─── Hajj Tab ────────────────────────────────────────────────────────────────

class _HajjTabBody extends StatelessWidget {
  final AppTheme theme;
  final AppLocalizations l10n;

  const _HajjTabBody({required this.theme, required this.l10n});

  @override
  Widget build(BuildContext context) {
    final steps = HajjSteps.allSteps;
    final bottomPadding = MediaQuery.of(context).viewPadding.bottom;
    final metrics = ResponsiveMetrics.of(context);
    final showIllustrations = context.select<ThemeProvider, bool>(
      (p) => p.showsIllustrations,
    );

    return SingleChildScrollView(
      padding: EdgeInsets.only(
        bottom: bottomPadding + kBottomTabBarReservedSpace,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: metrics.contentMaxWidth),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Large title
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                child: Text(
                  l10n.hajj,
                  style: TextStyle(
                    fontSize: metrics.largeTitleFontSize,
                    fontWeight: FontWeight.bold,
                    letterSpacing: -0.5,
                    color: theme.textColor,
                  ),
                ),
              ),

              // Steps grouped card
              _GroupedCard(
                theme: theme,
                cardRadius: metrics.primaryCardRadius,
                padding: metrics.listScreenHPad,
                children: List.generate(steps.length, (i) {
                  final step = steps[i];
                  // Как у Умры: в светлой теме — светлый вариант картинки.
                  final lightBanner = theme.isDark
                      ? null
                      : step.bannerAssetLight;
                  final banner = showIllustrations
                      ? lightBanner ?? step.bannerAsset
                      : null;
                  final term = step.iconText.replaceAll('\n', ' ');
                  return _StepRowItem(
                    key: ValueKey(step.id),
                    badge: _StepBadge(
                      stepNumber: step.stepNumber,
                      theme: theme,
                    ),
                    title: _localizedTitle(step.titleKey),
                    subtitle: step.subtitleKey != null
                        ? _localizedSubtitle(step.subtitleKey!)
                        : null,
                    // Как у Умры: на иллюстрации номер шага в подписи.
                    stepLabel: banner != null
                        ? '${step.stepNumber} · $term'
                        : term,
                    bannerAsset: banner,
                    isLightBanner: lightBanner != null,
                    theme: theme,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => HajjStepDetailScreen(step: step),
                      ),
                    ),
                  );
                }),
              ),

              const SizedBox(height: 16),
              _UsefulCard(theme: theme),

              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  String _localizedTitle(String key) {
    switch (key) {
      case 'hajjTarwiyahTitle':
        return l10n.hajjTarwiyahTitle;
      case 'hajjArafatTitle':
        return l10n.hajjArafatTitle;
      case 'hajjNahrTitle':
        return l10n.hajjNahrTitle;
      case 'hajjTashriqTitle':
        return l10n.hajjTashriqTitle;
      case 'hajjWadaTitle':
        return l10n.hajjWadaTitle;
      default:
        return key;
    }
  }

  String _localizedSubtitle(String key) {
    switch (key) {
      case 'hajjTarwiyahSubtitle':
        return l10n.hajjTarwiyahSubtitle;
      case 'hajjArafatSubtitle':
        return l10n.hajjArafatSubtitle;
      case 'hajjNahrSubtitle':
        return l10n.hajjNahrSubtitle;
      case 'hajjTashriqSubtitle':
        return l10n.hajjTashriqSubtitle;
      default:
        return key;
    }
  }
}

// ─── «Полезное» — отдельная карточка под шагами умры и хаджа ─────────────────

class _UsefulCard extends StatelessWidget {
  final AppTheme theme;

  const _UsefulCard({required this.theme});

  @override
  Widget build(BuildContext context) {
    final metrics = ResponsiveMetrics.of(context);
    final showIllustrations = context.select<ThemeProvider, bool>(
      (p) => p.showsIllustrations,
    );
    final step = UmraSteps.allSteps.firstWhere((s) => s.id == 'useful');
    final lightBanner = theme.isDark ? null : step.bannerAssetLight;
    return _GroupedCard(
      theme: theme,
      cardRadius: metrics.primaryCardRadius,
      padding: metrics.listScreenHPad,
      children: [
        _StepRowItem(
          badge: _IconBadge(theme: theme, icon: PlatformIcons.info),
          title: AppLocalizations.of(context)!.usefulTitle,
          subtitle: null,
          bannerAsset: showIllustrations
              ? lightBanner ?? step.bannerAsset
              : null,
          isLightBanner: lightBanner != null,
          theme: theme,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const UsefulInfoScreen()),
          ),
        ),
      ],
    );
  }
}

// ─── Grouped card (single card with all rows + dividers) ─────────────────────

class _GroupedCard extends StatelessWidget {
  final AppTheme theme;
  final double cardRadius;
  final double padding;
  final List<Widget> children;

  const _GroupedCard({
    required this.theme,
    required this.cardRadius,
    required this.padding,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    final dividerColor = theme.textColor.withValues(alpha: 0.10);

    // Build children list with dividers inserted between rows
    final List<Widget> withDividers = [];
    for (int i = 0; i < children.length; i++) {
      withDividers.add(children[i]);
      if (i < children.length - 1) {
        withDividers.add(
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Divider(height: 1, thickness: 0.5, color: dividerColor),
          ),
        );
      }
    }

    return AppCard(
      theme: theme,
      cornerRadius: cardRadius,
      margin: EdgeInsets.symmetric(horizontal: padding),
      shadows: [
        BoxShadow(
          color: theme.cardShadowColor,
          blurRadius: 18,
          offset: const Offset(0, 8),
        ),
      ],
      child: Column(mainAxisSize: MainAxisSize.min, children: withDividers),
    );
  }
}

// ─── Step row (one row inside the grouped card) ───────────────────────────────

class _StepRowItem extends StatelessWidget {
  final Widget badge;
  final String title;
  final String? subtitle;
  final String? stepLabel; // e.g. "ШАГ 1" — null for useful info
  final String? bannerAsset; // иллюстрация-фон строки (если есть)
  final bool isLightBanner; // светлая картинка: тёмный текст, без затемнения
  final AppTheme theme;
  final VoidCallback onTap;

  const _StepRowItem({
    super.key,
    required this.badge,
    required this.title,
    required this.subtitle,
    required this.theme,
    required this.onTap,
    this.stepLabel,
    this.bannerAsset,
    this.isLightBanner = false,
  });

  static const _bannerTextShadows = [
    Shadow(color: Color(0x8C000000), blurRadius: 4, offset: Offset(0, 1)),
  ];

  // Светлый ореол: длинные названия заходят на саму картинку.
  static const _lightBannerTextShadows = [
    Shadow(color: Color(0xE6FFFFFF), blurRadius: 4),
    Shadow(color: Color(0xB3FFFFFF), blurRadius: 12),
  ];

  @override
  Widget build(BuildContext context) {
    final metrics = ResponsiveMetrics.of(context);
    final hasBanner = bannerAsset != null;

    final isDarkBanner = hasBanner && !isLightBanner;

    final Color titleColor = isDarkBanner ? Colors.white : theme.textColor;
    final Color secondaryColor = isDarkBanner
        ? Colors.white.withValues(alpha: 0.85)
        : hasBanner
        ? theme.textColor.withValues(alpha: 0.75)
        : theme.secondaryTextColor;
    final Color chevronColor = theme.textColor.withValues(alpha: 0.25);
    final List<Shadow>? shadows = isDarkBanner
        ? _bannerTextShadows
        : hasBanner
        ? _lightBannerTextShadows
        : null;

    final content = Padding(
      padding: EdgeInsets.symmetric(
        horizontal: metrics.homeRowHorizontalPadding,
        vertical: hasBanner
            ? metrics.homeRowVerticalPadding + 16
            : metrics.homeRowVerticalPadding,
      ),
      child: Row(
        children: [
          // На строке с иллюстрацией кружок не показываем: номер шага
          // уже есть в подписи над названием.
          if (!hasBanner) ...[badge, SizedBox(width: metrics.homeRowGap)],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // "ШАГ 1" label — like iOS caption with tracking
                if (stepLabel != null) ...[
                  Text(
                    stepLabel!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: AppType(metrics).overline,
                      fontWeight: hasBanner ? FontWeight.w600 : FontWeight.w500,
                      letterSpacing: 0.5,
                      color: secondaryColor,
                      shadows: shadows,
                    ),
                  ),
                  const SizedBox(height: 2),
                ],
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: metrics.stepItemFontSize,
                    fontWeight: FontWeight.w600,
                    color: titleColor,
                    shadows: shadows,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: AppType(metrics).caption,
                      color: secondaryColor,
                      shadows: shadows,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (hasBanner)
            const BannerChevron()
          else
            Icon(PlatformIcons.chevronRight, color: chevronColor, size: 20),
        ],
      ),
    );

    if (!hasBanner) {
      return Material(
        color: Colors.transparent,
        child: InkWell(onTap: onTap, child: content),
      );
    }

    // Строка с иллюстрацией: картинка + затемнение слева под белый текст
    // (светлой картинке с тёмным текстом затемнение не нужно).
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    return Material(
      color: Colors.transparent,
      child: Ink(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage(bannerAsset!),
            fit: BoxFit.cover,
            alignment: Alignment.centerRight,
            matchTextDirection: true,
          ),
        ),
        child: Ink(
          decoration: BoxDecoration(
            gradient: isLightBanner
                ? null
                : LinearGradient(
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
            // Высота не меньше ширина/4.4 — чтобы на iPad (широкая карточка)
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

// ─── Step badge circle ────────────────────────────────────────────────────────

class _StepBadge extends StatelessWidget {
  final int stepNumber;
  final AppTheme theme;

  const _StepBadge({required this.stepNumber, required this.theme});

  @override
  Widget build(BuildContext context) {
    final badgeSize = ResponsiveMetrics.of(context).homeBadgeSize;

    return Container(
      width: badgeSize,
      height: badgeSize,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: theme.primaryColor,
        boxShadow: [
          BoxShadow(
            color: theme.primaryColor.withValues(alpha: 0.20),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Center(
        child: Text(
          '$stepNumber',
          style: TextStyle(
            fontSize: (badgeSize * 0.40).clamp(20.0, 26.0),
            fontWeight: FontWeight.bold,
            color: theme.isDark ? Colors.black : Colors.white,
            height: 1.0,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}

// ─── Icon badge (чек-лист и «Полезное») ──────────────────────────────────────

class _IconBadge extends StatelessWidget {
  final AppTheme theme;
  final IconData icon;
  const _IconBadge({required this.theme, required this.icon});

  @override
  Widget build(BuildContext context) {
    final badgeSize = ResponsiveMetrics.of(context).homeBadgeSize;

    return Container(
      width: badgeSize,
      height: badgeSize,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: theme.primaryColor,
        boxShadow: [
          BoxShadow(
            color: theme.primaryColor.withValues(alpha: 0.20),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Icon(
        icon,
        color: theme.isDark ? Colors.black : Colors.white,
        size: badgeSize * 0.43,
      ),
    );
  }
}

const _kaabaOutline = 'assets/icons/kaaba_outline.svg';
const _kaabaFill = 'assets/icons/kaaba_fill.svg';

// Кааба-иконка, унифицированная с остальными (шрифтовыми) вкладками:
// размер и цвет берутся из IconTheme, который таб-бар выставляет под текущее
// состояние. [fallbackColor] используется, если IconTheme.color не задан
// (чтобы active/inactive всё равно различались). [filled] — залитая версия для
// выбранной вкладки, как у остальных иконок.
Widget _kaabaIcon(Color fallbackColor, {bool filled = false}) {
  return Builder(
    builder: (context) {
      final iconTheme = IconTheme.of(context);
      final double size = iconTheme.size ?? 24;
      return SvgPicture.asset(
        filled ? _kaabaFill : _kaabaOutline,
        width: size,
        height: size,
        colorFilter: ColorFilter.mode(
          iconTheme.color ?? fallbackColor,
          BlendMode.srcIn,
        ),
      );
    },
  );
}

// ─── Bottom tab bar — Android (плавающая пилюля без шейдеров) ────────────────
//
// Повторяет форму и поведение iOS-бара (GlassTabBar): компактная пилюля по
// центру, только иконки, полупрозрачная «линза» под активной вкладкой плавно
// переезжает при переключении. Стекла (шейдеров и размытия) нет — сплошной фон
// с тонкой кромкой и «парящей» тенью. Причина — см. useLiquidGlass.

class _PillTabBar extends StatelessWidget {
  final AppTheme theme;
  final int selectedIndex;
  final AppLocalizations l10n;
  final ValueChanged<int> onTap;

  const _PillTabBar({
    required this.theme,
    required this.selectedIndex,
    required this.l10n,
    required this.onTap,
  });

  // Размеры как у iOS-бара: tabWidth 72, barHeight 64, отступ снизу 20.
  static const double _tabWidth = 72;
  static const double _barHeight = 64;
  static const double _inset = 4;
  static const double _bottomGap = 20;

  @override
  Widget build(BuildContext context) {
    final isDark = theme.isDark;
    // Цвета — как у iOS-бара: иконки чёрные/белые по теме, линза под
    // активной — полупрозрачная. Никакого акцента цветом.
    final Color iconColor = isDark ? Colors.white : Colors.black;
    final Color indicatorColor = isDark
        ? Colors.white.withValues(alpha: 0.16)
        : Colors.black.withValues(alpha: 0.08);
    final Color barColor = isDark
        ? const Color(0xFF1E1F21)
        : const Color(0xFFFFFFFF);
    final Color borderColor = isDark
        ? Colors.white.withValues(alpha: 0.10)
        // Светлая тема: белая пилюля над белой карточкой сливалась — кромка
        // плотнее, чтобы граница читалась.
        : Colors.black.withValues(alpha: 0.10);

    final tabs = <({Widget icon, Widget activeIcon, String label})>[
      (
        icon: Icon(PlatformIcons.home),
        activeIcon: Icon(PlatformIcons.homeFill),
        label: l10n.umra,
      ),
      (
        icon: _kaabaIcon(iconColor),
        activeIcon: _kaabaIcon(iconColor, filled: true),
        label: l10n.hajj,
      ),
      (
        icon: Icon(PlatformIcons.book),
        activeIcon: Icon(PlatformIcons.bookFill),
        label: l10n.duaBookNavTitle,
      ),
      (
        icon: Icon(PlatformIcons.clock),
        activeIcon: Icon(PlatformIcons.clockFill),
        label: l10n.prayerTimesTitle,
      ),
    ];

    const radius = BorderRadius.all(Radius.circular(_barHeight / 2));
    const indicatorRadius = BorderRadius.all(
      Radius.circular((_barHeight - _inset * 2) / 2),
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: _bottomGap),
      child: Center(
        // Порядок вкладок фиксирован (как на iOS) — в RTL не зеркалим.
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Container(
            key: const ValueKey('android_tab_bar'),
            width: _tabWidth * tabs.length + _inset * 2,
            height: _barHeight,
            // Кромка — в foregroundDecoration: Border в decoration сжимал бы
            // содержимое и ряд иконок переполнялся бы на 1 px.
            foregroundDecoration: BoxDecoration(
              borderRadius: radius,
              border: Border.all(color: borderColor, width: 0.5),
            ),
            decoration: BoxDecoration(
              color: barColor,
              borderRadius: radius,
              boxShadow: [
                BoxShadow(
                  // «Парящая» тень; в светлой теме плотнее и шире, как у
                  // iOS-бара (shadowElevation 2.2).
                  color: Colors.black.withValues(alpha: isDark ? 0.45 : 0.15),
                  blurRadius: isDark ? 20 : 24,
                  offset: const Offset(0, 6),
                ),
                // Светлая тема: узкий ореол по всему контуру — без него
                // верхний край пилюли над белой карточкой терялся.
                if (!isDark)
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.10),
                    blurRadius: 6,
                  ),
              ],
            ),
            child: IconTheme(
              data: IconThemeData(color: iconColor, size: 24),
              child: Stack(
                children: [
                  AnimatedPositioned(
                    duration: const Duration(milliseconds: 280),
                    curve: Curves.easeOutCubic,
                    left: _inset + selectedIndex * _tabWidth,
                    top: _inset,
                    width: _tabWidth,
                    height: _barHeight - _inset * 2,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: indicatorColor,
                        borderRadius: indicatorRadius,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: _inset),
                    child: Row(
                      children: [
                        for (var i = 0; i < tabs.length; i++)
                          Semantics(
                            key: ValueKey('android_tab_$i'),
                            container: true,
                            button: true,
                            selected: i == selectedIndex,
                            label: tabs[i].label,
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () => onTap(i),
                              child: SizedBox(
                                width: _tabWidth,
                                height: _barHeight,
                                child: Center(
                                  child: i == selectedIndex
                                      ? tabs[i].activeIcon
                                      : tabs[i].icon,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Bottom tab bar — iOS 26 Liquid Glass (liquid_glass_widgets) ─────────────

class _BottomTabBar extends StatelessWidget {
  final int selectedIndex;
  final AppLocalizations l10n;
  final ValueChanged<int> onTap;

  const _BottomTabBar({
    required this.selectedIndex,
    required this.l10n,
    required this.onTap,
  });

  // Без extraButton GlassBottomBar выравнивает компактную пилюлю по левому
  // краю своего (полноширинного) Row, а не по центру. Поэтому задаём ей
  // точную ширину = ширина пилюли + внутренние отступы и центрируем сами.
  static const double _tabWidth = 72;
  static const int _tabCount = 4;
  static const double _horizontalPadding = 20;
  static const double _pillTotalWidth =
      _tabWidth * _tabCount + _horizontalPadding * 2;

  @override
  Widget build(BuildContext context) {
    // Цвета адаптируем под тему — ничего не хардкодим под одну схему.
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Цвет иконок задаём явно по теме: чёрные на светлой, белые на тёмной.
    // Это обновляется мгновенно при смене темы (виджет ребилдится с новым
    // Theme.of(context)), в отличие от content-aware brightness, который
    // «залипал» до первого касания. Активная/неактивная одного цвета —
    // различие читается по filled-иконке и линзе-подсветке под активной.
    final Color selectedIconColor = isDark ? Colors.white : Colors.black;
    final Color unselectedIconColor = isDark ? Colors.white : Colors.black;
    // «Линза» под активной иконкой — полупрозрачная подсветка в цвет темы.
    final Color indicatorColor = isDark
        ? Colors.white.withValues(alpha: 0.20)
        : Colors.black.withValues(alpha: 0.10);

    // Тинт самого стекла. Дефолт пакета — Colors.white24 (отсюда серебристый
    // фрост в тёмной теме), поэтому задаём явно: тёмный тинт в тёмной теме,
    // светлый — в светлой.
    final LiquidGlassSettings glassSettings = isDark
        ? const LiquidGlassSettings(
            // «Regular glass» (iOS 26): прозрачное «жидкое» стекло, но плотность
            // достаточная, чтобы белые иконки читались над пёстрым контентом.
            // Для тёмной темы легибельность держит именно альфа (не вуаль).
            glassColor: Color.fromRGBO(12, 12, 14, 0.34),
            // Толще стекло + выше индекс преломления = заметнее линза-рефракция
            // контента под баром (особенно при скролле на Умре).
            thickness: 32,
            // Умеренный фрост: фон за стеклом проступает, но не мылится в кашу.
            blur: 4,
            // Кромку-«обводку» держим приглушённой, но оставляем еле заметный
            // блик, как у настоящего liquid glass.
            lightIntensity: 0.2,
            ambientStrength: 0.1,
            glowIntensity: 0.12,
            refractiveIndex: 1.5,
            // Лёгкая хроматическая дисперсия по краю — фирменный «жидкий»
            // отлив iOS 26 (работает на Premium-пути).
            chromaticAberration: 0.03,
            saturation: 1.1,
          )
        : const LiquidGlassSettings(
            // «Regular glass» (iOS 26): прозрачное, но читаемое. Плотную заливку
            // заменяют «парящая» тень снизу + вуаль читаемости (whitenStrength).
            glassColor: Color.fromRGBO(255, 255, 255, 0.36),
            // Толще стекло + выше индекс преломления = заметнее линза-рефракция.
            thickness: 32,
            // Умеренный фрост: фон за стеклом проступает, но не мылится в кашу.
            blur: 4,
            lightIntensity: 0.6,
            ambientStrength: 0.5,
            refractiveIndex: 1.5,
            // Лёгкая хроматическая дисперсия по краю — «жидкий» отлив iOS 26.
            chromaticAberration: 0.03,
            saturation: 1.1,
            // «Вуаль читаемости» Apple: подмешивает белого только под яркими
            // пикселями (whitenGated по умолчанию true), поэтому чёрные иконки
            // остаются чёткими, а стекло — полупрозрачным.
            whitenStrength: 0.12,
            // Главный фактор видимости на светлой теме: «парящая» тень под
            // пилюлей (работает только в светлой теме). 1.0 = дефолт iOS 26
            // (~6% / 8px), 2.2 ≈ ~13% / 18px — отрывает бар от светлого фона.
            shadowElevation: 2.2,
            // Люминесцентная кромка стекла (Standard-путь). Дефолт 0.75.
            glowIntensity: 1.0,
          );

    return Center(
      child: SizedBox(
        width: _pillTotalWidth,
        // GlassTabBar 0.18.4 не поддерживает RTL: индикатор и оверлей выбранной
        // иконки позиционируются сырым Alignment (LTR), а ряд иконок в арабском
        // зеркалится — из-за чего пилюля выбранной вкладки оставалась пустой, а
        // иконка не отображалась (особенно крайние). Иконочному бару порядок
        // менять не нужно, поэтому жёстко фиксируем направление LTR.
        // liquid-glass-upgrade-check: при бампе liquid_glass_widgets проверить,
        // не починили ли RTL, и снять хак. Связанное место №2 — мёртвый
        // semanticLabel ниже. Чеклист: patched_packages/PATCH_NOTES.md.
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: GlassTabBar.bottom(
            selectedIndex: selectedIndex,
            onTabSelected: onTap,
            // Явные цвета по теме — мгновенная и стабильная реакция на смену темы.
            selectedIconColor: selectedIconColor,
            unselectedIconColor: unselectedIconColor,
            indicatorColor: indicatorColor,
            settings: glassSettings,
            // «Magic-lens» маскирование иконок сквозь стекло.
            maskingQuality: MaskingQuality.high,
            // Тише «желейный» подскок индикатора по высоте при переходе
            // (дефолт 14 — раздувается сильнее).
            indicatorExpansion: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 6,
            ),
            // Компактные пилюли под 4 иконки (iOS 26), а не на всю ширину.
            tabWidth: _tabWidth,
            horizontalPadding: _horizontalPadding,
            // label: null → только иконки, без подписей (Instagram-стиль).
            // semanticLabel: в liquid_glass_widgets 0.18.4 это поле нигде не
            // читается (Semantics строится из tab.label, см.
            // tab_bar_bottom_internal.dart:210-213) — VoiceOver/TalkBack всё
            // равно озвучивают все вкладки как "Tab". Проставляем на будущее
            // (заработает само, когда апстрим починит), реальный фикс — только
            // патчем пакета.
            // liquid-glass-upgrade-check: при бампе пакета проверить, читается
            // ли semanticLabel, и убрать пропуск таб-бара из
            // test/widget/tap_target_labels_test.dart. Связанное место №1 —
            // RTL-хак Directionality.ltr выше. Чеклист:
            // patched_packages/PATCH_NOTES.md.
            tabs: [
              GlassTab(
                label: null,
                semanticLabel: l10n.umra,
                icon: Icon(PlatformIcons.home),
                activeIcon: Icon(PlatformIcons.homeFill),
              ),
              // SVG сам не красится и не масштабируется по IconTheme, поэтому
              // приводим его к поведению остальных (шрифтовых) иконок: цвет и
              // размер наследуем из окружающего IconTheme, который GlassTabBar
              // задаёт под каждое состояние. Fallback на явные цвета — на случай,
              // если IconTheme не проставлен, чтобы переключение active/inactive
              // работало в любом случае.
              GlassTab(
                label: null,
                semanticLabel: l10n.hajj,
                icon: _kaabaIcon(unselectedIconColor),
                activeIcon: _kaabaIcon(selectedIconColor, filled: true),
              ),
              GlassTab(
                label: null,
                semanticLabel: l10n.duaBookNavTitle,
                icon: Icon(PlatformIcons.book),
                activeIcon: Icon(PlatformIcons.bookFill),
              ),
              GlassTab(
                label: null,
                semanticLabel: l10n.prayerTimesTitle,
                icon: Icon(PlatformIcons.clock),
                activeIcon: Icon(PlatformIcons.clockFill),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
