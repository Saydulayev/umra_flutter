class UmraStep {
  final String id;
  final String
  imageName; // Оставляем для обратной совместимости, но не используем
  final String iconText; // Текст для иконки (например, "IHRAM")
  final String titleKey;
  final int stepNumber;
  final String?
  bannerAsset; // Иллюстрация-фон для строки шага на главном экране
  final String?
  bannerAssetLight; // Светлый вариант для светлой темы (если нарисован)

  const UmraStep({
    required this.id,
    required this.imageName,
    required this.iconText,
    required this.titleKey,
    required this.stepNumber,
    this.bannerAsset,
    this.bannerAssetLight,
  });
}

class HajjStep {
  final String id;
  final String iconText; // Текст для иконки (например, "TARWIYAH")
  final String titleKey; // Ключ для локализации заголовка
  final String?
  subtitleKey; // Ключ для локализации подзаголовка (может быть null)
  final int stepNumber;
  final String? bannerAsset; // иллюстрация для строки на главном экране
  final String?
  bannerAssetLight; // Светлый вариант для светлой темы (если нарисован)

  const HajjStep({
    required this.id,
    required this.iconText,
    required this.titleKey,
    this.subtitleKey,
    required this.stepNumber,
    this.bannerAsset,
    this.bannerAssetLight,
  });
}

// Все шаги Умры
class UmraSteps {
  static const List<UmraStep> allSteps = [
    UmraStep(
      id: 'step1',
      imageName: 'image 1',
      iconText: 'IHRAM',
      titleKey: 'titleIhramScreen',
      stepNumber: 1,
      bannerAsset: 'assets/images/steps/umra_step1_ihram.jpg',
      bannerAssetLight: 'assets/images/steps/umra_step1_ihram_light.jpg',
    ),
    UmraStep(
      id: 'step2',
      imageName: 'image 2',
      iconText: 'TAWAF',
      titleKey: 'titleRoundKaabaScreen',
      stepNumber: 2,
      bannerAsset: 'assets/images/steps/umra_step2_tawaf.jpg',
      bannerAssetLight: 'assets/images/steps/umra_step2_tawaf_light.jpg',
    ),
    UmraStep(
      id: 'step3',
      imageName: 'image 3',
      iconText: 'MAQAM\nIBRAHIM',
      titleKey: 'titlePlaceIbrohimStandScreen',
      stepNumber: 3,
      bannerAsset: 'assets/images/steps/umra_step3_maqam_ibrahim.jpg',
      bannerAssetLight:
          'assets/images/steps/umra_step3_maqam_ibrahim_light.jpg',
    ),
    UmraStep(
      id: 'step4',
      imageName: 'image 4',
      iconText: 'ZAMZAM',
      titleKey: 'titleWaterZamzamScreen',
      stepNumber: 4,
      bannerAsset: 'assets/images/steps/umra_step4_zamzam.jpg',
      bannerAssetLight: 'assets/images/steps/umra_step4_zamzam_light.jpg',
    ),
    UmraStep(
      id: 'step5',
      imageName: 'image 5',
      iconText: 'ISTILAM',
      titleKey: 'titleBlackStoneScreen',
      stepNumber: 5,
      bannerAsset: 'assets/images/steps/umra_step5_istilam.jpg',
      bannerAssetLight: 'assets/images/steps/umra_step5_istilam_light.jpg',
    ),
    UmraStep(
      id: 'step6',
      imageName: 'image 6',
      iconText: "SA'I",
      titleKey: 'titleSafaAndMarvaScreen',
      stepNumber: 6,
      bannerAsset: 'assets/images/steps/umra_step6_sai.jpg',
      bannerAssetLight: 'assets/images/steps/umra_step6_sai_light.jpg',
    ),
    UmraStep(
      id: 'step7',
      imageName: 'image 7',
      iconText: 'HALQ\nTAQSIR',
      titleKey: 'titleShaveHeadScreen',
      stepNumber: 7,
      bannerAsset: 'assets/images/steps/umra_step7_halq.jpg',
      bannerAssetLight: 'assets/images/steps/umra_step7_halq_light.jpg',
    ),
    UmraStep(
      id: 'useful',
      imageName: 'image 8',
      iconText: 'INFO',
      titleKey: 'usefulTitle',
      stepNumber: 8,
      bannerAsset: 'assets/images/steps/umra_step8_useful.jpg',
      bannerAssetLight: 'assets/images/steps/umra_step8_useful_light.jpg',
    ),
  ];
}

// Все шаги Хаджа
class HajjSteps {
  static const List<HajjStep> allSteps = [
    HajjStep(
      id: 'hajj_tarwiyah',
      iconText: 'TARWIYAH',
      titleKey: 'hajjTarwiyahTitle',
      subtitleKey: 'hajjTarwiyahSubtitle',
      stepNumber: 1,
      bannerAsset: 'assets/images/steps/hajj_step1_tarwiyah.jpg',
      bannerAssetLight: 'assets/images/steps/hajj_step1_tarwiyah_light.jpg',
    ),
    HajjStep(
      id: 'hajj_arafat',
      iconText: 'ARAFAT',
      titleKey: 'hajjArafatTitle',
      subtitleKey: 'hajjArafatSubtitle',
      stepNumber: 2,
      bannerAsset: 'assets/images/steps/hajj_step2_arafat.jpg',
      bannerAssetLight: 'assets/images/steps/hajj_step2_arafat_light.jpg',
    ),
    HajjStep(
      id: 'hajj_nahr',
      iconText: 'NAHR',
      titleKey: 'hajjNahrTitle',
      subtitleKey: 'hajjNahrSubtitle',
      stepNumber: 3,
      bannerAsset: 'assets/images/steps/hajj_step3_nahr.jpg',
      bannerAssetLight: 'assets/images/steps/hajj_step3_nahr_light.jpg',
    ),
    HajjStep(
      id: 'hajj_tashriq',
      iconText: 'TASHRIQ',
      titleKey: 'hajjTashriqTitle',
      subtitleKey: 'hajjTashriqSubtitle',
      stepNumber: 4,
      bannerAsset: 'assets/images/steps/hajj_step4_tashriq.jpg',
      bannerAssetLight: 'assets/images/steps/hajj_step4_tashriq_light.jpg',
    ),
    HajjStep(
      id: 'hajj_wada',
      iconText: "WADA'",
      titleKey: 'hajjWadaTitle',
      subtitleKey: null, // Нет подзаголовка для WADA'
      stepNumber: 5,
      bannerAsset: 'assets/images/steps/hajj_step5_wada.jpg',
      bannerAssetLight: 'assets/images/steps/hajj_step5_wada_light.jpg',
    ),
  ];
}
