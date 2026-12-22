import 'package:flutter/material.dart';
import '../../widgets/arabic_text_widget.dart';
import '../../widgets/player_widget.dart';

/// Арабский текст дуа и, если есть запись, плеер в той же карточке.
class StepArabicSection extends StatelessWidget {
  final String arabicText;
  final String? audioFileName;

  const StepArabicSection({
    super.key,
    required this.arabicText,
    this.audioFileName,
  });

  @override
  Widget build(BuildContext context) {
    final audio = audioFileName;
    // Родительский экран уже задаёт горизонтальный отступ (stepDetailHPad),
    // поэтому карточка не добавляет свой — иначе арабский блок оказывался
    // уже текста абзацев.
    return ArabicTextWidget(
      text: arabicText.trim(),
      addHorizontalPadding: false,
      footer: audio == null ? null : PlayerWidget(fileName: audio),
    );
  }
}
