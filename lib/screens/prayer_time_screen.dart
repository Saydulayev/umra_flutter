import 'dart:async';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../utils/platform_icons.dart';
import '../providers/user_preferences_provider.dart';
import '../providers/notification_preferences_provider.dart';
import '../models/app_theme.dart';
import '../widgets/common/scrolled_title.dart';
import '../widgets/app_card.dart';
import '../widgets/notification_settings_sheet.dart';
import '../services/notification_service.dart';
import '../services/prayer_time_service.dart';
import 'qibla_compass_screen.dart';
import '../utils/responsive_metrics.dart';
import '../theme/app_type.dart';
import '../theme/app_fonts.dart';
import '../utils/hijri_months.dart';
import '../l10n/app_localizations.dart';
import '../constants/app_constants.dart';

class PrayerTimeScreen extends StatefulWidget {
  /// Когда экран используется как вкладка нижнего таб-бара, скрываем кнопку
  /// «назад» и резервируем место под плавающий бар.
  final bool embedded;

  const PrayerTimeScreen({super.key, this.embedded = false});

  @override
  State<PrayerTimeScreen> createState() => _PrayerTimeScreenState();
}

class _PrayerTimeScreenState extends State<PrayerTimeScreen> {
  PrayerTimeData? _prayerTimes;
  bool _hasError = false;
  String _currentCityKey = 'mecca';

  // Кешируем дорогие в пересчёте значения: исламская дата/год (Hijri-конвертация)
  // и время Qiyam (= два полных расчёта adhan). Раньше всё это вызывалось из
  // build() на каждом тике секундного таймера. Теперь — только при смене города
  // (см. _recomputePrayerTimes). Обратный отсчёт изолирован в _PrayerCountdown,
  // поэтому 1-сек обновление перестраивает лишь маленькую капсулу, а не экран.
  DateTime? _qiyamTime;
  String _islamicDate = '';
  String _islamicYear = '';
  // Язык, на котором посчитана _islamicDate: при смене языка дату пересчитываем.
  String _islamicDateLanguage = '';

  // Примечание: разрешение на уведомления здесь НЕ запрашивается. Этот экран
  // встроен в IndexedStack и создаётся при каждом запуске приложения (даже на
  // вкладке «Дом»), поэтому запрос — включая системный экран «Сигналы и
  // напоминания» от requestExactAlarmsPermission — выскакивал при каждом старте.
  // Разрешение запрашивается только когда пользователь сам включает уведомление
  // в NotificationSettingsSheet (_askPermission), и один раз — тем, у кого они
  // уже включены, но не приходят (см. HomeScreen).

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final prefs = Provider.of<UserPreferencesProvider>(context);
    final cityKey = prefs.prayerCity;
    final languageCode = Localizations.localeOf(context).languageCode;
    if (_prayerTimes == null || cityKey != _currentCityKey) {
      _currentCityKey = cityKey;
      _recomputePrayerTimes(prayerCityFromString(cityKey));
    } else if (languageCode != _islamicDateLanguage) {
      _recomputeIslamicDate();
    }
  }

  void _recomputeIslamicDate() {
    _islamicDateLanguage = Localizations.localeOf(context).languageCode;
    _islamicDate = PrayerTimeService.getIslamicDate(
      languageCode: _islamicDateLanguage,
    );
  }

  void _recomputePrayerTimes(PrayerCity city) {
    setState(() {
      _prayerTimes = PrayerTimeService.getTodayPrayerTimes(city);
      _hasError = _prayerTimes == null;
      if (_prayerTimes != null) {
        _qiyamTime = PrayerTimeService.getQiyamTime(city);
        _recomputeIslamicDate();
        _islamicYear = PrayerTimeService.getIslamicYear();
      }
    });
  }

  Future<void> _onCityChanged(String cityKey) async {
    final prefs = Provider.of<UserPreferencesProvider>(context, listen: false);
    await prefs.setPrayerCity(cityKey);
    _currentCityKey = cityKey;
    _recomputePrayerTimes(prayerCityFromString(cityKey));
    if (!mounted) return;
    final notifPrefs = Provider.of<NotificationPreferencesProvider>(
      context,
      listen: false,
    );
    final texts = PrayerNotificationTexts.of(AppLocalizations.of(context)!);
    await notifPrefs.rescheduleForCity(prayerCityFromString(cityKey), texts);
  }

  String _formatTime(DateTime dateTime) {
    return PrayerTimeService.formatPrayerTime(dateTime);
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final prefs = Provider.of<UserPreferencesProvider>(context);
    final theme = themeProvider.selectedTheme;
    final l10n = AppLocalizations.of(context)!;

    if (_prayerTimes == null) {
      return Scaffold(
        backgroundColor: theme.backgroundColor,
        appBar: AppBar(
          backgroundColor: theme.backgroundColor,
          elevation: 0,
          automaticallyImplyLeading: !widget.embedded,
          iconTheme: IconThemeData(color: theme.primaryColor),
          title: Text(
            l10n.prayerTimesTitle,
            style: TextStyle(
              color: theme.textColor,
              fontWeight: FontWeight.w600,
              fontSize: AppType.of(context).callout,
            ),
          ),
        ),
        body: _hasError
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: 48,
                        color: theme.errorColor,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        l10n.prayerTimeLoadError,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: theme.textColor,
                          fontSize: AppType.of(context).caption,
                        ),
                      ),
                      const SizedBox(height: 24),
                      TextButton(
                        onPressed: () => _recomputePrayerTimes(
                          prayerCityFromString(_currentCityKey),
                        ),
                        child: Text(
                          l10n.retry,
                          style: TextStyle(color: theme.primaryColor),
                        ),
                      ),
                    ],
                  ),
                ),
              )
            : Center(
                child: CircularProgressIndicator(color: theme.primaryColor),
              ),
      );
    }

    return Scaffold(
      backgroundColor: theme.backgroundColor,
      appBar: AppBar(
        backgroundColor: theme.backgroundColor,
        elevation: 0,
        automaticallyImplyLeading: !widget.embedded,
        iconTheme: IconThemeData(color: theme.primaryColor),
        // Компас киблы — слева, симметрично колокольчику справа. В embedded-
        // режиме (вкладка таб-бара) слот leading свободен; в standalone там
        // кнопка «назад», поэтому leading не переопределяем.
        leading: widget.embedded
            ? IconButton(
                icon: Icon(PlatformIcons.compass, color: theme.primaryColor),
                tooltip: l10n.qiblaTitle,
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const QiblaCompassScreen()),
                ),
              )
            : null,
        title: widget.embedded
            ? ScrolledTitle(text: l10n.prayerTimesTitle, theme: theme)
            : null,
        actions: [
          // DEBUG-кнопка теста уведомлений: kDebugMode → в release-сборке её нет.
          // Тапни → через 30 сек придёт тестовое уведомление (проверка доставки
          // без ожидания намаза). Запускай в debug-сборке: flutter run -d <id>.
          if (kDebugMode)
            IconButton(
              icon: Icon(Icons.bug_report, color: theme.primaryColor),
              tooltip: 'Debug: test notification',
              onPressed: () async {
                await NotificationService.debugScheduleTest(seconds: 30);
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Тест запланирован на +30 сек. '
                      'Сверни приложение и подожди.',
                    ),
                  ),
                );
              },
            ),
          IconButton(
            icon: Icon(PlatformIcons.notifications, color: theme.primaryColor),
            tooltip: l10n.notificationsString,
            onPressed: () => showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              backgroundColor: Colors.transparent,
              builder: (_) => const NotificationSettingsSheet(),
            ),
          ),
        ],
      ),
      body: Builder(
        builder: (context) {
          final bottomPadding = MediaQuery.of(context).viewPadding.bottom;
          final metrics = ResponsiveMetrics.of(context);
          return SingleChildScrollView(
            // Горизонтальный отступ задаёт padding карточки (как margin у
            // «Умра»/«Хадж»), а не scroll-view. Внешний блок = contentMaxWidth
            // (на планшете 680), поэтому заголовок и карточка встают ровно как
            // на других вкладках, а не уезжают к центру по узкому блоку 520.
            padding: EdgeInsets.only(
              top: widget.embedded ? 0 : 16,
              bottom:
                  bottomPadding +
                  (widget.embedded ? kBottomTabBarReservedSpace : 16),
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: metrics.contentMaxWidth),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Крупный заголовок слева — тот же padding (20,4,20,24), что
                    // у «Умра»/«Хадж». Только во встроенном режиме (вкладке).
                    if (widget.embedded)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                        child: Text(
                          l10n.prayerTimesTitle,
                          style: TextStyle(
                            fontSize: metrics.largeTitleFontSize,
                            fontWeight: FontWeight.bold,
                            letterSpacing: -0.5,
                            color: theme.textColor,
                          ),
                        ),
                      ),
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: metrics.listScreenHPad,
                      ),
                      child: _buildCard(
                        theme: theme,
                        metrics: metrics,
                        child: Column(
                          children: [
                            // Заголовок: город + дата (Savoye LET 36pt → GreatVibes 36pt)
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.center,
                              child: Text(
                                '$_islamicDate $_islamicYear',
                                // Cinzel — только латиница; кириллице и
                                // арабской графике — шрифт интерфейса.
                                style: TextStyle(
                                  fontFamily:
                                      HijriMonths.isLatin(_islamicDateLanguage)
                                      ? 'Cinzel'
                                      : AppFonts.forLanguageCode(
                                          _islamicDateLanguage,
                                        ),
                                  fontSize: metrics.scaled(22),
                                  // У Lato нет кириллицы: буквы берутся из
                                  // системного шрифта, и при w500 они жирнее
                                  // цифр. Обычный вес выравнивает строку.
                                  fontWeight:
                                      HijriMonths.isLatin(_islamicDateLanguage)
                                      ? FontWeight.w500
                                      : FontWeight.w400,
                                  // Разрядка — приём для капители Cinzel; в
                                  // арабской графике она рвёт связки букв.
                                  letterSpacing:
                                      HijriMonths.isLatin(_islamicDateLanguage)
                                      ? 1.2
                                      : 0,
                                  color: theme.textColor,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                            // VStack spacing 12pt + divider
                            const SizedBox(height: 12),
                            Divider(
                              height: 1,
                              thickness: 0.5,
                              color: theme.textColor.withValues(alpha: 0.12),
                            ),
                            const SizedBox(height: 12),
                            // Переключатель города
                            _buildCitySegmentedControl(
                              theme: theme,
                              l10n: l10n,
                              selectedCity: prefs.prayerCity,
                            ),
                            const SizedBox(height: 12),
                            // Блок обратного отсчёта (cardStyled: vertical 40pt outside).
                            // Изолирован в отдельный виджет: его секундный таймер
                            // перестраивает только эту капсулу, а не весь экран.
                            SizedBox(
                              width: double.infinity,
                              child: _PrayerCountdown(
                                prayerTimes: _prayerTimes!,
                                city: prayerCityFromString(_currentCityKey),
                                theme: theme,
                                l10n: l10n,
                                type: AppType(metrics),
                                // Шапка с иллюстрацией выбранного города —
                                // если иллюстрации включены в настройках.
                                bannerAsset:
                                    context.select<ThemeProvider, bool>(
                                      (p) => p.showsIllustrations,
                                    )
                                    ? _cityBanner(
                                        _currentCityKey,
                                        isDark: theme.isDark,
                                      )
                                    : null,
                                cityLabel: _currentCityKey == 'medina'
                                    ? l10n.medina
                                    : l10n.mecca,
                                onChanged: () => _recomputePrayerTimes(
                                  prayerCityFromString(_currentCityKey),
                                ),
                              ),
                            ),
                            // Список намазов (rowsHorizontalPadding 16pt)
                            Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: metrics.isCompactPhone ? 8 : 16,
                              ),
                              child: Column(
                                children: _buildPrayerRows(
                                  theme,
                                  l10n,
                                  AppType(metrics),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  /// Внешняя карточка — аналог iOS transparentStyled (standardCardFrame cornerRadius 20)
  Widget _buildCard({
    required AppTheme theme,
    required ResponsiveMetrics metrics,
    required Widget child,
  }) {
    return AppCard(
      theme: theme,
      cornerRadius: metrics.secondaryCardRadius,
      shadows: [
        BoxShadow(
          color: theme.cardShadowColor,
          blurRadius: 20,
          offset: const Offset(0, 8),
        ),
      ],
      child: Padding(padding: metrics.prayerCardPadding, child: child),
    );
  }

  /// Список времён дня. Ближайшее выделено цветом; восход и последняя треть
  /// ночи бледнее — это не обязательные намазы.
  List<Widget> _buildPrayerRows(
    AppTheme theme,
    AppLocalizations l10n,
    AppType type,
  ) {
    final times = _prayerTimes!;
    final qiyamTime = _qiyamTime;
    final next = PrayerTimeService.getNextPrayerName(times);
    return [
      for (final (name, time, isPrayer) in [
        ('Fajr', times.fajr, true),
        ('Sunrise', times.sunrise, false),
        ('Dhuhr', times.dhuhr, true),
        ('Asr', times.asr, true),
        ('Maghrib', times.maghrib, true),
        ('Isha', times.isha, true),
        if (qiyamTime != null) ('Qiyam', qiyamTime, false),
      ])
        _buildPrayerTimeRow(
          _localizedPrayerName(name, l10n),
          _formatTime(time),
          theme: theme,
          type: type,
          isNext: name == next,
          isPrayer: isPrayer,
        ),
    ];
  }

  Widget _buildPrayerTimeRow(
    String prayerName,
    String prayerTime, {
    required AppTheme theme,
    required AppType type,
    required bool isNext,
    required bool isPrayer,
  }) {
    final color = isNext
        ? theme.primaryAccentTextColor
        : theme.textColor.withValues(alpha: isPrayer ? 1 : 0.60);
    return MergeSemantics(
      child: Semantics(
        selected: isNext,
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: isNext
                ? theme.primaryColor.withValues(
                    alpha: theme.isDark ? 0.20 : 0.10,
                  )
                : null,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  prayerName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: type.callout,
                    fontWeight: isPrayer ? FontWeight.w600 : FontWeight.w400,
                    color: color,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                prayerTime,
                maxLines: 1,
                style: TextStyle(
                  fontSize: type.callout,
                  fontWeight: isNext ? FontWeight.w700 : FontWeight.w400,
                  fontFeatures: const [FontFeature.tabularFigures()],
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Переключатель города
  Widget _buildCitySegmentedControl({
    required AppTheme theme,
    required AppLocalizations l10n,
    required String selectedCity,
  }) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: theme.textColor.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(25),
      ),
      child: Row(
        children: [
          for (final (key, label) in [
            ('mecca', l10n.mecca),
            ('medina', l10n.medina),
          ])
            Expanded(
              child: Semantics(
                button: true,
                selected: selectedCity == key,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _onCityChanged(key),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    constraints: const BoxConstraints(minHeight: 44),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(22),
                      color: selectedCity == key ? theme.primaryColor : null,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: AppType.of(context).caption,
                        fontWeight: FontWeight.w600,
                        color: selectedCity == key
                            ? theme.onPrimaryColor
                            : theme.textColor.withValues(alpha: 0.70),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Изолированный блок обратного отсчёта до следующего намаза.
///
/// Владеет собственным секундным таймером. Поскольку это отдельный
/// `StatefulWidget`, `setState` каждую секунду перестраивает ТОЛЬКО эту
/// капсулу, а не весь экран намазов (список, заголовок, переключатель города).
/// Расчёт следующего намаза дешёвый (сравнение 6 готовых времён); тяжёлые
/// `getQiyamTime`/Hijri в parent кешируются и сюда не попадают.
class _PrayerCountdown extends StatefulWidget {
  final PrayerTimeData prayerTimes;
  final PrayerCity city;
  final AppTheme theme;
  final AppLocalizations l10n;
  final AppType type;
  final String? bannerAsset; // иллюстрация города — тогда отсчёт в виде шапки
  final String cityLabel;

  /// Наступил очередной намаз или новый день: список пора обновить.
  final VoidCallback onChanged;

  const _PrayerCountdown({
    required this.prayerTimes,
    required this.city,
    required this.theme,
    required this.l10n,
    required this.type,
    required this.cityLabel,
    required this.onChanged,
    this.bannerAsset,
  });

  @override
  State<_PrayerCountdown> createState() => _PrayerCountdownState();
}

class _PrayerCountdownState extends State<_PrayerCountdown> {
  Timer? _timer;
  String _nextPrayerName = '';
  Duration _timeUntilNextPrayer = Duration.zero;
  int _day = 0;

  @override
  void initState() {
    super.initState();
    _update();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _tick() {
    final previousName = _nextPrayerName;
    final previousDay = _day;
    _update();
    if (_nextPrayerName != previousName || _day != previousDay) {
      widget.onChanged();
    }
  }

  @override
  void didUpdateWidget(covariant _PrayerCountdown oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Город/времена сменились (переключатель Мекка/Медина) — пересчитываем сразу.
    if (oldWidget.prayerTimes != widget.prayerTimes ||
        oldWidget.city != widget.city) {
      _update();
    }
  }

  void _update() {
    if (!mounted) return;
    setState(() {
      _day = DateTime.now().day;
      _nextPrayerName = PrayerTimeService.getNextPrayerName(widget.prayerTimes);
      _timeUntilNextPrayer = PrayerTimeService.getTimeUntilNextPrayer(
        widget.prayerTimes,
        widget.city,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  static const _bannerTextShadows = [
    Shadow(color: Color(0x8C000000), blurRadius: 4, offset: Offset(0, 1)),
  ];

  // Светлый ореол под тёмный текст — как у строк шагов на главном экране.
  static const _lightBannerTextShadows = [
    Shadow(color: Color(0xE6FFFFFF), blurRadius: 4),
    Shadow(color: Color(0xB3FFFFFF), blurRadius: 12),
  ];

  /// Шапка: картинка города во всю ширину, слева затемнение и белый текст —
  /// город, следующий намаз и обратный отсчёт. В светлой теме картинка
  /// светлая: текст тёмный, затемнения нет.
  Widget _buildBanner(BuildContext context, String banner) {
    final theme = widget.theme;
    final l10n = widget.l10n;
    final type = widget.type;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final isLight = !theme.isDark;
    final primary = isLight ? theme.textColor : Colors.white;
    final secondary = primary.withValues(alpha: isLight ? 0.75 : 0.85);
    final shadows = isLight ? _lightBannerTextShadows : _bannerTextShadows;
    return AppCard(
      theme: theme,
      cornerRadius: ResponsiveMetrics.of(context).secondaryCardRadius,
      margin: const EdgeInsets.symmetric(vertical: 16),
      shadows: [
        BoxShadow(
          color: theme.cardShadowColor,
          blurRadius: 10,
          offset: const Offset(0, 4),
        ),
      ],
      child: DecoratedBox(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage(banner),
            fit: BoxFit.cover,
            alignment: Alignment.centerRight,
            matchTextDirection: true,
          ),
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: isLight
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
          child: LayoutBuilder(
            builder: (context, constraints) => ConstrainedBox(
              // Высота не меньше ширина/3.4 — картинка города целиком.
              constraints: BoxConstraints(
                minHeight: constraints.maxWidth / 3.4,
              ),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                widthFactor: 1,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 14,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        widget.cityLabel.toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: type.overline,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.5,
                          color: secondary,
                          shadows: shadows,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _nextPrayerName.isEmpty
                            ? '—'
                            : _localizedPrayerName(_nextPrayerName, l10n),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: type.section,
                          fontWeight: FontWeight.w700,
                          color: primary,
                          shadows: shadows,
                        ),
                      ),
                      if (_nextPrayerName.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          '${l10n.prayerTimeIn} ${_formatDuration(_timeUntilNextPrayer)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: type.callout,
                            fontWeight: FontWeight.w600,
                            fontFeatures: const [FontFeature.tabularFigures()],
                            color: secondary,
                            shadows: shadows,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final banner = widget.bannerAsset;
    if (banner != null) return _buildBanner(context, banner);
    final theme = widget.theme;
    final l10n = widget.l10n;
    return AppCard(
      theme: theme,
      cornerRadius: 999,
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
      shadows: [
        BoxShadow(
          color: theme.cardShadowColor,
          blurRadius: 10,
          offset: const Offset(0, 4),
        ),
      ],
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Text(
          _nextPrayerName.isEmpty
              ? '—'
              : '${_localizedPrayerName(_nextPrayerName, l10n)} ${l10n.prayerTimeIn} ${_formatDuration(_timeUntilNextPrayer)}',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: widget.type.callout,
            fontWeight: FontWeight.w600,
            color: theme.textColor,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}

/// Иллюстрация города: для светлой темы — светлый вариант.
String _cityBanner(String cityKey, {required bool isDark}) {
  final city = cityKey == 'medina' ? 'medina' : 'mecca';
  return 'assets/images/steps/prayer_$city${isDark ? '' : '_light'}.jpg';
}

String _formatDuration(Duration duration) {
  String twoDigits(int n) => n.toString().padLeft(2, '0');
  final hours = duration.inHours;
  final minutes = duration.inMinutes.remainder(60);
  final seconds = duration.inSeconds.remainder(60);
  return '${twoDigits(hours)}:${twoDigits(minutes)}:${twoDigits(seconds)}';
}

String _localizedPrayerName(String englishName, AppLocalizations l10n) {
  switch (englishName) {
    case 'Fajr':
      return l10n.fajr;
    case 'Sunrise':
      return l10n.sunrise;
    case 'Dhuhr':
      return l10n.dhuhr;
    case 'Asr':
      return l10n.asr;
    case 'Maghrib':
      return l10n.maghrib;
    case 'Isha':
      return l10n.isha;
    case 'Qiyam':
      return l10n.qiyam;
    default:
      return englishName;
  }
}
