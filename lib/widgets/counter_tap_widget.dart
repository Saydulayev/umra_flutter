import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../utils/platform_icons.dart';
import 'package:umra_flutter/l10n/app_localizations.dart';
import '../providers/theme_provider.dart';
import '../repositories/preferences_repository.dart';
import '../widgets/app_card.dart';
import '../widgets/common/confirm_dialog.dart';
import '../theme/app_type.dart';
import '../utils/responsive_metrics.dart';

/// Счётчик кругов тавафа / проходов сая (0..7) в одну строку: кнопка «+»,
/// название с числом, полоска из семи частей и сброс. Раскладка повторяет
/// плеер, который стоит прямо над ним.
///
/// - тап по любому месту карточки = +1 (во время тавафа удобнее, чем целиться
///   в кнопку одной рукой в толпе); кнопки перехватывают свои тапы сами;
/// - сброс — только через подтверждение: случайный тап на 6-м круге не должен
///   стирать прогресс;
/// - цвета на акцентных заливках — через контрастные токены темы
///   (onPrimaryColor/onSecondaryColor), см. app_theme.dart.
class CounterTapWidget extends StatefulWidget {
  final String prefsKey;
  final String titleString;

  /// Что считаем («Круг:») — для скринридера.
  final String labelString;
  final String finishedString;

  const CounterTapWidget({
    super.key,
    required this.prefsKey,
    required this.titleString,
    required this.labelString,
    required this.finishedString,
  });

  @override
  State<CounterTapWidget> createState() => _CounterTapWidgetState();
}

class _CounterTapWidgetState extends State<CounterTapWidget> {
  static const int _target = 7;

  final _prefsRepo = PreferencesRepository();
  int _counter = 0;

  @override
  void initState() {
    super.initState();
    _loadCounter();
  }

  Future<void> _loadCounter() async {
    final loaded = await _prefsRepo.getInt(widget.prefsKey) ?? 0;
    if (mounted) setState(() => _counter = loaded);
  }

  Future<void> _saveCounter(int value) async {
    await _prefsRepo.setInt(widget.prefsKey, value);
  }

  Future<void> _increment() async {
    if (_counter >= _target) return;
    setState(() => _counter++);
    await _saveCounter(_counter);
    // Завершение — ощутимо сильнее обычного шага.
    if (_counter == _target) {
      HapticFeedback.heavyImpact();
    } else {
      HapticFeedback.lightImpact();
    }
  }

  Future<void> _confirmReset() async {
    if (_counter == 0) return;
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.counterResetConfirmTitle,
      actionLabel: l10n.resetString,
    );
    if (confirmed) await _reset();
  }

  Future<void> _reset() async {
    if (_counter == 0) return;
    setState(() => _counter = 0);
    await _saveCounter(0);
    HapticFeedback.selectionClick();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Provider.of<ThemeProvider>(context).selectedTheme;
    final l10n = AppLocalizations.of(context)!;
    final metrics = ResponsiveMetrics.of(context);
    final type = AppType.of(context);

    final isCompleted = _counter >= _target;
    final fillColor = isCompleted ? theme.secondaryColor : theme.primaryColor;
    final onFillColor = isCompleted
        ? theme.onSecondaryColor
        : theme.onPrimaryColor;
    final buttonSize = metrics.isTablet ? 60.0 : 52.0;
    final titleStyle = TextStyle(
      fontSize: type.callout,
      fontWeight: FontWeight.w600,
      color: isCompleted ? theme.goldAccentTextColor : theme.textColor,
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      // Из semantics тап по карточке исключён: действие озвучивает кнопка «+».
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: isCompleted ? null : _increment,
        excludeFromSemantics: true,
        child: AppCard(
          theme: theme,
          cornerRadius: metrics.arabicCardRadius,
          shadows: [
            BoxShadow(
              color: theme.cardShadowColor,
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: metrics.arabicContentPadding,
              vertical: 12,
            ),
            child: Row(
              children: [
                Semantics(
                  button: true,
                  enabled: !isCompleted,
                  label: l10n.addString,
                  child: Material(
                    color: fillColor,
                    shape: const CircleBorder(),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: isCompleted ? null : _increment,
                      child: SizedBox.square(
                        dimension: buttonSize,
                        child: Icon(
                          isCompleted
                              ? PlatformIcons.check
                              : PlatformIcons.plus,
                          color: onFillColor,
                          size: buttonSize * 0.46,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  // liveRegion: скринридер озвучивает каждое изменение —
                  // можно считать круги не глядя на экран.
                  child: Semantics(
                    container: true,
                    liveRegion: true,
                    excludeSemantics: true,
                    label: isCompleted
                        ? widget.finishedString
                        : '${widget.titleString}. ${widget.labelString}',
                    value: '$_counter/$_target',
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                isCompleted
                                    ? widget.finishedString
                                    : widget.titleString,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: titleStyle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text.rich(
                              TextSpan(
                                text: '$_counter',
                                children: [
                                  TextSpan(
                                    text: '/$_target',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w500,
                                      color: theme.secondaryTextColor,
                                    ),
                                  ),
                                ],
                              ),
                              textDirection: TextDirection.ltr,
                              style: titleStyle.copyWith(
                                fontWeight: FontWeight.w700,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          spacing: 4,
                          children: [
                            for (var i = 0; i < _target; i++)
                              Expanded(
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 250),
                                  height: 5,
                                  decoration: BoxDecoration(
                                    color: i < _counter
                                        ? fillColor
                                        : theme.primaryColor.withValues(
                                            alpha: 0.20,
                                          ),
                                    borderRadius: BorderRadius.circular(2.5),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                IconButton(
                  tooltip: l10n.resetString,
                  onPressed: _counter == 0 ? null : _confirmReset,
                  color: theme.textColor.withValues(alpha: 0.65),
                  disabledColor: theme.textColor.withValues(alpha: 0.25),
                  icon: Icon(PlatformIcons.refresh, size: 20),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
