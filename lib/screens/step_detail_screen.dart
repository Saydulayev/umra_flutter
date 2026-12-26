import 'package:flutter/material.dart';
import 'package:umra_flutter/l10n/app_localizations.dart';
import '../models/step_model.dart';
import '../widgets/counter_tap_widget.dart';
import '../widgets/custom_toolbar.dart';
import '../widgets/arabic_text_widget.dart';
import '../widgets/common/step_title_widget.dart';
import '../widgets/common/step_note_widget.dart';
import '../widgets/common/step_text_widget.dart';
import '../widgets/common/step_arabic_section.dart';
import '../screens/useful_info_screen.dart';
import '../widgets/common/content_pager.dart';
import '../widgets/common/step_column.dart';
import '../widgets/common/reading_text.dart';

class StepDetailScreen extends StatelessWidget {
  final UmraStep step;

  const StepDetailScreen({super.key, required this.step});

  static final _pages = UmraSteps.allSteps
      .where((s) => s.id != 'useful')
      .toList();

  @override
  Widget build(BuildContext context) {
    if (step.id == 'useful') return const UsefulInfoScreen();

    final l10n = AppLocalizations.of(context)!;
    return ContentPager(
      itemCount: _pages.length,
      initialIndex: _pages.indexWhere((s) => s.id == step.id),
      titleOf: (i) => _getLocalizedTitle(_pages[i].titleKey, l10n),
      actionsOf: (_) => const [CustomToolbar()],
      contentBuilder: (_, i) => _buildContent(_pages[i].id, l10n),
    );
  }

  Widget _buildContent(String id, AppLocalizations l10n) {
    switch (id) {
      case 'step1':
        return _buildStep1Content(l10n);
      case 'step2':
        return _buildStep2Content(l10n);
      case 'step3':
        return _buildStep3Content(l10n);
      case 'step4':
        return _buildStep4Content(l10n);
      case 'step5':
        return _buildStep5Content(l10n);
      case 'step6':
        return _buildStep6Content(l10n);
      case 'step7':
        return _buildStep7Content(l10n);
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildStep1Content(AppLocalizations l10n) {
    return StepColumn(
      children: [
        StepTitleWidget(text: l10n.preparation_before_ihram_title),
        StepTextWidget(text: l10n.preparation_before_ihram_text),
        StepTitleWidget.section(text: l10n.step1EnterIhram),
        StepTextWidget(text: l10n.step1WhenEnteringIhram),
        StepArabicSection(
          arabicText: l10n.step1FirstArabic,
          audioFileName: '1',
        ),
        StepTextWidget(
          text: l10n.step1TurnToQiblah,
          lead: ReadingLead.transliteration,
        ),
        StepArabicSection(
          arabicText: l10n.step1SecondArabic,
          audioFileName: '2',
        ),
        StepTextWidget(
          text: l10n.step1OAllahUmrah,
          lead: ReadingLead.transliteration,
        ),
        StepArabicSection(
          arabicText: l10n.step1ThirdArabic,
          audioFileName: '3',
        ),
        StepTextWidget(
          text: l10n.step1Labbayka,
          lead: ReadingLead.transliteration,
        ),
        // Умра за другого стоит сразу под намерением и тальбией: внизу шага её
        // не находили.
        StepTitleWidget.section(text: l10n.step1UmrahForOtherTitle),
        StepTextWidget(text: l10n.step1UmrahForParentsExplanation),
        ArabicTextWidget(
          text: l10n.step1UmrahForOtherArabic,
          addHorizontalPadding: false,
        ),
        StepTextWidget(text: l10n.step1UmrahForOther),
        StepTextWidget(text: '📌 ${l10n.step1UmrahForFatherTitle}'),
        ArabicTextWidget(
          text: l10n.step1UmrahForFatherArabic,
          addHorizontalPadding: false,
        ),
        StepTextWidget(text: l10n.step1UmrahForFather),
        StepTextWidget(text: '📌 ${l10n.step1UmrahForMotherTitle}'),
        ArabicTextWidget(
          text: l10n.step1UmrahForMotherArabic,
          addHorizontalPadding: false,
        ),
        StepTextWidget(text: l10n.step1UmrahForMother),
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

  Widget _buildStep2Content(AppLocalizations l10n) {
    return StepColumn(
      children: [
        StepTitleWidget(text: l10n.step2KaabaText1),
        // Дуа читают на входе в мечеть, прямо перед тавафом, — здесь его и ищут.
        StepTextWidget(text: l10n.step1EnteringSacredMosque),
        StepArabicSection(
          arabicText: l10n.step1EnteringSacredMosqueDuaArabic,
          audioFileName: '4',
        ),
        StepTextWidget(
          text: l10n.step1EnteringSacredMosqueDua,
          lead: ReadingLead.transliteration,
        ),
        StepTextWidget(text: l10n.step2KaabaText2),
        StepArabicSection(
          arabicText: l10n.step2TakbirArabic,
          audioFileName: '6',
        ),
        StepTextWidget(text: l10n.step2KaabaText3),
        StepArabicSection(arabicText: l10n.step2DuaArabic, audioFileName: '7'),
        // Счётчик стоит сразу под дуа, которое читают на каждом круге: чтобы
        // отметить круг, не нужно листать.
        CounterTapWidget(
          prefsKey: 'tawaf_counter',
          titleString: l10n.titleRoundKaabaScreen,
          labelString: l10n.tawafCircleString,
          finishedString: l10n.tawafFinishedString,
        ),
        StepTextWidget(
          text: l10n.step2KaabaText4,
          lead: ReadingLead.transliteration,
        ),
        StepNoteWidget(text: l10n.guideNoteTawaf),
      ],
    );
  }

  Widget _buildStep3Content(AppLocalizations l10n) {
    return StepColumn(
      children: [
        StepTitleWidget(text: l10n.step3PrayerAfterTawaf),
        StepTextWidget(text: l10n.step3CompletedSevenCircuits),
        StepArabicSection(
          arabicText: l10n.step3ArabicText,
          audioFileName: '13',
        ),
        StepTextWidget(
          text: l10n.step3PlaceOfStanding,
          lead: ReadingLead.transliteration,
        ),
      ],
    );
  }

  Widget _buildStep4Content(AppLocalizations l10n) {
    return StepColumn(
      children: [
        StepTitleWidget(text: l10n.step4DrinkingZamzam),
        StepTextWidget(text: l10n.step4ZamzamText),
      ],
    );
  }

  Widget _buildStep5Content(AppLocalizations l10n) {
    return StepColumn(
      children: [
        StepTitleWidget(text: l10n.step5ReturnToBlackStone),
        StepTextWidget(text: l10n.step5ReturnReciteTakbir),
        StepArabicSection(
          arabicText: l10n.step5TakbirArabic,
          audioFileName: '6',
        ),
        StepTextWidget(
          text: l10n.step5AllahIsGreat,
          lead: ReadingLead.transliteration,
        ),
      ],
    );
  }

  Widget _buildStep6Content(AppLocalizations l10n) {
    return StepColumn(
      children: [
        StepTitleWidget(text: l10n.step6SafaAndMarwa),
        StepTextWidget(text: l10n.step6HeadTowardsSafa),
        StepArabicSection(
          arabicText: l10n.step6SurahBaqarahArabic,
          audioFileName: '8',
        ),
        StepTextWidget(
          text: l10n.step6SurahBaqarahVerse,
          lead: ReadingLead.transliteration,
        ),
        StepArabicSection(
          arabicText: l10n.step6WeBeginArabic,
          audioFileName: '9',
        ),
        StepTextWidget(
          text: l10n.step6WeBegin,
          lead: ReadingLead.transliteration,
        ),
        StepTextWidget(
          text: l10n.step6WeBeginText,
          lead: ReadingLead.translation,
        ),
        StepArabicSection(
          arabicText: l10n.step6RemembranceArabic,
          audioFileName: '10',
        ),
        // Так же и здесь: эти слова повторяют на каждом холме.
        CounterTapWidget(
          prefsKey: 'say_counter',
          titleString: l10n.titleSafaAndMarvaScreen,
          labelString: l10n.sayPassageString,
          finishedString: l10n.sayFinishedString,
        ),
        StepTextWidget(
          text: l10n.step6RemembranceText,
          lead: ReadingLead.transliteration,
        ),
        StepArabicSection(
          arabicText: l10n.step6DuasDuringSaiArabic,
          audioFileName: '11',
        ),
        StepTextWidget(
          text: l10n.step6DuasDuringSaiText,
          lead: ReadingLead.transliteration,
        ),
        StepArabicSection(
          arabicText: l10n.step6ExitingSacredMosqueArabic,
          audioFileName: '12',
        ),
        StepTextWidget(
          text: l10n.step6ExitingSacredMosqueText,
          lead: ReadingLead.transliteration,
        ),
        // В конце, как в тавафе: каждый текст выше заканчивается словами
        // «прочтите:», и карточка оторвала бы их от самого дуа.
        StepNoteWidget(text: l10n.guideNoteSai),
      ],
    );
  }

  Widget _buildStep7Content(AppLocalizations l10n) {
    return StepColumn(
      children: [
        StepTitleWidget(text: l10n.step7ShavingHead),
        StepTextWidget(text: l10n.step7MenShortenHair),
        // Памятка для тех, кто после умры сомневается, действительна ли она.
        StepNoteWidget.sections(
          sections: [
            (title: l10n.umrahObligatoryTitle, text: l10n.umrahObligatoryText),
            (
              title: l10n.umrahRecommendedTitle,
              text: l10n.umrahRecommendedText,
            ),
          ],
        ),
        StepTextWidget(text: l10n.step7DuaAtEnd),
      ],
    );
  }

  String _getLocalizedTitle(String key, AppLocalizations l10n) {
    switch (key) {
      case 'titleIhramScreen':
        return l10n.titleIhramScreen;
      case 'titleRoundKaabaScreen':
        return l10n.titleRoundKaabaScreen;
      case 'titlePlaceIbrohimStandScreen':
        return l10n.titlePlaceIbrohimStandScreen;
      case 'titleWaterZamzamScreen':
        return l10n.titleWaterZamzamScreen;
      case 'titleBlackStoneScreen':
        return l10n.titleBlackStoneScreen;
      case 'titleSafaAndMarvaScreen':
        return l10n.titleSafaAndMarvaScreen;
      case 'titleShaveHeadScreen':
        return l10n.titleShaveHeadScreen;
      default:
        return key;
    }
  }
}
