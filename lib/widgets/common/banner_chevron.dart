import 'package:flutter/material.dart';

import '../../utils/platform_icons.dart';

/// Стрелка «›» (и, если задан [count], число рядом) для строки с иллюстрацией.
///
/// Белая стрелка прямо на картинке теряется на светлых местах (мрамор,
/// страница книги), поэтому она лежит на полупрозрачной тёмной подложке —
/// читается на любом фоне, а саму иллюстрацию затемнять не нужно.
class BannerChevron extends StatelessWidget {
  final int? count;
  final TextStyle? countStyle;

  const BannerChevron({super.key, this.count, this.countStyle});

  @override
  Widget build(BuildContext context) {
    final chevron = Icon(
      PlatformIcons.chevronRight,
      color: Colors.white,
      size: 16,
    );

    return DecoratedBox(
      decoration: ShapeDecoration(
        color: Colors.black.withValues(alpha: 0.38),
        shape: const StadiumBorder(),
      ),
      child: count == null
          ? SizedBox(width: 30, height: 30, child: Center(child: chevron))
          : Padding(
              padding: const EdgeInsetsDirectional.only(
                start: 10,
                end: 6,
                top: 5,
                bottom: 5,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '$count',
                    style: (countStyle ?? const TextStyle()).copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      height: 1.1,
                    ),
                  ),
                  const SizedBox(width: 2),
                  chevron,
                ],
              ),
            ),
    );
  }
}
