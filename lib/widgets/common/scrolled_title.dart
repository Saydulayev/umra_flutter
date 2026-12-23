import 'package:flutter/material.dart';

import '../../models/app_theme.dart';
import '../../theme/app_type.dart';

/// Заголовок панели вкладки: появляется, когда крупный заголовок в начале
/// страницы ушёл под панель, — как large title в iOS.
///
/// Следит за [PrimaryScrollController] вкладки: его задаёт HomeScreen.
class ScrolledTitle extends StatelessWidget {
  final String text;
  final AppTheme theme;

  const ScrolledTitle({super.key, required this.text, required this.theme});

  /// Прокрутка, при которой крупный заголовок уже почти не виден.
  static const double _threshold = 36;

  @override
  Widget build(BuildContext context) {
    final controller = PrimaryScrollController.maybeOf(context);
    final title = Text(
      text,
      style: TextStyle(
        color: theme.textColor,
        fontWeight: FontWeight.w600,
        fontSize: AppType.of(context).callout,
      ),
    );
    if (controller == null) return const SizedBox.shrink();
    return ListenableBuilder(
      listenable: controller,
      builder: (_, child) {
        final visible =
            controller.positions.length == 1 &&
            controller.position.hasPixels &&
            controller.position.pixels > _threshold;
        // Скринридер читает один заголовок — крупный, пока он на экране.
        return ExcludeSemantics(
          excluding: !visible,
          child: AnimatedOpacity(
            opacity: visible ? 1 : 0,
            duration: const Duration(milliseconds: 180),
            child: child,
          ),
        );
      },
      child: title,
    );
  }
}
