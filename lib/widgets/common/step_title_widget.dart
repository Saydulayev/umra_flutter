import 'package:flutter/material.dart';

import 'reading_text.dart';

/// Заголовок шага; [StepTitleWidget.section] — заголовок раздела внутри него.
class StepTitleWidget extends StatelessWidget {
  final String text;
  final bool isSection;

  const StepTitleWidget({super.key, required this.text}) : isSection = false;

  const StepTitleWidget.section({super.key, required this.text})
    : isSection = true;

  @override
  Widget build(BuildContext context) {
    final style = ReadingStyle.of(context);
    return Semantics(
      header: true,
      child: Text(text.trim(), style: isSection ? style.section : style.title),
    );
  }
}
