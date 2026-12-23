import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/app_theme.dart';
import '../../providers/theme_provider.dart';
import '../../theme/app_type.dart';
import '../../utils/responsive_metrics.dart';
import 'page_dots_indicator.dart';

/// Экран со страницами, которые листают вбок: шаги умры, дни хаджа, дуа.
///
/// Листают свайпом, а со скринридером — жестами «больше/меньше» на точках внизу.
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
              ],
            ),
          ),
        ),
      ),
    );
  }
}
