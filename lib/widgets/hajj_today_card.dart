import 'package:flutter/material.dart';
import 'package:umra_flutter/l10n/app_localizations.dart';
import '../models/app_theme.dart';
import '../models/step_model.dart';
import '../screens/hajj_step_detail_screen.dart';
import '../services/hajj_day_service.dart';
import '../theme/app_type.dart';
import '../utils/hijri_months.dart';
import '../utils/platform_icons.dart';
import '../utils/responsive_metrics.dart';
import 'app_card.dart';

/// Карточка «Сегодня» над шагами хаджа: видна только 8–13 зу-ль-хиджжа и
/// открывает обряды этого дня.
class HajjTodayCard extends StatefulWidget {
  final AppTheme theme;

  /// Ручная поправка даты хиджры в днях.
  final int adjustment;

  /// Текущая дата — подменяется только в тестах.
  final DateTime Function() now;

  const HajjTodayCard({
    super.key,
    required this.theme,
    this.adjustment = 0,
    this.now = DateTime.now,
  });

  @override
  State<HajjTodayCard> createState() => _HajjTodayCardState();
}

class _HajjTodayCardState extends State<HajjTodayCard>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // Приложение могли свернуть вечером и открыть уже на следующий день.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final theme = widget.theme;
    final today = HajjDayService.forDate(
      widget.now(),
      adjustment: widget.adjustment,
    );
    if (today == null) return const SizedBox.shrink();

    final l10n = AppLocalizations.of(context)!;
    final metrics = ResponsiveMetrics.of(context);
    final type = AppType.of(context);
    final month = HijriMonths.name(
      12,
      Localizations.localeOf(context).languageCode,
    );

    return AppCard(
      theme: theme,
      cornerRadius: metrics.primaryCardRadius,
      margin: EdgeInsets.fromLTRB(
        metrics.listScreenHPad,
        0,
        metrics.listScreenHPad,
        16,
      ),
      shadows: [
        BoxShadow(
          color: theme.cardShadowColor,
          blurRadius: 18,
          offset: const Offset(0, 8),
        ),
      ],
      child: Material(
        color: theme.primaryColor.withValues(alpha: theme.isDark ? 0.18 : 0.10),
        child: InkWell(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => HajjStepDetailScreen(
                step: HajjSteps.allSteps[today.stepIndex],
              ),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            child: Row(
              children: [
                Icon(
                  PlatformIcons.clockFill,
                  size: 24,
                  color: theme.primaryAccentTextColor,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${l10n.guideToday}: ${today.day} $month',
                        style: TextStyle(
                          fontSize: type.callout,
                          fontWeight: FontWeight.w600,
                          color: theme.textColor,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _stepTitle(today.stepIndex, l10n),
                        style: TextStyle(
                          fontSize: type.caption,
                          color: theme.textColor.withValues(alpha: 0.7),
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  PlatformIcons.chevronRight,
                  size: 20,
                  color: theme.textColor.withValues(alpha: 0.35),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _stepTitle(int index, AppLocalizations l10n) => switch (index) {
    0 => l10n.hajjTarwiyahTitle,
    1 => l10n.hajjArafatTitle,
    2 => l10n.hajjNahrTitle,
    _ => l10n.hajjTashriqTitle,
  };
}
