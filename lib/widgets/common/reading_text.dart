import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/app_theme.dart';
import '../../providers/font_provider.dart';
import '../../providers/theme_provider.dart';
import '../../theme/app_fonts.dart';
import '../../utils/platform_icons.dart';
import '../../utils/reading_blocks.dart';
import '../../utils/responsive_metrics.dart';
import '../arabic_text_widget.dart';

export '../../utils/reading_blocks.dart' show ReadingLead;

/// Размеры и начертания для длинных текстов: шрифт и размер, выбранные
/// пользователем, и межстрочный интервал под письменность.
class ReadingStyle {
  final FontProvider fonts;
  final ResponsiveMetrics metrics;
  final AppTheme theme;
  final bool arabicScript;

  const ReadingStyle._({
    required this.fonts,
    required this.metrics,
    required this.theme,
    required this.arabicScript,
  });

  factory ReadingStyle.of(BuildContext context) => ReadingStyle._(
    fonts: Provider.of<FontProvider>(context),
    metrics: ResponsiveMetrics.of(context),
    theme: Provider.of<ThemeProvider>(context).selectedTheme,
    arabicScript: AppFonts.usesArabicScript(
      Localizations.localeOf(context).languageCode,
    ),
  );

  double get _scale => fonts.readingScale;
  double get lineHeight => arabicScript ? 1.7 : 1.5;

  TextStyle get body => fonts
      .getTextStyle(
        fontSize: metrics.bodyFontSize * _scale,
        color: theme.textColor,
      )
      .copyWith(height: lineHeight);

  TextStyle get transliteration => body.copyWith(
    fontStyle: arabicScript ? FontStyle.normal : FontStyle.italic,
    color: theme.textColor.withValues(alpha: 0.75),
  );

  TextStyle get reference => TextStyle(
    fontSize: metrics.bodyFontSize * _scale * 0.82,
    color: theme.textColor.withValues(alpha: 0.65),
  );

  TextStyle get footnote => body.copyWith(
    fontSize: metrics.captionFontSize * _scale,
    color: theme.textColor.withValues(alpha: 0.65),
  );

  /// Заголовок страницы.
  TextStyle get title => fonts
      .getTextStyle(
        fontSize: metrics.stepTitleFontSize * _scale,
        fontWeight: FontWeight.bold,
        color: theme.textColor,
      )
      .copyWith(height: 1.25);

  /// Заголовок раздела внутри страницы.
  TextStyle get section => title.copyWith(
    fontSize: (metrics.sectionTitleFontSize + 1) * _scale,
    height: 1.3,
  );
}

/// Длинный текст, разложенный на блоки: заголовки, списки с висячим
/// отступом, переводы дуа с чертой слева, приглушённые ссылки на источники.
class ReadingText extends StatelessWidget {
  final String text;
  final ReadingLead lead;

  /// Текст с дуа внутри: короткие арабские строки тоже идут карточками, а
  /// абзац после них — транслитерация.
  final bool withDuas;

  /// Весь текст — перевод: черта слева идёт вдоль всех абзацев.
  final bool quoted;

  const ReadingText(
    this.text, {
    super.key,
    this.lead = ReadingLead.none,
    this.withDuas = false,
  }) : quoted = false;

  const ReadingText.quoted(this.text, {super.key})
    : lead = ReadingLead.none,
      withDuas = false,
      quoted = true;

  @override
  Widget build(BuildContext context) {
    final style = ReadingStyle.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final blocks = parseReadingBlocks(
      text,
      // По-арабски под дуа сразу идут указания, а в урду нет транслитерации:
      // переводы там стоят в «ёлочках» и распознаются сами.
      lead: switch (language) {
        'ar' => ReadingLead.none,
        'ur' when lead == ReadingLead.transliteration => ReadingLead.none,
        _ => lead,
      },
      withDuas: withDuas,
      transliterated: withDuas && !style.arabicScript,
    );

    if (quoted) {
      return _quote(
        style,
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (int i = 0; i < blocks.length; i++)
              Padding(
                padding: EdgeInsets.only(
                  top: i == 0 ? 0 : (blocks[i].continues ? 6 : 14),
                ),
                child: _rich(blocks[i].text, style.body, style),
              ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (int i = 0; i < blocks.length; i++)
          Padding(
            padding: EdgeInsets.only(
              top: i == 0 ? 0 : _gap(blocks[i - 1], blocks[i]),
            ),
            child: _block(blocks[i], style, MediaQuery.textScalerOf(context)),
          ),
      ],
    );
  }

  Widget _quote(ReadingStyle style, Widget child) => Container(
    padding: const EdgeInsetsDirectional.only(start: 12),
    decoration: BoxDecoration(
      border: BorderDirectional(
        start: BorderSide(
          color: style.theme.primaryColor.withValues(alpha: 0.55),
          width: 3,
        ),
      ),
    ),
    child: child,
  );

  double _gap(ReadingBlock previous, ReadingBlock block) {
    if (block.kind == ReadingBlockKind.heading) return 28;
    if (block.kind == ReadingBlockKind.footnote) return 28;
    if (block.kind == ReadingBlockKind.subheading) return 24;
    if (previous.kind == ReadingBlockKind.heading) return 12;
    if (block.kind == ReadingBlockKind.callout ||
        previous.kind == ReadingBlockKind.callout) {
      return 16;
    }
    if (block.kind == ReadingBlockKind.arabic ||
        previous.kind == ReadingBlockKind.arabic) {
      return 16;
    }
    if (block.kind == ReadingBlockKind.bullet ||
        block.kind == ReadingBlockKind.numbered) {
      return 10;
    }
    return block.continues ? 6 : 14;
  }

  Widget _block(ReadingBlock block, ReadingStyle style, TextScaler scaler) {
    final theme = style.theme;
    return switch (block.kind) {
      ReadingBlockKind.heading => _NumberedHeading(block: block, style: style),
      ReadingBlockKind.arabic => ArabicTextWidget(
        text: block.text,
        addHorizontalPadding: false,
      ),
      ReadingBlockKind.subheading => _rich(
        block.text,
        style.body.copyWith(fontWeight: FontWeight.w700),
        style,
      ),
      // Та же подложка и значок, что у карточки «Важно знать».
      ReadingBlockKind.callout => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: theme.primaryColor.withValues(
            alpha: theme.isDark ? 0.14 : 0.08,
          ),
          borderRadius: BorderRadius.circular(
            style.metrics.secondaryCardRadius,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 3),
              child: Icon(
                PlatformIcons.info,
                size: 20,
                color: theme.primaryAccentTextColor,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(child: _rich(block.text, style.body, style)),
          ],
        ),
      ),
      ReadingBlockKind.bullet => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ExcludeSemantics(child: _marker('•', scaler.scale(18), style)),
          Expanded(child: _rich(block.text, style.body, style)),
        ],
      ),
      ReadingBlockKind.numbered => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _marker(
            '${block.number}.',
            scaler.scale(style.body.fontSize! * 1.5),
            style,
          ),
          Expanded(child: _labelled(block.text, style)),
        ],
      ),
      ReadingBlockKind.transliteration => _rich(
        block.text,
        style.transliteration,
        style,
      ),
      ReadingBlockKind.quote => _quote(
        style,
        _rich(block.text, style.body, style),
      ),
      ReadingBlockKind.footnote => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Divider(height: 1, thickness: 0.5, color: theme.borderColor),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Icon(
                  PlatformIcons.book,
                  size: 18,
                  color: style.footnote.color,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(bindTypography(block.text), style: style.footnote),
              ),
            ],
          ),
        ],
      ),
      ReadingBlockKind.paragraph => _rich(block.text, style.body, style),
    };
  }

  /// Ширина приходит уже с учётом крупного шрифта телефона: иначе точка после
  /// номера не помещается и уходит на строку ниже.
  Widget _marker(String text, double width, ReadingStyle style) => SizedBox(
    width: width,
    child: Text(
      text,
      style: style.body.copyWith(color: style.theme.primaryAccentTextColor),
    ),
  );

  static final _label = RegExp(r'^[^:]{2,24}:(?= )');

  /// Пункт «Таваф: семь кругов…» — слово до двоеточия выделено жирным.
  Widget _labelled(String text, ReadingStyle style) {
    final label = _label.stringMatch(text);
    if (label == null) return _rich(text, style.body, style);
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: bindTypography(label),
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          TextSpan(text: bindTypography(text.substring(label.length))),
        ],
      ),
      style: style.body,
    );
  }

  /// Текст, в котором ссылки на источники мельче и бледнее основного.
  Widget _rich(String text, TextStyle base, ReadingStyle style) {
    final spans = <InlineSpan>[];
    int from = 0;
    for (final match in sourceReference.allMatches(text)) {
      spans.add(
        TextSpan(text: bindTypography(text.substring(from, match.start))),
      );
      spans.add(
        TextSpan(text: bindReference(match[0]!), style: style.reference),
      );
      from = match.end;
    }
    if (spans.isEmpty) return Text(bindTypography(text), style: base);
    spans.add(TextSpan(text: bindTypography(text.substring(from))));
    return Text.rich(TextSpan(children: spans), style: base);
  }
}

class _NumberedHeading extends StatelessWidget {
  final ReadingBlock block;
  final ReadingStyle style;

  const _NumberedHeading({required this.block, required this.style});

  @override
  Widget build(BuildContext context) {
    final theme = style.theme;
    final size = style.section.fontSize! * 1.4;
    return Semantics(
      header: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            constraints: BoxConstraints(minWidth: size, minHeight: size),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: theme.primaryColor.withValues(
                alpha: theme.isDark ? 0.20 : 0.12,
              ),
              shape: BoxShape.circle,
            ),
            child: Text(
              block.number!,
              textScaler: TextScaler.noScaling,
              style: TextStyle(
                fontSize: size * 0.5,
                fontWeight: FontWeight.w700,
                color: theme.primaryAccentTextColor,
                height: 1,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(top: size * 0.03),
              child: Text(bindTypography(block.text), style: style.section),
            ),
          ),
        ],
      ),
    );
  }
}
