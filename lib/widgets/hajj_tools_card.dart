import 'package:flutter/material.dart';
import 'package:umra_flutter/l10n/app_localizations.dart';
import '../models/app_theme.dart';
import '../models/step_model.dart';
import '../repositories/hajj_guide_repository.dart';
import '../screens/hajj_checklist_screen.dart';
import '../screens/hajj_step_detail_screen.dart';
import '../screens/useful_info_screen.dart';
import '../services/hajj_day_service.dart';
import '../theme/app_type.dart';
import '../utils/hijri_months.dart';
import '../utils/platform_icons.dart';
import '../utils/responsive_metrics.dart';
import 'app_card.dart';

/// Карточка над шагами хаджа: «Сегодня» (видна только 8–13 зу-ль-хиджжа)
/// и вход в чек-лист.
class HajjToolsCard extends StatefulWidget {
  final AppTheme theme;

  /// Текущая дата — подменяется только в тестах.
  final DateTime Function() now;

  const HajjToolsCard({
    super.key,
    required this.theme,
    this.now = DateTime.now,
  });

  @override
  State<HajjToolsCard> createState() => _HajjToolsCardState();
}

class _HajjToolsCardState extends State<HajjToolsCard>
    with WidgetsBindingObserver {
  final _repo = HajjGuideRepository();
  int _adjustment = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadAdjustment();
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

  Future<void> _loadAdjustment() async {
    final value = await _repo.loadHijriAdjustment();
    if (mounted) setState(() => _adjustment = value);
  }

  void _openStep(HajjStep step) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => HajjStepDetailScreen(step: step)),
    );
  }

  Future<void> _openChecklist() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const HajjChecklistScreen()),
    );
    // На экране чек-листа могли изменить поправку даты.
    await _loadAdjustment();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final metrics = ResponsiveMetrics.of(context);
    final theme = widget.theme;
    final today = HajjDayService.forDate(widget.now(), adjustment: _adjustment);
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
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (today != null) ...[
            _ToolRow(
              theme: theme,
              highlighted: true,
              icon: PlatformIcons.clockFill,
              title: '${l10n.guideToday}: ${today.day} $month',
              subtitle: _stepTitle(today.stepIndex, l10n),
              onTap: () => _openStep(HajjSteps.allSteps[today.stepIndex]),
            ),
            Divider(height: 1, thickness: 0.5, color: theme.borderColor),
          ],
          _ToolRow(
            theme: theme,
            icon: PlatformIcons.checkCircle,
            title: l10n.guideChecklistTitle,
            subtitle: l10n.guideChecklistSubtitle,
            onTap: _openChecklist,
          ),
          Divider(height: 1, thickness: 0.5, color: theme.borderColor),
          _ToolRow(
            theme: theme,
            icon: PlatformIcons.info,
            title: l10n.usefulTitle,
            subtitle: '${l10n.guideHajjTypesTitle} · ${l10n.guideMiqatsTitle}',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const UsefulInfoScreen()),
            ),
          ),
        ],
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

class _ToolRow extends StatelessWidget {
  final AppTheme theme;
  final bool highlighted;
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ToolRow({
    required this.theme,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.highlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    final type = AppType.of(context);
    return Material(
      color: highlighted
          ? theme.primaryColor.withValues(alpha: theme.isDark ? 0.18 : 0.10)
          : Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          child: Row(
            children: [
              Icon(icon, size: 24, color: theme.primaryAccentTextColor),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: type.callout,
                        fontWeight: FontWeight.w600,
                        color: theme.textColor,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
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
    );
  }
}
