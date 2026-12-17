/// Названия месяцев хиджры на языках интерфейса.
///
/// Библиотека hijri_date знает только английский и арабский, поэтому раньше
/// дата на экране «Время молитв» всегда была по-английски («8 Rajab 1448»).
/// Русские названия — в родительном падеже, как «8 января»: «8 раджаба 1448».
/// «Раби ас-сани», «джумада …», «зу-ль-каада» и «зу-ль-хиджжа» не склоняются —
/// так они написаны во всех текстах приложения («10-е зу-ль-хиджжа»).
class HijriMonths {
  HijriMonths._();

  static const Map<String, List<String>> _names = {
    'en': [
      'Muharram', 'Safar', 'Rabi al-Awwal', 'Rabi al-Thani',
      'Jumada al-Ula', 'Jumada al-Thani', 'Rajab', "Sha'ban",
      'Ramadan', 'Shawwal', "Dhu al-Qa'dah", 'Dhu al-Hijjah',
    ],
    'ru': [
      'мухаррама', 'сафара', 'раби аль-авваля', 'раби ас-сани',
      'джумада аль-уля', 'джумада ас-сани', 'раджаба', 'шаабана',
      'рамадана', 'шавваля', 'зу-ль-каада', 'зу-ль-хиджжа',
    ],
    'de': [
      'Muharram', 'Safar', 'Rabi al-Awwal', 'Rabi ath-Thani',
      'Dschumada al-Ula', 'Dschumada ath-Thaniya', 'Radschab', 'Schaban',
      'Ramadan', 'Schawwal', "Dhu l-Qa'da", 'Dhu l-Hiddscha',
    ],
    'fr': [
      'Mouharram', 'Safar', 'Rabi al-Awwal', 'Rabi ath-Thani',
      'Joumada al-Oula', 'Joumada ath-Thania', 'Rajab', 'Chaabane',
      'Ramadan', 'Chawwal', "Dhou al-Qi'da", 'Dhou al-Hidjdja',
    ],
    'id': [
      'Muharram', 'Safar', 'Rabiulawal', 'Rabiulakhir',
      'Jumadilawal', 'Jumadilakhir', 'Rajab', 'Syakban',
      'Ramadan', 'Syawal', 'Zulkaidah', 'Zulhijah',
    ],
    'tr': [
      'Muharrem', 'Safer', 'Rebiülevvel', 'Rebiülahir',
      'Cemaziyelevvel', 'Cemaziyelahir', 'Recep', 'Şaban',
      'Ramazan', 'Şevval', 'Zilkade', 'Zilhicce',
    ],
    'ar': [
      'محرم', 'صفر', 'ربيع الأول', 'ربيع الآخر',
      'جمادى الأولى', 'جمادى الآخرة', 'رجب', 'شعبان',
      'رمضان', 'شوال', 'ذو القعدة', 'ذو الحجة',
    ],
    'ur': [
      'محرم', 'صفر', 'ربیع الاول', 'ربیع الثانی',
      'جمادی الاول', 'جمادی الثانی', 'رجب', 'شعبان',
      'رمضان', 'شوال', 'ذوالقعدہ', 'ذوالحجہ',
    ],
  };

  /// Название месяца [month] (1–12) на языке [languageCode]; неизвестный
  /// язык — английский.
  static String name(int month, String languageCode) {
    final names = _names[languageCode] ?? _names['en']!;
    return names[(month - 1).clamp(0, 11)];
  }

  /// Языки, для которых названия пишутся латиницей (подходит шрифт Cinzel).
  static bool isLatin(String languageCode) =>
      !const {'ru', 'ar', 'ur'}.contains(languageCode);
}
