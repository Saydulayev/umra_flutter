import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:umra_flutter/l10n/app_localizations.dart';
import '../models/app_theme.dart';
import '../providers/theme_provider.dart';
import '../utils/platform_icons.dart';
import '../utils/responsive_metrics.dart';
import '../widgets/common/reading_text.dart';
import '../widgets/common/step_column.dart';
import '../widgets/common/step_title_widget.dart';
import '../widgets/custom_toolbar.dart';

/// Порядок намаза-джаназа: правила, четыре такбира, таслим и формы дуа.
class JanazaPrayerScreen extends StatelessWidget {
  const JanazaPrayerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Provider.of<ThemeProvider>(context).selectedTheme;
    final l10n = AppLocalizations.of(context)!;
    final metrics = ResponsiveMetrics.of(context);
    final style = ReadingStyle.of(context);

    // Переводы стоят сразу под дуа с чертой слева, как в шагах умры.
    final content = StepColumn(
      children: [
        StepTitleWidget(text: l10n.basicRules),
        ReadingText(l10n.janazaBasicRules, withDuas: true),
        StepTitleWidget.section(text: l10n.firstTakbirTitle),
        ReadingText(l10n.firstTakbirText, withDuas: true),
        StepTitleWidget.section(text: l10n.secondTakbirTitle),
        ReadingText(l10n.secondTakbirText, withDuas: true),
        if (l10n.translateSecondTakbirText.isNotEmpty)
          ReadingText.quoted(l10n.translateSecondTakbirText),
        StepTitleWidget.section(text: l10n.thirdTakbirTitle),
        ReadingText(l10n.thirdTakbirText, withDuas: true),
        if (l10n.translateThirdTakbirText.isNotEmpty)
          ReadingText.quoted(l10n.translateThirdTakbirText),
        StepTitleWidget.section(text: l10n.fourthTakbirTitle),
        ReadingText(l10n.fourthTakbirText, withDuas: true),
        // Первая строка пояснения — его заголовок.
        if (l10n.fourthTakbirAdditionalInfo.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: ReadingText('📌 ${l10n.fourthTakbirAdditionalInfo}'),
          ),
        StepTitleWidget.section(text: l10n.taslimTitle),
        ReadingText(l10n.taslimText, withDuas: true),
        Padding(
          padding: const EdgeInsets.only(top: 16),
          child: _Disclosure(
            theme: theme,
            label: Text(l10n.duaVariationsTitle, style: style.section),
            child: ReadingText(l10n.duaVariationsText, withDuas: true),
          ),
        ),
      ],
    );

    return Scaffold(
      backgroundColor: theme.backgroundColor,
      appBar: AppBar(
        title: Text(
          l10n.titleJanazaGuide,
          style: TextStyle(fontWeight: FontWeight.w600, color: theme.textColor),
        ),
        backgroundColor: theme.backgroundColor,
        elevation: 0,
        iconTheme: IconThemeData(color: theme.primaryColor),
        actions: const [CustomToolbar()],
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
            child: content,
          ),
        ),
      ),
    );
  }
}

/// Строка, которая раскрывает текст под собой.
class _Disclosure extends StatefulWidget {
  final AppTheme theme;
  final Widget label;
  final Widget child;

  const _Disclosure({
    required this.theme,
    required this.label,
    required this.child,
  });

  @override
  State<_Disclosure> createState() => _DisclosureState();
}

class _DisclosureState extends State<_Disclosure> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Semantics(
        button: true,
        expanded: _expanded,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => setState(() => _expanded = !_expanded),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Row(
              children: [
                Expanded(child: widget.label),
                const SizedBox(width: 12),
                AnimatedRotation(
                  turns: _expanded ? 0.5 : 0,
                  duration: const Duration(milliseconds: 200),
                  child: Icon(
                    PlatformIcons.expandMore,
                    color: widget.theme.primaryAccentTextColor,
                    size: 22,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      AnimatedSize(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        alignment: Alignment.topCenter,
        child: _expanded
            ? Padding(
                padding: const EdgeInsets.only(top: 8),
                child: widget.child,
              )
            : const SizedBox(width: double.infinity),
      ),
    ],
  );
}
