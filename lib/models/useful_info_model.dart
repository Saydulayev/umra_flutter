class Chapter {
  final String id;
  final String titleKey;
  final List<SubChapter> subChapters;
  // If set, tapping this chapter opens content directly (no subchapter list)
  final String? directContentKey;

  const Chapter({
    required this.id,
    required this.titleKey,
    required this.subChapters,
    this.directContentKey,
  });
}

class SubChapter {
  final String id;
  final String titleKey;
  final String contentKey;

  const SubChapter({
    required this.id,
    required this.titleKey,
    required this.contentKey,
  });
}

class ChapterGroup {
  final String titleKey;
  final List<Chapter> chapters;

  const ChapterGroup({required this.titleKey, required this.chapters});
}

class UsefulInfoChapters {
  static List<ChapterGroup> getGroups() {
    return const [
      ChapterGroup(
        titleKey: 'guideGroupPrepare',
        chapters: [
          Chapter(
            id: 'guide_prepare',
            titleKey: 'guidePrepareTitle',
            subChapters: [],
            directContentKey: 'guidePrepareText',
          ),
          Chapter(
            id: 'guide_hajjtypes',
            titleKey: 'guideHajjTypesTitle',
            subChapters: [],
            directContentKey: 'guideHajjTypesText',
          ),
          Chapter(
            id: 'guide_miqats',
            titleKey: 'guideMiqatsTitle',
            subChapters: [],
            directContentKey: 'guideMiqatsText',
          ),
          Chapter(
            id: 'guide_pillars',
            titleKey: 'guidePillarsTitle',
            subChapters: [],
            directContentKey: 'guidePillarsText',
          ),
          Chapter(
            id: 'safar',
            titleKey: 'safarSunnahsTitle',
            subChapters: [],
            directContentKey: 'safarSunnahsContent',
          ),
        ],
      ),
      ChapterGroup(
        titleKey: 'guideGroupIhram',
        chapters: [
          Chapter(
            id: 'guide_ihram',
            titleKey: 'guideIhramTitle',
            subChapters: [],
            directContentKey: 'guideIhramText',
          ),
          Chapter(
            id: 'guide_fidya',
            titleKey: 'guideFidyaTitle',
            subChapters: [],
            directContentKey: 'guideFidyaText',
          ),
          Chapter(
            id: 'guide_women',
            titleKey: 'guideWomenTitle',
            subChapters: [],
            directContentKey: 'guideWomenText',
          ),
          Chapter(
            id: 'guide_others',
            titleKey: 'guideOthersTitle',
            subChapters: [],
            directContentKey: 'guideOthersText',
          ),
        ],
      ),
      ChapterGroup(
        titleKey: 'guideGroupRites',
        chapters: [
          Chapter(
            id: 'guide_duaplaces',
            titleKey: 'guideDuaPlacesTitle',
            subChapters: [],
            directContentKey: 'guideDuaPlacesText',
          ),
          Chapter(
            id: 'guide_haram',
            titleKey: 'guideHaramTitle',
            subChapters: [],
            directContentKey: 'guideHaramText',
          ),
          Chapter(
            id: 'guide_whatif',
            titleKey: 'guideWhatIfTitle',
            subChapters: [],
            directContentKey: 'guideWhatIfText',
          ),
          Chapter(
            id: 'guide_mistakes',
            titleKey: 'guideMistakesTitle',
            subChapters: [],
            directContentKey: 'guideMistakesText',
          ),
          Chapter(
            id: 'guide_madinah',
            titleKey: 'guideMadinahTitle',
            subChapters: [],
            directContentKey: 'guideMadinahText',
          ),
        ],
      ),
      ChapterGroup(
        titleKey: 'guideGroupKnowledge',
        chapters: [
          Chapter(
            id: 'guide_farewell',
            titleKey: 'guideFarewellTitle',
            subChapters: [],
            directContentKey: 'guideFarewellText',
          ),
          Chapter(
            id: 'guide_merits',
            titleKey: 'guideMeritsTitle',
            subChapters: [],
            directContentKey: 'guideMeritsText',
          ),
          Chapter(
            id: 'virtues',
            titleKey: 'hajjUmrahVirtues',
            subChapters: [
              SubChapter(
                id: 'atonement',
                titleKey: 'atonementAndRewards',
                contentKey: 'hajjUmrahVirtuesText1',
              ),
              SubChapter(
                id: 'women',
                titleKey: 'hajjForWomen',
                contentKey: 'hajjUmrahVirtuesText2',
              ),
              SubChapter(
                id: 'perfect',
                titleKey: 'perfectHajj',
                contentKey: 'hajjUmrahVirtuesText3',
              ),
              SubChapter(
                id: 'sunnah',
                titleKey: 'followingTheSunnah',
                contentKey: 'hajjUmrahVirtuesText4',
              ),
            ],
          ),
          Chapter(
            id: 'obligation',
            titleKey: 'hajjUmrahObligation',
            subChapters: [
              SubChapter(
                id: 'hajj_evidence',
                titleKey: 'hajjObligationEvidence',
                contentKey: 'hajjUmrahObligationObligationEvidence',
              ),
              SubChapter(
                id: 'umrah_evidence',
                titleKey: 'umrahObligationEvidence',
                contentKey: 'hajjUmrahObligationEvidenceUmrahObligation',
              ),
              SubChapter(
                id: 'conclusion',
                titleKey: 'conclusion',
                contentKey: 'hajjUmrahObligationConcludingEvidence',
              ),
            ],
          ),
          Chapter(
            id: 'etiquette',
            titleKey: 'etiquetteManners',
            subChapters: [
              SubChapter(
                id: 'sincerity',
                titleKey: 'sincerity',
                contentKey: 'etiquetteMannersText1',
              ),
              SubChapter(
                id: 'laws',
                titleKey: 'laws',
                contentKey: 'etiquetteMannersText2',
              ),
              SubChapter(
                id: 'companions',
                titleKey: 'choiceOfCompanions',
                contentKey: 'etiquetteMannersText3',
              ),
              SubChapter(
                id: 'financial',
                titleKey: 'financialIndependence',
                contentKey: 'etiquetteMannersText4',
              ),
              SubChapter(
                id: 'manners',
                titleKey: 'nobleManners',
                contentKey: 'etiquetteMannersText5',
              ),
              SubChapter(
                id: 'zikr',
                titleKey: 'zikrAndPrayers',
                contentKey: 'etiquetteMannersText6',
              ),
              SubChapter(
                id: 'caution',
                titleKey: 'cautionInRelationships',
                contentKey: 'etiquetteMannersText7',
              ),
            ],
          ),
        ],
      ),
    ];
  }

  static List<Chapter> getChapters() => [
    for (final group in getGroups()) ...group.chapters,
  ];
}
