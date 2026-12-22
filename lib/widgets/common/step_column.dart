import 'package:flutter/material.dart';

import 'step_text_widget.dart';
import 'step_title_widget.dart';

/// Содержимое шага с единым ритмом отступов: 16 между блоками и 32 перед
/// новым разделом. Пустые тексты пропускаются — в арабском переводе нет
/// транслитерации, и на её месте не должно быть пустоты.
class StepColumn extends StatelessWidget {
  final List<Widget> children;

  const StepColumn({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    final visible = children
        .where((w) => !(w is StepTextWidget && w.text.trim().isEmpty))
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (int i = 0; i < visible.length; i++) ...[
          if (i > 0) SizedBox(height: _isSection(visible[i]) ? 32 : 16),
          visible[i],
        ],
      ],
    );
  }

  static bool _isSection(Widget widget) =>
      widget is StepTitleWidget && widget.isSection;
}
