import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:umra_flutter/l10n/app_localizations.dart';
import '../models/app_theme.dart';
import '../providers/theme_provider.dart';
import '../repositories/hajj_guide_repository.dart';
import '../theme/app_type.dart';
import '../utils/platform_icons.dart';
import '../utils/responsive_metrics.dart';
import '../widgets/app_card.dart';

/// Чек-лист обрядов хаджа по дням. Отметки хранятся на устройстве.
class HajjChecklistScreen extends StatefulWidget {
  const HajjChecklistScreen({super.key});

  @override
  State<HajjChecklistScreen> createState() => _HajjChecklistScreenState();
}

class _HajjChecklistScreenState extends State<HajjChecklistScreen> {
  final _repo = HajjGuideRepository();
  Set<String> _checked = {};
  int _adjustment = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final checked = await _repo.loadChecked();
    final adjustment = await _repo.loadHijriAdjustment();
    if (!mounted) return;
    setState(() {
      _checked = checked;
      _adjustment = adjustment;
    });
  }

  Future<void> _toggle(String id) async {
    setState(() {
      if (!_checked.remove(id)) _checked.add(id);
    });
    HapticFeedback.selectionClick();
    await _repo.saveChecked(_checked);
  }

  Future<void> _setAdjustment(int value) async {
    setState(() => _adjustment = value);
    await _repo.saveHijriAdjustment(value);
  }

  Future<void> _confirmReset() async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.guideChecklistResetTitle),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.feedbackDialogCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.resetString),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _checked = {});
    await _repo.saveChecked(_checked);
  }

  /// Дни: заголовок и пункты. В переводах пункты идут по одному на строку.
  List<({String title, List<String> items})> _days(AppLocalizations l10n) => [
    (title: l10n.hajj_step1_title, items: l10n.guideChecklist1.split('\n')),
    (title: l10n.hajj_step2_title, items: l10n.guideChecklist2.split('\n')),
    (title: l10n.hajj_step3_title, items: l10n.guideChecklist3.split('\n')),
    (title: l10n.hajj_step4_title, items: l10n.guideChecklist4.split('\n')),
    (title: l10n.hajj_step5_title, items: l10n.guideChecklist5.split('\n')),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Provider.of<ThemeProvider>(context).selectedTheme;
    final l10n = AppLocalizations.of(context)!;
    final metrics = ResponsiveMetrics.of(context);
    final days = _days(l10n);

    return Scaffold(
      backgroundColor: theme.backgroundColor,
      appBar: AppBar(
        title: Text(
          l10n.guideChecklistTitle,
          style: TextStyle(fontWeight: FontWeight.bold, color: theme.textColor),
        ),
        backgroundColor: theme.backgroundColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: IconThemeData(color: theme.primaryColor),
        actions: [
          IconButton(
            tooltip: l10n.resetString,
            icon: Icon(PlatformIcons.refresh),
            onPressed: _checked.isEmpty ? null : _confirmReset,
          ),
        ],
      ),
      body: SingleChildScrollView(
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
              children: [
                for (int d = 0; d < days.length; d++) ...[
                  _DayCard(
                    theme: theme,
                    title: days[d].title.trim(),
                    items: days[d].items,
                    isChecked: (i) => _checked.contains('${d + 1}:$i'),
                    onToggle: (i) => _toggle('${d + 1}:$i'),
                  ),
                  const SizedBox(height: 16),
                ],
                _HijriAdjustmentCard(
                  theme: theme,
                  value: _adjustment,
                  onChanged: _setAdjustment,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DayCard extends StatelessWidget {
  final AppTheme theme;
  final String title;
  final List<String> items;
  final bool Function(int) isChecked;
  final ValueChanged<int> onToggle;

  const _DayCard({
    required this.theme,
    required this.title,
    required this.items,
    required this.isChecked,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final type = AppType.of(context);
    final done = List.generate(items.length, isChecked).where((c) => c).length;

    return AppCard(
      theme: theme,
      cornerRadius: ResponsiveMetrics.of(context).primaryCardRadius,
      child: Material(
        color: Colors.transparent,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: TextStyle(
                        fontSize: type.callout,
                        fontWeight: FontWeight.bold,
                        color: theme.textColor,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    '$done/${items.length}',
                    style: TextStyle(
                      fontSize: type.callout,
                      fontWeight: FontWeight.w600,
                      color: theme.primaryAccentTextColor,
                    ),
                  ),
                ],
              ),
            ),
            for (int i = 0; i < items.length; i++)
              CheckboxListTile(
                value: isChecked(i),
                onChanged: (_) => onToggle(i),
                controlAffinity: ListTileControlAffinity.leading,
                activeColor: theme.primaryColor,
                checkColor: theme.onPrimaryColor,
                title: Text(
                  items[i],
                  style: TextStyle(
                    fontSize: type.callout,
                    color: theme.textColor,
                  ),
                ),
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

class _HijriAdjustmentCard extends StatelessWidget {
  final AppTheme theme;
  final int value;
  final ValueChanged<int> onChanged;

  const _HijriAdjustmentCard({
    required this.theme,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final type = AppType.of(context);

    return AppCard(
      theme: theme,
      cornerRadius: ResponsiveMetrics.of(context).primaryCardRadius,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.guideHijriAdjustTitle,
              style: TextStyle(
                fontSize: type.callout,
                fontWeight: FontWeight.bold,
                color: theme.textColor,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              l10n.guideHijriAdjustHint,
              style: TextStyle(
                fontSize: type.caption,
                color: theme.textColor.withValues(alpha: 0.7),
              ),
            ),
            const SizedBox(height: 12),
            // Числа со знаком читаются слева направо и в арабском, и в урду.
            Directionality(
              textDirection: TextDirection.ltr,
              child: Wrap(
                spacing: 8,
                children: [
                  for (final (option, label) in const [
                    (-1, '−1'),
                    (0, '0'),
                    (1, '+1'),
                  ])
                    ChoiceChip(
                      label: Text(label),
                      selected: value == option,
                      showCheckmark: false,
                      selectedColor: theme.primaryColor,
                      backgroundColor: theme.lightBackgroundColor,
                      side: BorderSide(color: theme.borderColor),
                      labelStyle: TextStyle(
                        fontSize: type.callout,
                        fontWeight: FontWeight.w600,
                        color: value == option
                            ? theme.onPrimaryColor
                            : theme.textColor,
                      ),
                      onSelected: (_) => onChanged(option),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
