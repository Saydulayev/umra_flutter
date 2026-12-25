// Data models for the Dua Book feature.

/// Сборник, на который ссылается дуа.
enum DuaCollection {
  quran,
  bukhari,
  muslim,
  abuDawud,
  tirmidhi,
  nasai,
  ibnMajah,
}

/// Ссылка на источник: сура и аят либо номер хадиса (Муслим — по нумерации
/// Абд аль-Баки, остальные — по нумерации sunnah.com).
class DuaSource {
  final DuaCollection collection;
  final String reference;

  const DuaSource.quran(this.reference) : collection = DuaCollection.quran;
  const DuaSource.bukhari(this.reference) : collection = DuaCollection.bukhari;
  const DuaSource.muslim(this.reference) : collection = DuaCollection.muslim;
  const DuaSource.abuDawud(this.reference)
    : collection = DuaCollection.abuDawud;
  const DuaSource.tirmidhi(this.reference)
    : collection = DuaCollection.tirmidhi;
  const DuaSource.nasai(this.reference) : collection = DuaCollection.nasai;
  const DuaSource.ibnMajah(this.reference)
    : collection = DuaCollection.ibnMajah;
}

class Dua {
  final String id;
  final String arabic;
  final String titleKey;
  final String translitKey;
  final String transKey;
  final String? audioFile;
  final List<DuaSource> sources;
  final String? noteKey; // пояснение к источнику

  const Dua({
    required this.id,
    required this.arabic,
    required this.titleKey,
    required this.translitKey,
    required this.transKey,
    this.audioFile,
    this.sources = const [],
    this.noteKey,
  });
}

class DuaCategory {
  final String id;
  final String titleKey;
  final List<Dua> duas;
  final String? bannerAsset; // иллюстрация строки категории в «Книге Дуа»
  final String? bannerAssetLight; // светлый вариант для светлой темы

  const DuaCategory({
    required this.id,
    required this.titleKey,
    required this.duas,
    this.bannerAsset,
    this.bannerAssetLight,
  });
}

// MARK: - Static data

abstract class DuaBookData {
  /// Категории «Книги Дуа».
  static const List<DuaCategory> categories = [umrahCategory, hajjCategory];

  /// Категории, которые открываются из «Полезного».
  static const List<DuaCategory> usefulCategories = [
    quranSunnahCategory,
    travelCategory,
  ];

  static const List<DuaCategory> allCategories = [
    ...categories,
    ...usefulCategories,
  ];

  // ── Umrah ─────────────────────────────────────────────────────────────────

  static const umrahCategory = DuaCategory(
    id: 'umrah',
    titleKey: 'duaCategoryUmrah',
    bannerAsset: 'assets/images/steps/dua_umrah.jpg',
    bannerAssetLight: 'assets/images/steps/dua_umrah_light.jpg',
    duas: [
      Dua(
        id: 'niyyah_umrah',
        arabic: 'لَبَّيْكَ اللَّهُمَّ بِعُمْرَةٍ',
        titleKey: 'duaNiyyahUmrahTitle',
        translitKey: 'duaNiyyahUmrahTranslit',
        transKey: 'duaNiyyahUmrahTrans',
        audioFile: '1',
        sources: [DuaSource.tirmidhi('821')],
      ),
      Dua(
        id: 'ihram_umrah',
        arabic: 'اَللَّهُمَّ هَذِهِ عُمْرَةٌ لَا رِيَاءَ فِيهَا وَلَا سُمْعَةَ',
        titleKey: 'duaIhramUmrahTitle',
        translitKey: 'duaIhramUmrahTranslit',
        transKey: 'duaIhramUmrahTrans',
        audioFile: '2',
        sources: [DuaSource.ibnMajah('2890')],
        noteKey: 'duaNoteIhram',
      ),
      Dua(
        id: 'talbiyah',
        arabic:
            'لَبَّيْكَ اللَّهُمَّ لَبَّيْكَ، لَبَّيْكَ لاَ شَرِيكَ لَكَ لَبَّيْكَ،\nإِنَّ الْحَمْدَ، وَالنِّعْمَةَ، لَكَ وَالْمُلْكَ، لاَ شَرِيكَ لَكَ',
        titleKey: 'duaTalbiyahTitle',
        translitKey: 'duaTalbiyahTranslit',
        transKey: 'duaTalbiyahTrans',
        audioFile: '3',
        sources: [DuaSource.bukhari('1549'), DuaSource.muslim('1184')],
      ),
      Dua(
        id: 'talbiyah_2',
        arabic: 'لَبَّيْكَ إِلَهَ الْحَقِّ',
        titleKey: 'duaTalbiyah2Title',
        translitKey: 'duaTalbiyah2Translit',
        transKey: 'duaTalbiyah2Trans',
        sources: [DuaSource.nasai('2752'), DuaSource.ibnMajah('2920')],
      ),
      Dua(
        id: 'masjid_enter',
        arabic:
            'اَللَّهُمَّ صَلِّ عَلَى مُحَمَّدٍ وَسَلِّمْ،\nاَللَّهُمَّ افْتَحْ لِي أَبْوَابَ رَحْمَتِكَ',
        titleKey: 'duaMasjidEnterTitle',
        translitKey: 'duaMasjidEnterTranslit',
        transKey: 'duaMasjidEnterTrans',
        audioFile: '4',
        sources: [DuaSource.muslim('713'), DuaSource.abuDawud('465')],
      ),
      Dua(
        id: 'masjid_enter_2',
        arabic:
            'أَعُوذُ بِاللهِ الْعَظِيمِ،\nوَبِوَجْهِهِ الْكَرِيمِ،\nوَسُلْطَانِهِ الْقَدِيمِ،\nمِنَ الشَّيْطَانِ الرَّجِيمِ',
        titleKey: 'duaMasjidEnter2Title',
        translitKey: 'duaMasjidEnter2Translit',
        transKey: 'duaMasjidEnter2Trans',
        sources: [DuaSource.abuDawud('466')],
      ),
      Dua(
        id: 'see_kaaba',
        arabic:
            'اللَّهُمَّ أَنْتَ السَّلَامُ، وَمِنْكَ السَّلَامُ،\nفَحَيِّنَا رَبَّنَا بِالسَّلَامِ',
        titleKey: 'duaSeeKaabaTitle',
        translitKey: 'duaSeeKaabaTranslit',
        transKey: 'duaSeeKaabaTrans',
        noteKey: 'duaNoteSeeKaaba',
      ),
      Dua(
        id: 'condition',
        arabic: 'اَللَّهُمَّ مَحِلِّي حَيْثُ حَبَسْتَنِي',
        titleKey: 'duaConditionTitle',
        translitKey: 'duaConditionTranslit',
        transKey: 'duaConditionTrans',
        audioFile: '5',
        sources: [DuaSource.bukhari('5089'), DuaSource.muslim('1207')],
        noteKey: 'duaNoteCondition',
      ),
      Dua(
        id: 'rabbana_atina',
        arabic:
            'رَبَّنَا آتِنَا فِي الدُّنْيَا حَسَنَةً وَفِي الْآخِرَةِ حَسَنَةً\nوَقِنَا عَذَابَ النَّارِ',
        titleKey: 'duaRabbanaTitle',
        translitKey: 'duaRabbanaTranslit',
        transKey: 'duaRabbanaTrans',
        audioFile: '7',
        sources: [DuaSource.quran('2:201'), DuaSource.abuDawud('1892')],
      ),
      Dua(
        id: 'maqam_ibrahim',
        arabic: 'وَاتَّخِذُوا مِن مَّقَامِ إِبْرَاهِيمَ مُصَلًّى',
        titleKey: 'duaMaqamIbrahimTitle',
        translitKey: 'duaMaqamIbrahimTranslit',
        transKey: 'duaMaqamIbrahimTrans',
        audioFile: '13',
        sources: [DuaSource.quran('2:125'), DuaSource.muslim('1218')],
      ),
      Dua(
        id: 'safa_ayah',
        arabic:
            'إِنَّ الصَّفَا وَالْمَرْوَةَ مِنْ شَعَائِرِ اللهِ ۖ فَمَنْ حَجَّ الْبَيْتَ أَوِ اعْتَمَرَ\nفَلَا جُنَاحَ عَلَيْهِ أَنْ يَطَّوَّفَ بِهِمَا ۚ وَمَنْ تَطَوَّعَ خَيْرًا\nفَإِنَّ اللهَ شَاكِرٌ عَلِيمٌ',
        titleKey: 'duaSafaAyahTitle',
        translitKey: 'duaSafaAyahTranslit',
        transKey: 'duaSafaAyahTrans',
        audioFile: '8',
        sources: [DuaSource.quran('2:158')],
        noteKey: 'duaNoteSafaAyah',
      ),
      Dua(
        id: 'nabdau',
        arabic: 'نَبْدَأُ بِمَا بَدَأَ اللهُ بِهِ',
        titleKey: 'duaNabdauTitle',
        translitKey: 'duaNabdauTranslit',
        transKey: 'duaNabdauTrans',
        audioFile: '9',
        sources: [DuaSource.abuDawud('1905'), DuaSource.tirmidhi('862')],
      ),
      Dua(
        id: 'zikr_safa',
        arabic:
            'اَللهُ أَكْبَرُ اَللهُ أَكْبَرُ اَللهُ أَكْبَرُ،\nلَا إِلَهَ إِلَّا اللهُ وَحْدَهُ لَا شَرِيكَ لَهُ،\nلَهُ الْمُلْكُ وَلَهُ الْحَمْدُ، يُحْيِي وَيُمِيتُ،\nوَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ،\nلَا إِلٰهَ إِلَّا اللهُ وَحْدَهُ لَا شَرِيكَ لَهُ،\nأَنْجَزَ وَعْدَهُ، وَنَصَرَ عَبْدَهُ، وَهَزَمَ الْأَحْزَابَ وَحْدَهُ',
        titleKey: 'duaZikrSafaTitle',
        translitKey: 'duaZikrSafaTranslit',
        transKey: 'duaZikrSafaTrans',
        audioFile: '10',
        sources: [DuaSource.muslim('1218'), DuaSource.ibnMajah('3074')],
      ),
      Dua(
        id: 'rabbi_ighfir',
        arabic:
            'رَبِّ اغْفِرْ وَارْحَمْ، إِنَّكَ أَنْتَ الْأَعَزُّ الْأَكْرَمُ',
        titleKey: 'duaRabbiIghfirTitle',
        translitKey: 'duaRabbiIghfirTranslit',
        transKey: 'duaRabbiIghfirTrans',
        audioFile: '11',
        noteKey: 'duaNoteRabbiIghfir',
      ),
      Dua(
        id: 'masjid_exit',
        arabic:
            'اَللَّهُمَّ صَلِّ عَلَى مُحَمَّدٍ وَسَلِّمْ،\nاَللَّهُمَّ إِنِّي أَسْأَلُكَ مِنْ فَضْلِكَ',
        titleKey: 'duaMasjidExitTitle',
        translitKey: 'duaMasjidExitTranslit',
        transKey: 'duaMasjidExitTrans',
        audioFile: '12',
        sources: [DuaSource.muslim('713'), DuaSource.abuDawud('465')],
      ),
    ],
  );

  // ── Hajj ──────────────────────────────────────────────────────────────────

  static const hajjCategory = DuaCategory(
    id: 'hajj',
    titleKey: 'duaCategoryHajj',
    bannerAsset: 'assets/images/steps/dua_hajj.jpg',
    bannerAssetLight: 'assets/images/steps/dua_hajj_light.jpg',
    duas: [
      Dua(
        id: 'niyyah_hajj',
        arabic: 'لَبَّيْكَ اللَّهُمَّ بِحَجٍّ',
        titleKey: 'duaNiyyahHajjTitle',
        // Reuses existing ARB key
        translitKey: 'hajj_step1_ihram_transliteration',
        transKey: 'duaNiyyahHajjTrans',
        audioFile: '14',
        sources: [DuaSource.bukhari('1570')],
      ),
      Dua(
        id: 'ihram_hajj',
        arabic: 'اللَّهُمَّ هَذِهِ حِجَّةٌ لَا رِيَاءَ فِيهَا وَلَا سُمْعَةَ',
        titleKey: 'duaIhramHajjTitle',
        // Reuses existing ARB keys
        translitKey: 'hajj_step1_ihram_dua_transliteration',
        transKey: 'hajj_step1_ihram_dua_translation',
        audioFile: '15',
        sources: [DuaSource.ibnMajah('2890')],
        noteKey: 'duaNoteIhram',
      ),
      Dua(
        id: 'condition_hajj',
        arabic: 'اَللَّهُمَّ مَحِلِّي حَيْثُ حَبَسْتَنِي',
        titleKey: 'duaConditionTitle',
        translitKey: 'duaConditionTranslit',
        transKey: 'duaConditionTrans',
        audioFile: '5',
        sources: [DuaSource.bukhari('5089'), DuaSource.muslim('1207')],
        noteKey: 'duaNoteCondition',
      ),
      Dua(
        id: 'talbiyah_hajj',
        arabic:
            'لَبَّيْكَ اللَّهُمَّ لَبَّيْكَ، لَبَّيْكَ لاَ شَرِيكَ لَكَ لَبَّيْكَ،\nإِنَّ الْحَمْدَ، وَالنِّعْمَةَ، لَكَ وَالْمُلْكَ، لاَ شَرِيكَ لَكَ',
        titleKey: 'duaTalbiyahTitle',
        // Reuses existing ARB keys
        translitKey: 'hajj_step1_talbiyah_transliteration',
        transKey: 'hajj_step1_talbiyah_translation',
        audioFile: '3',
        sources: [DuaSource.bukhari('1549'), DuaSource.muslim('1184')],
      ),
      Dua(
        id: 'arafat',
        arabic:
            'لَا إِلٰهَ إِلَّا اللهُ وَحْدَهُ لَا شَرِيكَ لَهُ،\nلَهُ الْمُلْكُ وَلَهُ الْحَمْدُ،\nوَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ',
        titleKey: 'duaArafatTitle',
        // Reuses existing ARB keys
        translitKey: 'hajj_step2_dua_transliteration',
        transKey: 'hajj_step2_dua_translation',
        audioFile: '16',
        sources: [DuaSource.tirmidhi('3585')],
        noteKey: 'duaNoteArafat',
      ),
      Dua(
        id: 'pebble_takbir',
        arabic: 'اللَّهُ أَكْبَرُ',
        titleKey: 'duaPebbleTitle',
        translitKey: 'duaPebbleTranslit',
        transKey: 'duaPebbleTrans',
        sources: [DuaSource.bukhari('1751'), DuaSource.muslim('1218')],
      ),
      Dua(
        id: 'sacrifice',
        arabic:
            'بِسْمِ اللهِ وَاللهُ أَكْبَرُ،\nاللَّهُمَّ إِنَّ هَذَا مِنْكَ وَلَكَ،\nاللَّهُمَّ تَقَبَّلْ مِنِّي',
        titleKey: 'duaSacrificeTitle',
        translitKey: 'duaSacrificeTranslit',
        transKey: 'duaSacrificeTrans',
        sources: [
          DuaSource.bukhari('5565'),
          DuaSource.muslim('1966'),
          DuaSource.muslim('1967'),
          DuaSource.abuDawud('2795'),
        ],
        noteKey: 'duaNoteSacrifice',
      ),
    ],
  );

  // ── Дуа из Корана и Сунны: для тавафа, са'я, Арафата и любого времени ──

  static const quranSunnahCategory = DuaCategory(
    id: 'quran_sunnah',
    titleKey: 'duaCategoryQuranSunnah',
    duas: [
      Dua(
        id: 'ibrahim',
        arabic:
            'رَبَّنَا تَقَبَّلْ مِنَّا ۖ إِنَّكَ أَنْتَ السَّمِيعُ الْعَلِيمُ\nرَبَّنَا وَاجْعَلْنَا مُسْلِمَيْنِ لَكَ وَمِنْ ذُرِّيَّتِنَا أُمَّةً مُسْلِمَةً لَكَ وَأَرِنَا مَنَاسِكَنَا وَتُبْ عَلَيْنَا ۖ إِنَّكَ أَنْتَ التَّوَّابُ الرَّحِيمُ',
        titleKey: 'duaIbrahimTitle',
        translitKey: 'duaIbrahimTranslit',
        transKey: 'duaIbrahimTrans',
        sources: [DuaSource.quran('2:127–128')],
        noteKey: 'duaNoteIbrahim',
      ),
      Dua(
        id: 'hearts',
        arabic:
            'رَبَّنَا لَا تُزِغْ قُلُوبَنَا بَعْدَ إِذْ هَدَيْتَنَا وَهَبْ لَنَا مِنْ لَدُنْكَ رَحْمَةً ۚ إِنَّكَ أَنْتَ الْوَهَّابُ',
        titleKey: 'duaHeartsTitle',
        translitKey: 'duaHeartsTranslit',
        transKey: 'duaHeartsTrans',
        sources: [DuaSource.quran('3:8')],
      ),
      Dua(
        id: 'adam',
        arabic:
            'رَبَّنَا ظَلَمْنَا أَنْفُسَنَا وَإِنْ لَمْ تَغْفِرْ لَنَا وَتَرْحَمْنَا لَنَكُونَنَّ مِنَ الْخَاسِرِينَ',
        titleKey: 'duaAdamTitle',
        translitKey: 'duaAdamTranslit',
        transKey: 'duaAdamTrans',
        sources: [DuaSource.quran('7:23')],
      ),
      Dua(
        id: 'burden',
        arabic:
            'رَبَّنَا لَا تُؤَاخِذْنَا إِنْ نَسِينَا أَوْ أَخْطَأْنَا ۚ\nرَبَّنَا وَلَا تَحْمِلْ عَلَيْنَا إِصْرًا كَمَا حَمَلْتَهُ عَلَى الَّذِينَ مِنْ قَبْلِنَا ۚ\nرَبَّنَا وَلَا تُحَمِّلْنَا مَا لَا طَاقَةَ لَنَا بِهِ ۖ\nوَاعْفُ عَنَّا وَاغْفِرْ لَنَا وَارْحَمْنَا ۚ أَنْتَ مَوْلَانَا فَانْصُرْنَا عَلَى الْقَوْمِ الْكَافِرِينَ',
        titleKey: 'duaBurdenTitle',
        translitKey: 'duaBurdenTranslit',
        transKey: 'duaBurdenTrans',
        sources: [DuaSource.quran('2:286')],
      ),
      Dua(
        id: 'yunus',
        arabic:
            'لَا إِلَٰهَ إِلَّا أَنْتَ سُبْحَانَكَ إِنِّي كُنْتُ مِنَ الظَّالِمِينَ',
        titleKey: 'duaYunusTitle',
        translitKey: 'duaYunusTranslit',
        transKey: 'duaYunusTrans',
        sources: [DuaSource.quran('21:87'), DuaSource.tirmidhi('3505')],
        noteKey: 'duaNoteYunus',
      ),
      Dua(
        id: 'prayer_family',
        arabic:
            'رَبِّ اجْعَلْنِي مُقِيمَ الصَّلَاةِ وَمِنْ ذُرِّيَّتِي ۚ رَبَّنَا وَتَقَبَّلْ دُعَاءِ\nرَبَّنَا اغْفِرْ لِي وَلِوَالِدَيَّ وَلِلْمُؤْمِنِينَ يَوْمَ يَقُومُ الْحِسَابُ',
        titleKey: 'duaPrayerFamilyTitle',
        translitKey: 'duaPrayerFamilyTranslit',
        transKey: 'duaPrayerFamilyTrans',
        sources: [DuaSource.quran('14:40–41')],
      ),
      Dua(
        id: 'parents',
        arabic: 'رَبِّ ارْحَمْهُمَا كَمَا رَبَّيَانِي صَغِيرًا',
        titleKey: 'duaParentsTitle',
        translitKey: 'duaParentsTranslit',
        transKey: 'duaParentsTrans',
        sources: [DuaSource.quran('17:24')],
      ),
      Dua(
        id: 'family',
        arabic:
            'رَبَّنَا هَبْ لَنَا مِنْ أَزْوَاجِنَا وَذُرِّيَّاتِنَا قُرَّةَ أَعْيُنٍ وَاجْعَلْنَا لِلْمُتَّقِينَ إِمَامًا',
        titleKey: 'duaFamilyTitle',
        translitKey: 'duaFamilyTranslit',
        transKey: 'duaFamilyTrans',
        sources: [DuaSource.quran('25:74')],
      ),
      Dua(
        id: 'believers',
        arabic:
            'رَبَّنَا اغْفِرْ لَنَا وَلِإِخْوَانِنَا الَّذِينَ سَبَقُونَا بِالْإِيمَانِ وَلَا تَجْعَلْ فِي قُلُوبِنَا غِلًّا لِلَّذِينَ آمَنُوا رَبَّنَا إِنَّكَ رَءُوفٌ رَحِيمٌ',
        titleKey: 'duaBelieversTitle',
        translitKey: 'duaBelieversTranslit',
        transKey: 'duaBelieversTrans',
        sources: [DuaSource.quran('59:10')],
      ),
      Dua(
        id: 'sayyid',
        arabic:
            'اللَّهُمَّ أَنْتَ رَبِّي، لَا إِلَهَ إِلَّا أَنْتَ، خَلَقْتَنِي وَأَنَا عَبْدُكَ، وَأَنَا عَلَى عَهْدِكَ وَوَعْدِكَ مَا اسْتَطَعْتُ، أَعُوذُ بِكَ مِنْ شَرِّ مَا صَنَعْتُ، أَبُوءُ لَكَ بِنِعْمَتِكَ عَلَيَّ وَأَبُوءُ لَكَ بِذَنْبِي، فَاغْفِرْ لِي، فَإِنَّهُ لَا يَغْفِرُ الذُّنُوبَ إِلَّا أَنْتَ',
        titleKey: 'duaSayyidTitle',
        translitKey: 'duaSayyidTranslit',
        transKey: 'duaSayyidTrans',
        sources: [DuaSource.bukhari('6306')],
        noteKey: 'duaNoteSayyid',
      ),
      Dua(
        id: 'abu_bakr',
        arabic:
            'اللَّهُمَّ إِنِّي ظَلَمْتُ نَفْسِي ظُلْمًا كَثِيرًا وَلَا يَغْفِرُ الذُّنُوبَ إِلَّا أَنْتَ، فَاغْفِرْ لِي مَغْفِرَةً مِنْ عِنْدِكَ، وَارْحَمْنِي إِنَّكَ أَنْتَ الْغَفُورُ الرَّحِيمُ',
        titleKey: 'duaAbuBakrTitle',
        translitKey: 'duaAbuBakrTranslit',
        transKey: 'duaAbuBakrTrans',
        sources: [DuaSource.bukhari('834'), DuaSource.muslim('2705')],
      ),
      Dua(
        id: 'religion',
        arabic:
            'اللَّهُمَّ أَصْلِحْ لِي دِينِيَ الَّذِي هُوَ عِصْمَةُ أَمْرِي وَأَصْلِحْ لِي دُنْيَايَ الَّتِي فِيهَا مَعَاشِي وَأَصْلِحْ لِي آخِرَتِي الَّتِي فِيهَا مَعَادِي وَاجْعَلِ الْحَيَاةَ زِيَادَةً لِي فِي كُلِّ خَيْرٍ وَاجْعَلِ الْمَوْتَ رَاحَةً لِي مِنْ كُلِّ شَرٍّ',
        titleKey: 'duaReligionTitle',
        translitKey: 'duaReligionTranslit',
        transKey: 'duaReligionTrans',
        sources: [DuaSource.muslim('2720')],
      ),
      Dua(
        id: 'guidance',
        arabic:
            'اللَّهُمَّ إِنِّي أَسْأَلُكَ الْهُدَى وَالتُّقَى وَالْعَفَافَ وَالْغِنَى',
        titleKey: 'duaGuidanceTitle',
        translitKey: 'duaGuidanceTranslit',
        transKey: 'duaGuidanceTrans',
        sources: [DuaSource.muslim('2721')],
      ),
      Dua(
        id: 'mercy',
        arabic: 'اللَّهُمَّ اغْفِرْ لِي وَارْحَمْنِي وَاهْدِنِي وَارْزُقْنِي',
        titleKey: 'duaMercyTitle',
        translitKey: 'duaMercyTranslit',
        transKey: 'duaMercyTrans',
        sources: [DuaSource.muslim('2697')],
      ),
      Dua(
        id: 'muqallib',
        arabic: 'يَا مُقَلِّبَ الْقُلُوبِ ثَبِّتْ قَلْبِي عَلَى دِينِكَ',
        titleKey: 'duaMuqallibTitle',
        translitKey: 'duaMuqallibTranslit',
        transKey: 'duaMuqallibTrans',
        sources: [DuaSource.tirmidhi('3522')],
      ),
      Dua(
        id: 'worry',
        arabic:
            'اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنَ الْهَمِّ وَالْحَزَنِ، وَالْعَجْزِ وَالْكَسَلِ، وَالْجُبْنِ وَالْبُخْلِ، وَضَلَعِ الدَّيْنِ، وَغَلَبَةِ الرِّجَالِ',
        titleKey: 'duaWorryTitle',
        translitKey: 'duaWorryTranslit',
        transKey: 'duaWorryTrans',
        sources: [DuaSource.bukhari('6369')],
      ),
      Dua(
        id: 'blessing_loss',
        arabic:
            'اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنْ زَوَالِ نِعْمَتِكَ وَتَحَوُّلِ عَافِيَتِكَ وَفُجَاءَةِ نِقْمَتِكَ وَجَمِيعِ سَخَطِكَ',
        titleKey: 'duaBlessingLossTitle',
        translitKey: 'duaBlessingLossTranslit',
        transKey: 'duaBlessingLossTrans',
        sources: [DuaSource.muslim('2739')],
      ),
      Dua(
        id: 'afuww',
        arabic: 'اللَّهُمَّ إِنَّكَ عَفُوٌّ تُحِبُّ الْعَفْوَ فَاعْفُ عَنِّي',
        titleKey: 'duaAfuwwTitle',
        translitKey: 'duaAfuwwTranslit',
        transKey: 'duaAfuwwTrans',
        sources: [DuaSource.tirmidhi('3513'), DuaSource.ibnMajah('3850')],
        noteKey: 'duaNoteAfuww',
      ),
      Dua(
        id: 'tasbih',
        arabic: 'سُبْحَانَ اللَّهِ الْعَظِيمِ، سُبْحَانَ اللَّهِ وَبِحَمْدِهِ',
        titleKey: 'duaTasbihTitle',
        translitKey: 'duaTasbihTranslit',
        transKey: 'duaTasbihTrans',
        sources: [DuaSource.bukhari('6406'), DuaSource.muslim('2694')],
        noteKey: 'duaNoteTasbih',
      ),
    ],
  );

  // ── Дорога, гостиница, кладбище, возвращение ──

  static const travelCategory = DuaCategory(
    id: 'travel',
    titleKey: 'duaCategoryTravel',
    duas: [
      Dua(
        id: 'leaving_home',
        arabic:
            'بِسْمِ اللَّهِ تَوَكَّلْتُ عَلَى اللَّهِ لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ',
        titleKey: 'duaLeavingHomeTitle',
        translitKey: 'duaLeavingHomeTranslit',
        transKey: 'duaLeavingHomeTrans',
        sources: [DuaSource.abuDawud('5095'), DuaSource.tirmidhi('3426')],
        noteKey: 'duaNoteLeavingHome',
      ),
      Dua(
        id: 'farewell_resident',
        arabic: 'أَسْتَوْدِعُكَ اللَّهَ الَّذِي لَا تَضِيعُ وَدَائِعُهُ',
        titleKey: 'duaFarewellResidentTitle',
        translitKey: 'duaFarewellResidentTranslit',
        transKey: 'duaFarewellResidentTrans',
        sources: [DuaSource.ibnMajah('2825')],
        noteKey: 'duaNoteFarewellResident',
      ),
      Dua(
        id: 'farewell_traveler',
        arabic:
            'أَسْتَوْدِعُ اللَّهَ دِينَكَ وَأَمَانَتَكَ وَخَوَاتِيمَ عَمَلِكَ',
        titleKey: 'duaFarewellTravelerTitle',
        translitKey: 'duaFarewellTravelerTranslit',
        transKey: 'duaFarewellTravelerTrans',
        sources: [DuaSource.abuDawud('2600'), DuaSource.tirmidhi('3443')],
        noteKey: 'duaNoteFarewellTraveler',
      ),
      Dua(
        id: 'travel',
        arabic:
            'سُبْحَانَ الَّذِي سَخَّرَ لَنَا هَذَا وَمَا كُنَّا لَهُ مُقْرِنِينَ وَإِنَّا إِلَى رَبِّنَا لَمُنْقَلِبُونَ\nاللَّهُمَّ إِنَّا نَسْأَلُكَ فِي سَفَرِنَا هَذَا الْبِرَّ وَالتَّقْوَى وَمِنَ الْعَمَلِ مَا تَرْضَى\nاللَّهُمَّ هَوِّنْ عَلَيْنَا سَفَرَنَا هَذَا وَاطْوِ عَنَّا بُعْدَهُ\nاللَّهُمَّ أَنْتَ الصَّاحِبُ فِي السَّفَرِ وَالْخَلِيفَةُ فِي الأَهْلِ\nاللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنْ وَعْثَاءِ السَّفَرِ وَكَآبَةِ الْمَنْظَرِ وَسُوءِ الْمُنْقَلَبِ فِي الْمَالِ وَالأَهْلِ',
        titleKey: 'duaTravelTitle',
        translitKey: 'duaTravelTranslit',
        transKey: 'duaTravelTrans',
        sources: [DuaSource.muslim('1342')],
        noteKey: 'duaNoteTravel',
      ),
      Dua(
        id: 'lodging',
        arabic:
            'أَعُوذُ بِكَلِمَاتِ اللَّهِ التَّامَّاتِ مِنْ شَرِّ مَا خَلَقَ',
        titleKey: 'duaLodgingTitle',
        translitKey: 'duaLodgingTranslit',
        transKey: 'duaLodgingTrans',
        sources: [DuaSource.muslim('2708')],
        noteKey: 'duaNoteLodging',
      ),
      Dua(
        id: 'graves',
        arabic:
            'السَّلَامُ عَلَيْكُمْ أَهْلَ الدِّيَارِ مِنَ الْمُؤْمِنِينَ وَالْمُسْلِمِينَ وَإِنَّا إِنْ شَاءَ اللَّهُ لَلَاحِقُونَ أَسْأَلُ اللَّهَ لَنَا وَلَكُمُ الْعَافِيَةَ',
        titleKey: 'duaGravesTitle',
        translitKey: 'duaGravesTranslit',
        transKey: 'duaGravesTrans',
        sources: [DuaSource.muslim('975')],
      ),
      Dua(
        id: 'return',
        arabic:
            'لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ، وَلَهُ الْحَمْدُ، وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ، آيِبُونَ تَائِبُونَ عَابِدُونَ سَاجِدُونَ لِرَبِّنَا حَامِدُونَ، صَدَقَ اللَّهُ وَعْدَهُ وَنَصَرَ عَبْدَهُ وَهَزَمَ الأَحْزَابَ وَحْدَهُ',
        titleKey: 'duaReturnTitle',
        translitKey: 'duaReturnTranslit',
        transKey: 'duaReturnTrans',
        sources: [DuaSource.bukhari('1797'), DuaSource.muslim('1344')],
        noteKey: 'duaNoteReturn',
      ),
    ],
  );
}
