import 'package:flutter/material.dart';

import 'reading_text.dart';

/// Текст шага. [lead] задают там, где текст стоит под арабским дуа и
/// начинается с транслитерации или перевода.
class StepTextWidget extends StatelessWidget {
  final String text;
  final ReadingLead lead;

  const StepTextWidget({
    super.key,
    required this.text,
    this.lead = ReadingLead.none,
  });

  @override
  Widget build(BuildContext context) => ReadingText(text, lead: lead);
}
