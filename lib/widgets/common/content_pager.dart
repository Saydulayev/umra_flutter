import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:umra_flutter/l10n/app_localizations.dart';

import '../../models/app_theme.dart';
import '../../providers/theme_provider.dart';
import '../../theme/app_type.dart';
import '../../utils/platform_icons.dart';
import '../../utils/responsive_metrics.dart';
import 'page_dots_indicator.dart';

/// Экран со страницами, которые листают вбок: шаги умры, дни хаджа, дуа.
///
/// Листать можно тремя способами: свайпом, кнопками в конце страницы и — для
/// скринридера — жестами «больше/меньше» на точках внизу.
class ContentPager extends StatefulWidget {
  final int itemCount;
  final int initialIndex;
  final String Function(int index) titleOf;

  /// Заголовок панели, если он один на все страницы. Иначе — [titleOf].
  final String? barTitle;

  /// Метка над содержимым: «Шаг 2/7».
  final String Function(int index)? eyebrowOf;
  final List<Widget> Function(int index) actionsOf;
  final Widget Function(BuildContext context, int index) contentBuilder;

  const ContentPager({
    super.key,
    required this.itemCount,
    required this.initialIndex,
    required this.titleOf,
    required this.actionsOf,
    required this.contentBuilder,
    this.eyebrowOf,
    this.barTitle,
  });

  @override
  State<ContentPager> createState() => _ContentPagerState();
}

class _ContentPagerState extends State<ContentPager> {
  late int _index = widget.initialIndex.clamp(0, widget.itemCount - 1);
  late final PageController _controller = PageController(initialPage: _index);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Длинный ряд точек ничего не говорит: там место показывает «3/15».
  bool get _showsDots => widget.itemCount > 1 && widget.itemCount <= 10;

  void _goTo(int index) {
    if (index < 0 || index >= widget.itemCount) return;
    if (MediaQuery.of(context).disableAnimations) {
      _controller.jumpToPage(index);
      return;
    }
    _controller.animateToPage(
      index,
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeInOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Provider.of<ThemeProvider>(context).selectedTheme;
    return Scaffold(
      backgroundColor: theme.backgroundColor,
      appBar: AppBar(
        title: Text(
          widget.barTitle ?? widget.titleOf(_index),
          style: TextStyle(fontWeight: FontWeight.w600, color: theme.textColor),
        ),
        backgroundColor: theme.backgroundColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: IconThemeData(color: theme.primaryColor),
        actions: widget.actionsOf(_index),
      ),
      body: Stack(
        children: [
          PageView.builder(
            controller: _controller,
            itemCount: widget.itemCount,
            onPageChanged: (i) => setState(() => _index = i),
            itemBuilder: (context, i) => _buildPage(context, i, theme),
          ),
          if (_showsDots)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: PageDotsIndicator(
                count: widget.itemCount,
                currentIndex: _index,
                theme: theme,
                onSelect: _goTo,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPage(BuildContext context, int i, AppTheme theme) {
    final metrics = ResponsiveMetrics.of(context);
    final eyebrow = widget.eyebrowOf?.call(i);
    return SingleChildScrollView(
      padding: EdgeInsets.only(
        top: 12,
        bottom:
            MediaQuery.of(context).viewPadding.bottom +
            (_showsDots ? PageDotsIndicator.reservedHeight : 24),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: metrics.contentMaxWidth),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: metrics.stepDetailHPad),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (eyebrow != null) ...[
                  Text(
                    eyebrow,
                    style: TextStyle(
                      fontSize: AppType.of(context).caption,
                      fontWeight: FontWeight.w600,
                      color: theme.primaryAccentTextColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                ],
                widget.contentBuilder(context, i),
                if (widget.itemCount > 1) ...[
                  const SizedBox(height: 32),
                  _PageLinks(
                    theme: theme,
                    previous: i > 0 ? widget.titleOf(i - 1) : null,
                    next: i < widget.itemCount - 1
                        ? widget.titleOf(i + 1)
                        : null,
                    onPrevious: () => _goTo(i - 1),
                    onNext: () => _goTo(i + 1),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Кнопки в конце страницы: назад — стрелка, вперёд — с названием.
class _PageLinks extends StatelessWidget {
  final AppTheme theme;
  final String? previous;
  final String? next;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  const _PageLinks({
    required this.theme,
    required this.previous,
    required this.next,
    required this.onPrevious,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final previous = this.previous;
    final next = this.next;
    return Row(
      children: [
        // На последней странице «назад» занимает всю ширину.
        if (previous != null && next != null) ...[
          Tooltip(
            message: '${l10n.previousString}: $previous',
            child: _surface(
              context,
              onTap: onPrevious,
              filled: false,
              child: SizedBox.square(
                dimension: 60,
                child: Icon(
                  PlatformIcons.chevronLeft,
                  size: 22,
                  color: theme.textColor,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
        ],
        Expanded(
          child: next != null
              ? _surface(
                  context,
                  onTap: onNext,
                  filled: true,
                  child: _label(
                    context,
                    caption: l10n.nextString,
                    title: next,
                    color: theme.onPrimaryColor,
                    isNext: true,
                  ),
                )
              : _surface(
                  context,
                  onTap: onPrevious,
                  filled: false,
                  child: _label(
                    context,
                    caption: l10n.previousString,
                    title: previous!,
                    color: theme.textColor,
                    isNext: false,
                  ),
                ),
        ),
      ],
    );
  }

  Widget _surface(
    BuildContext context, {
    required VoidCallback onTap,
    required bool filled,
    required Widget child,
  }) {
    final radius = BorderRadius.circular(18);
    return Material(
      color: filled ? theme.primaryColor : theme.lightBackgroundColor,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: filled ? BorderSide.none : BorderSide(color: theme.borderColor),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(onTap: onTap, child: child),
    );
  }

  Widget _label(
    BuildContext context, {
    required String caption,
    required String title,
    required Color color,
    required bool isNext,
  }) {
    final type = AppType.of(context);
    final chevron = Icon(
      isNext ? PlatformIcons.chevronRight : PlatformIcons.chevronLeft,
      size: 20,
      color: color,
    );
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 60),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        child: Row(
          children: [
            if (!isNext) ...[chevron, const SizedBox(width: 12)],
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    caption,
                    style: TextStyle(
                      fontSize: type.scaled(13),
                      color: color.withValues(alpha: 0.85),
                    ),
                  ),
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: type.callout,
                      fontWeight: FontWeight.w600,
                      color: color,
                    ),
                  ),
                ],
              ),
            ),
            if (isNext) ...[const SizedBox(width: 12), chevron],
          ],
        ),
      ),
    );
  }
}
