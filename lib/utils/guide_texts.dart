import '../l10n/app_localizations.dart';

/// Заголовки и тексты разделов-памяток «Полезного» по ключу `guide…`.
/// Возвращает null, если ключ не относится к памяткам.
String? guideText(String key, AppLocalizations l10n) {
  String withSource(String text) => '$text\n\n— ${l10n.guideSourceNote}';

  return switch (key) {
    'guideGroupPrepare' => l10n.guideGroupPrepare,
    'guideGroupIhram' => l10n.guideGroupIhram,
    'guideGroupRites' => l10n.guideGroupRites,
    'guideGroupKnowledge' => l10n.guideGroupKnowledge,
    'guidePrepareTitle' => l10n.guidePrepareTitle,
    'guidePrepareText' => withSource(l10n.guidePrepareText),
    'guideHajjTypesTitle' => l10n.guideHajjTypesTitle,
    'guideHajjTypesText' => withSource(l10n.guideHajjTypesText),
    'guideMiqatsTitle' => l10n.guideMiqatsTitle,
    'guideMiqatsText' => withSource(l10n.guideMiqatsText),
    'guidePillarsTitle' => l10n.guidePillarsTitle,
    'guidePillarsText' => withSource(l10n.guidePillarsText),
    'guideIhramTitle' => l10n.guideIhramTitle,
    'guideIhramText' => withSource(l10n.guideIhramText),
    'guideFidyaTitle' => l10n.guideFidyaTitle,
    'guideFidyaText' => withSource(l10n.guideFidyaText),
    'guideWomenTitle' => l10n.guideWomenTitle,
    'guideWomenText' => withSource(l10n.guideWomenText),
    'guideOthersTitle' => l10n.guideOthersTitle,
    'guideOthersText' => withSource(l10n.guideOthersText),
    'guideDuaPlacesTitle' => l10n.guideDuaPlacesTitle,
    'guideDuaPlacesText' => withSource(l10n.guideDuaPlacesText),
    'guideHaramTitle' => l10n.guideHaramTitle,
    'guideHaramText' => withSource(l10n.guideHaramText),
    'guideWhatIfTitle' => l10n.guideWhatIfTitle,
    'guideWhatIfText' => withSource(l10n.guideWhatIfText),
    'guideMistakesTitle' => l10n.guideMistakesTitle,
    'guideMistakesText' => withSource(l10n.guideMistakesText),
    'guideMadinahTitle' => l10n.guideMadinahTitle,
    'guideMadinahText' => withSource(l10n.guideMadinahText),
    'guideMeritsTitle' => l10n.guideMeritsTitle,
    'guideMeritsText' => withSource(l10n.guideMeritsText),
    'guideFarewellTitle' => l10n.guideFarewellTitle,
    'guideFarewellText' => withSource(l10n.guideFarewellText),
    _ => null,
  };
}
