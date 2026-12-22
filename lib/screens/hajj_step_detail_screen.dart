import 'package:flutter/material.dart';
import 'package:umra_flutter/l10n/app_localizations.dart';
import '../models/step_model.dart';
import '../widgets/custom_toolbar.dart';
import '../widgets/common/step_title_widget.dart';
import '../widgets/common/step_text_widget.dart';
import '../widgets/common/step_arabic_section.dart';
import '../widgets/common/step_note_widget.dart';
import '../widgets/common/content_pager.dart';
import '../widgets/common/step_column.dart';
import '../widgets/common/reading_text.dart';

class HajjStepDetailScreen extends StatelessWidget {
  final HajjStep step;

  const HajjStepDetailScreen({super.key, required this.step});

  static const _pages = HajjSteps.allSteps;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ContentPager(
      itemCount: _pages.length,
      initialIndex: _pages.indexWhere((s) => s.id == step.id),
      titleOf: (i) => _getLocalizedTitle(_pages[i].titleKey, l10n),
      eyebrowOf: (i) => '${l10n.stepPrefix} ${i + 1}/${_pages.length}',
      actionsOf: (_) => const [CustomToolbar()],
      contentBuilder: (_, i) => _buildContent(_pages[i].id, l10n),
    );
  }

  Widget _buildContent(String id, AppLocalizations l10n) {
    switch (id) {
      case 'hajj_tarwiyah':
        return _buildTarwiyahContent(l10n);
      case 'hajj_arafat':
        return _buildArafatContent(l10n);
      case 'hajj_nahr':
        return _buildNahrContent(l10n);
      case 'hajj_tashriq':
        return _buildTashriqContent(l10n);
      case 'hajj_wada':
        return _buildWadaContent(l10n);
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildTarwiyahContent(AppLocalizations l10n) {
    // По-арабски перевод повторял бы само дуа.
    final isArabic = l10n.localeName == 'ar';
    return StepColumn(
      children: [
        StepTitleWidget(text: l10n.preparation_before_ihram_title),
        StepTextWidget(text: l10n.preparation_before_ihram_text),
        StepTitleWidget.section(text: l10n.hajj_step1_ihram_title),
        StepTextWidget(text: l10n.hajj_step1_ihram_text),
        StepArabicSection(
          arabicText: l10n.hajj_step1_ihram_arabic,
          audioFileName: '14',
        ),
        StepTextWidget(
          text: l10n.hajj_step1_ihram_transliteration,
          lead: ReadingLead.transliteration,
        ),
        StepTextWidget(
          text: l10n.hajj_step1_ihram_translation,
          lead: ReadingLead.translation,
        ),
        StepArabicSection(
          arabicText: l10n.hajj_step1_ihram_dua_arabic,
          audioFileName: '15',
        ),
        StepTextWidget(
          text: l10n.hajj_step1_ihram_dua_transliteration,
          lead: ReadingLead.transliteration,
        ),
        if (!isArabic)
          StepTextWidget(
            text: l10n.hajj_step1_ihram_dua_translation,
            lead: ReadingLead.translation,
          ),
        StepTitleWidget.section(text: l10n.hajj_step1_talbiyah_title),
        StepTextWidget(text: l10n.hajj_step1_talbiyah_text),
        StepArabicSection(
          arabicText: l10n.hajj_step1_talbiyah_arabic,
          audioFileName: '3',
        ),
        StepTextWidget(
          text: l10n.hajj_step1_talbiyah_transliteration,
          lead: ReadingLead.transliteration,
        ),
        if (!isArabic)
          StepTextWidget(
            text: l10n.hajj_step1_talbiyah_translation,
            lead: ReadingLead.translation,
          ),
        StepTitleWidget.section(text: l10n.hajj_step1_mina_title),
        StepTextWidget(text: l10n.hajj_step1_mina_text),
        StepTitleWidget.section(text: l10n.step1ConditioningHajj),
        StepTextWidget(text: l10n.step1ConditioningHajjText),
        StepArabicSection(
          arabicText: l10n.step1ConditioningHajjArabic,
          audioFileName: '5',
        ),
        StepTextWidget(
          text: l10n.step1IhramText1,
          lead: ReadingLead.transliteration,
        ),
      ],
    );
  }

  Widget _buildArafatContent(AppLocalizations l10n) {
    // По-арабски перевод повторял бы само дуа.
    final isArabic = l10n.localeName == 'ar';
    return StepColumn(
      children: [
        StepTitleWidget(text: l10n.hajj_step2_arafat_title),
        StepTextWidget(text: l10n.hajj_step2_arafat_text),
        StepTitleWidget.section(text: l10n.hajj_step2_standing_title),
        StepTextWidget(text: l10n.hajj_step2_standing_text),
        StepArabicSection(
          arabicText: l10n.hajj_step2_dua_arabic,
          audioFileName: '16',
        ),
        StepTextWidget(
          text: l10n.hajj_step2_dua_transliteration,
          lead: ReadingLead.transliteration,
        ),
        if (!isArabic)
          StepTextWidget(
            text: l10n.hajj_step2_dua_translation,
            lead: ReadingLead.translation,
          ),
        StepNoteWidget(text: l10n.guideNoteArafat),
        StepTitleWidget.section(text: l10n.hajj_step2_muzdalifah_title),
        StepTextWidget(text: l10n.hajj_step2_muzdalifah_text),
        StepTitleWidget.section(text: l10n.hajj_step2_night_title),
        StepTextWidget(text: l10n.hajj_step2_night_text),
        StepNoteWidget(text: l10n.guideNoteMuzdalifah),
      ],
    );
  }

  Widget _buildNahrContent(AppLocalizations l10n) {
    return StepColumn(
      children: [
        StepTitleWidget(text: l10n.hajj_step3_fajr_title),
        StepTextWidget(text: l10n.hajj_step3_fajr_text),
        StepTitleWidget.section(text: l10n.hajj_step3_mashaar_title),
        StepTextWidget(text: l10n.hajj_step3_mashaar_text),
        StepTitleWidget.section(text: l10n.hajj_step3_mina_title),
        StepTextWidget(text: l10n.hajj_step3_mina_text),
        StepTitleWidget.section(text: l10n.hajj_step3_jamarat_title),
        StepTextWidget(text: l10n.hajj_step3_jamarat_text),
        StepNoteWidget(text: l10n.guideNoteStoning),
        StepTitleWidget.section(text: l10n.hajj_step3_partial_exit_title),
        StepTextWidget(text: l10n.hajj_step3_partial_exit_text),
        StepTitleWidget.section(text: l10n.hajj_step3_sacrifice_title),
        StepTextWidget(text: l10n.hajj_step3_sacrifice_text),
        StepNoteWidget(text: l10n.guideNoteSacrifice),
        StepTitleWidget.section(text: l10n.hajj_step3_shaving_title),
        StepTextWidget(text: l10n.hajj_step3_shaving_text),
        StepTitleWidget.section(text: l10n.hajj_step3_tawaf_title),
        StepTextWidget(text: l10n.hajj_step3_tawaf_text),
        StepNoteWidget(text: l10n.guideNoteOrder),
        StepTitleWidget.section(text: l10n.hajj_step3_attention_title),
        StepTextWidget(text: l10n.hajj_step3_attention_text),
        StepNoteWidget(text: l10n.guideNoteReturnIhram),
        StepTitleWidget.section(text: l10n.hajj_step3_full_exit_title),
        StepTextWidget(text: l10n.hajj_step3_full_exit_text),
        StepTitleWidget.section(text: l10n.hajj_step3_return_title),
        StepTextWidget(text: l10n.hajj_step3_return_text),
      ],
    );
  }

  Widget _buildTashriqContent(AppLocalizations l10n) {
    return StepColumn(
      children: [
        StepTitleWidget(text: l10n.hajj_step4_stay_title),
        StepTextWidget(text: l10n.hajj_step4_stay_text),
        StepTitleWidget.section(text: l10n.hajj_step4_jamarat_title),
        StepTextWidget(text: l10n.hajj_step4_jamarat_text),
        StepNoteWidget(text: l10n.guideNoteTashriq),
      ],
    );
  }

  Widget _buildWadaContent(AppLocalizations l10n) {
    return StepColumn(
      children: [
        StepTitleWidget(text: l10n.hajj_step5_title),
        StepTextWidget(text: l10n.hajj_step5_farewell_text),
        StepNoteWidget(text: l10n.guideNoteFarewell),
      ],
    );
  }

  String _getLocalizedTitle(String key, AppLocalizations l10n) {
    switch (key) {
      case 'hajjTarwiyahTitle':
        return l10n.hajjTarwiyahTitle;
      case 'hajjArafatTitle':
        return l10n.hajjArafatTitle;
      case 'hajjNahrTitle':
        return l10n.hajjNahrTitle;
      case 'hajjTashriqTitle':
        return l10n.hajjTashriqTitle;
      case 'hajjWadaTitle':
        return l10n.hajjWadaTitle;
      default:
        return key;
    }
  }
}
