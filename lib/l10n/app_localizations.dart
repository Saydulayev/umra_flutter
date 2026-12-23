import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_id.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_tr.dart';
import 'app_localizations_ur.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('de'),
    Locale('en'),
    Locale('fr'),
    Locale('id'),
    Locale('ru'),
    Locale('tr'),
    Locale('ur'),
  ];

  /// App name
  ///
  /// In en, this message translates to:
  /// **'Umra'**
  String get appName;

  /// No description provided for @mainScreenNameString.
  ///
  /// In en, this message translates to:
  /// **'UMRA'**
  String get mainScreenNameString;

  /// No description provided for @titleIhramScreen.
  ///
  /// In en, this message translates to:
  /// **'Ihram'**
  String get titleIhramScreen;

  /// No description provided for @titleRoundKaabaScreen.
  ///
  /// In en, this message translates to:
  /// **'Tawaf'**
  String get titleRoundKaabaScreen;

  /// No description provided for @titlePlaceIbrohimStandScreen.
  ///
  /// In en, this message translates to:
  /// **'Maqam Ibrahim'**
  String get titlePlaceIbrohimStandScreen;

  /// No description provided for @titleWaterZamzamScreen.
  ///
  /// In en, this message translates to:
  /// **'Zamzam'**
  String get titleWaterZamzamScreen;

  /// No description provided for @titleBlackStoneScreen.
  ///
  /// In en, this message translates to:
  /// **'Black Stone'**
  String get titleBlackStoneScreen;

  /// No description provided for @titleSafaAndMarvaScreen.
  ///
  /// In en, this message translates to:
  /// **'Safa and Marwa'**
  String get titleSafaAndMarvaScreen;

  /// No description provided for @titleShaveHeadScreen.
  ///
  /// In en, this message translates to:
  /// **'Shave Head'**
  String get titleShaveHeadScreen;

  /// No description provided for @titleSettingsScreen.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get titleSettingsScreen;

  /// No description provided for @titleLinkBookScreen.
  ///
  /// In en, this message translates to:
  /// **'Books'**
  String get titleLinkBookScreen;

  /// No description provided for @usefulTitle.
  ///
  /// In en, this message translates to:
  /// **'Helpful'**
  String get usefulTitle;

  /// No description provided for @stepPrefix.
  ///
  /// In en, this message translates to:
  /// **'Step'**
  String get stepPrefix;

  /// No description provided for @circleString.
  ///
  /// In en, this message translates to:
  /// **'Walkthrough:'**
  String get circleString;

  /// No description provided for @tawafCircleString.
  ///
  /// In en, this message translates to:
  /// **'Circle:'**
  String get tawafCircleString;

  /// No description provided for @sayPassageString.
  ///
  /// In en, this message translates to:
  /// **'Passage:'**
  String get sayPassageString;

  /// No description provided for @addString.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get addString;

  /// No description provided for @resetString.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get resetString;

  /// No description provided for @counterResetConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset the counter?'**
  String get counterResetConfirmTitle;

  /// No description provided for @sayFinishedString.
  ///
  /// In en, this message translates to:
  /// **'Sa´y finished'**
  String get sayFinishedString;

  /// No description provided for @tawafFinishedString.
  ///
  /// In en, this message translates to:
  /// **'Tawaf finished'**
  String get tawafFinishedString;

  /// No description provided for @settingsString.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsString;

  /// No description provided for @selectLanguageSettingsString.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get selectLanguageSettingsString;

  /// No description provided for @feedbackString.
  ///
  /// In en, this message translates to:
  /// **'Feedback'**
  String get feedbackString;

  /// No description provided for @textButtonFeedbackString.
  ///
  /// In en, this message translates to:
  /// **'Feedback'**
  String get textButtonFeedbackString;

  /// No description provided for @evaluateTheAppString.
  ///
  /// In en, this message translates to:
  /// **'EVALUATE THE APP'**
  String get evaluateTheAppString;

  /// No description provided for @textButtonRateTheAppString.
  ///
  /// In en, this message translates to:
  /// **'Rate the App'**
  String get textButtonRateTheAppString;

  /// No description provided for @rateTheAppString.
  ///
  /// In en, this message translates to:
  /// **'Rate the App'**
  String get rateTheAppString;

  /// No description provided for @supportTheDeveloperString.
  ///
  /// In en, this message translates to:
  /// **'Support the App'**
  String get supportTheDeveloperString;

  /// No description provided for @textButtonSupportString.
  ///
  /// In en, this message translates to:
  /// **'Support Developer'**
  String get textButtonSupportString;

  /// No description provided for @appThemeString.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appThemeString;

  /// No description provided for @notificationSettingsString.
  ///
  /// In en, this message translates to:
  /// **'Notification Settings'**
  String get notificationSettingsString;

  /// No description provided for @selectLanguageString.
  ///
  /// In en, this message translates to:
  /// **'Select Language'**
  String get selectLanguageString;

  /// No description provided for @themeAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get themeAuto;

  /// No description provided for @themeShowIllustrations.
  ///
  /// In en, this message translates to:
  /// **'Step illustrations'**
  String get themeShowIllustrations;

  /// No description provided for @themeHeavenly.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeHeavenly;

  /// No description provided for @themeOasis.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeOasis;

  /// No description provided for @themeTurquoise.
  ///
  /// In en, this message translates to:
  /// **'Sea'**
  String get themeTurquoise;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Night'**
  String get themeDark;

  /// No description provided for @themeAppTitle.
  ///
  /// In en, this message translates to:
  /// **'App Theme'**
  String get themeAppTitle;

  /// No description provided for @themeSelectTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose Theme'**
  String get themeSelectTitle;

  /// No description provided for @doneButton.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get doneButton;

  /// No description provided for @backgroundColor.
  ///
  /// In en, this message translates to:
  /// **'Background color'**
  String get backgroundColor;

  /// No description provided for @textColor.
  ///
  /// In en, this message translates to:
  /// **'Text color'**
  String get textColor;

  /// No description provided for @size.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get size;

  /// No description provided for @font.
  ///
  /// In en, this message translates to:
  /// **'Font'**
  String get font;

  /// No description provided for @donateButton.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get donateButton;

  /// No description provided for @selectTheAmount.
  ///
  /// In en, this message translates to:
  /// **'Select the amount:'**
  String get selectTheAmount;

  /// No description provided for @contributionToApplicationDevelopment.
  ///
  /// In en, this message translates to:
  /// **'We made this app free so it can benefit everyone. If you have a desire, you can contribute and become part of this good. Your donation is completely voluntary, one-time, and not related to any subscription or additional features.'**
  String get contributionToApplicationDevelopment;

  /// No description provided for @thirtyMinuteNotifications.
  ///
  /// In en, this message translates to:
  /// **'30 minutes before'**
  String get thirtyMinuteNotifications;

  /// No description provided for @prayerTimeNotifications.
  ///
  /// In en, this message translates to:
  /// **'At prayer time'**
  String get prayerTimeNotifications;

  /// No description provided for @sunriseNotifications.
  ///
  /// In en, this message translates to:
  /// **'Sunrise'**
  String get sunriseNotifications;

  /// No description provided for @openIOSNotificationSettings.
  ///
  /// In en, this message translates to:
  /// **'Open iOS notification settings'**
  String get openIOSNotificationSettings;

  /// No description provided for @soonAvailableText.
  ///
  /// In en, this message translates to:
  /// **'This text has been translated from Russian to other languages using AI. If you notice a translation error, please let us know through feedback.'**
  String get soonAvailableText;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @usefulInfoTitle.
  ///
  /// In en, this message translates to:
  /// **'Useful Information'**
  String get usefulInfoTitle;

  /// No description provided for @etiquetteManners.
  ///
  /// In en, this message translates to:
  /// **'Etiquette and Manners'**
  String get etiquetteManners;

  /// No description provided for @hajjUmrahVirtues.
  ///
  /// In en, this message translates to:
  /// **'Hajj and Umrah Virtues'**
  String get hajjUmrahVirtues;

  /// No description provided for @hajjUmrahObligation.
  ///
  /// In en, this message translates to:
  /// **'Hajj and Umrah Obligation'**
  String get hajjUmrahObligation;

  /// No description provided for @janazaPrayerGuide.
  ///
  /// In en, this message translates to:
  /// **'Janaza Prayer'**
  String get janazaPrayerGuide;

  /// No description provided for @titleJanazaGuide.
  ///
  /// In en, this message translates to:
  /// **'Janaza Prayer'**
  String get titleJanazaGuide;

  /// No description provided for @basicRules.
  ///
  /// In en, this message translates to:
  /// **'Janaza Prayer Guide'**
  String get basicRules;

  /// No description provided for @janazaBasicRules.
  ///
  /// In en, this message translates to:
  /// **'📌 Essential Rules of the Janazah Prayer (Funeral Prayer).\n\nThe prayer is performed while standing, without bowing (ruku\') or prostration (sujood). It consists of four takbirs (saying \'Allahu Akbar\').\n\nAfter each takbir, specific supplications are recited:\n\n1 Surah Al-Fatihah\n\n2 Salawat upon the Prophet ﷺ\n\n3 Dua for the deceased\n\n4 You can make a supplication or conclude the prayer'**
  String get janazaBasicRules;

  /// No description provided for @firstTakbirTitle.
  ///
  /// In en, this message translates to:
  /// **'1. First Takbir'**
  String get firstTakbirTitle;

  /// No description provided for @firstTakbirText.
  ///
  /// In en, this message translates to:
  /// **'Raise your hands to the level of your shoulders or ears and say:\n\nاللَّهُ أَكْبَرُ\n\nAllahu Akbar (\"Allah is the Greatest\")\n\nThen:\n\nRecite Surah Al-Fatihah.'**
  String get firstTakbirText;

  /// No description provided for @secondTakbirTitle.
  ///
  /// In en, this message translates to:
  /// **'2. Second Takbir'**
  String get secondTakbirTitle;

  /// No description provided for @secondTakbirText.
  ///
  /// In en, this message translates to:
  /// **'Say the takbir (without raising the hands):\n\nاللَّهُ أَكْبَرُ - Allahu Akbar\n\nRecite Salawat upon the Prophet ﷺ:\n\nاللَّهُمَّ صَلِّ عَلَىٰ مُحَمَّدٍ وَعَلَىٰ آلِ مُحَمَّدٍ، كَمَا صَلَّيْتَ عَلَىٰ إِبْرَاهِيمَ وَعَلَىٰ آلِ إِبْرَاهِيمَ، إِنَّكَ حَمِيدٌ مَجِيدٌ. اللَّهُمَّ بَارِكْ عَلَىٰ مُحَمَّدٍ وَعَلَىٰ آلِ مُحَمَّدٍ، كَمَا بَارَكْتَ عَلَىٰ إِبْرَاهِيمَ وَعَلَىٰ آلِ إِبْرَاهِيمَ، إِنَّكَ حَمِيدٌ مَجِيدٌ\n\nAllahumma salli \'ala Muhammadin wa \'ala ali Muhammadin, kama sallayta \'ala Ibrahima wa \'ala ali Ibrahima, innaka Hamidun, Majidun. Allahumma, barik \'ala Muhammadin wa \'ala ali Muhammadin kama barakta \'ala Ibrahima wa \'ala ali Ibrahima, innaka Hamidun, Majidun!'**
  String get secondTakbirText;

  /// No description provided for @translateSecondTakbirText.
  ///
  /// In en, this message translates to:
  /// **'\"O Allah, bless Muhammad and his family, as You blessed Ibrahim and Ibrahim\'s family, indeed, You are Praiseworthy, Glorious! O Allah, send blessings to Muhammad and his family, as You sent them to Ibrahim and his family, indeed, You are Praiseworthy, Glorious!\".'**
  String get translateSecondTakbirText;

  /// No description provided for @thirdTakbirTitle.
  ///
  /// In en, this message translates to:
  /// **'3. Third Takbir'**
  String get thirdTakbirTitle;

  /// No description provided for @thirdTakbirText.
  ///
  /// In en, this message translates to:
  /// **'Say the takbir (without raising the hands):\n\nاللَّهُ أَكْبَرُ - Allahu Akbar\n\nRecite the dua for the deceased (if male):\n\nاللَّهُمَّ اغْفِرْ لَهُ، وَارْحَمْهُ،\n\nAllahumma ghfir lahu, warhamhu.\n\nOr:\n\nاللَّهُمَّ اغْفِرْ لَهُ وَارْحَمْهُ، وَعَافِهِ، وَاعْفُ عَنْهُ، وَأَكْرِمْ نُزُلَهُ، وَوَسِّعْ مُدْخَلَهُ، وَاغْسِلْهُ بِالْمَاءِ وَالثَّلْجِ وَالْبَرَدِ، وَنَقِّهِ مِنَ الْخَطَايَا كَمَا نَقَّيْتَ الثَّوْبَ الأبْيَضَ مِنَ الدَّنَسِ، وَأَبْدِلْهُ دَاراً خَيْراً مِنْ دَارِهِ، وَأَهْلاً خَيْراً مِنْ أَهْلِهِ، وَزَوْجاً خَيْرا ًمِنْ زَوَجِهِ، وَأَدْخِلْهُ الْجَنَّةَ، وَأَعِذْهُ مِنْ عَذَابِ الْقَبْرِ وَعَذَابِ النَّارِ\n\nAllahumma ghfir lahu, warhamhu, wa \'afihi, wa\'fu \'anhu, wa akrim nuzulah, wa wassi\' mudkhala, wa ghsilhu bilma\'i, was-salji wal-baradi, wa naqqi-hi mina-l-khataya, kama yunaqqa-s-sawbu-l-abyadu mina-d-danas, wa abdil-hu daran khayran min darihi, wa ahlan khayran min ahlihi, wa zawjan khayran min zawjihi, wa adkhilhu-l-jannata, wa a\'iz-hu min \'azabi-l-qabri wa \'azabi-n-nari.'**
  String get thirdTakbirText;

  /// No description provided for @translateThirdTakbirText.
  ///
  /// In en, this message translates to:
  /// **'Awf ibn Malik reported: \"Once the Messenger of Allah (peace and blessings of Allah be upon him) performed the janaza prayer, and I remembered that, when making dua for the deceased, he said: \'O Allah! Forgive him, and have mercy on him, and grant him relief, and give him a good reception, and make his grave spacious, and wash him with water, snow and hail! Purify him from sins, as You purify white clothes from dirt, and give him in return a house better than his house, and a family better than his family, and a wife better than his wife, and enter him into Paradise and protect him from the torment of the grave and from the torment of the Fire!\'\" - Abu \'Abdur-Rahman said: \"And I even wanted to be in the place of the deceased myself\". Muslim 2/663.'**
  String get translateThirdTakbirText;

  /// No description provided for @duaVariationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Dua Variations Depending on the Deceased'**
  String get duaVariationsTitle;

  /// No description provided for @duaVariationsText.
  ///
  /// In en, this message translates to:
  /// **'📌 If the deceased is one man\n\n- Use the form: لَهُ (lahu)\n\nاللَّهُمَّ اغْفِرْ لَهُ، وَارْحَمْهُ،\n\n(Allahumma ghfir lahu, warhamhu.)\n\n📌 If the deceased is one woman\n\n- Replace all forms from masculine to feminine: لَهَا (laha)\n\nاللَّهُمَّ اغْفِرْ لَهَا، وَارْحَمْهَا،\n\n(Allahumma ghfir laha, warhamha.)\n\n📌 If several deceased (men only)\n\n- Use the masculine plural form: لَهُمْ (lahum)\n\nاللَّهُمَّ اغْفِرْ لَهُمْ، وَارْحَمْهُمْ،\n\n(Allahumma ghfir lahum, warhamhum.)\n\n📌 If several deceased (women only)\n\n- Use the feminine plural form: لَهُنَّ (lahunna)\n\nاللَّهُمَّ اغْفِرْ لَهُنَّ، وَارْحَمْهُنَّ،\n\n(Allahumma ghfir lahunna, warhamhunna.)\n\n📌 If it is unknown whether the deceased was a man or a woman, or if several deceased (men and women together), use the form: لَهُمْ (lahum).\n\nاللَّهُمَّ اغْفِرْ لَهُمْ، وَارْحَمْهُمْ،\n\n(Allahumma ghfir lahum, warhamhum.)'**
  String get duaVariationsText;

  /// No description provided for @fourthTakbirTitle.
  ///
  /// In en, this message translates to:
  /// **'4. Fourth Takbir'**
  String get fourthTakbirTitle;

  /// No description provided for @fourthTakbirText.
  ///
  /// In en, this message translates to:
  /// **'Say the takbir (without raising the hands):\n\nاللَّهُ أَكْبَرُ - Allahu Akbar\n\nYou can make a supplication, but it is not obligatory.'**
  String get fourthTakbirText;

  /// No description provided for @fourthTakbirAdditionalInfo.
  ///
  /// In en, this message translates to:
  /// **'On the permissibility of making dua for the deceased after the fourth takbir.\n\nIt is reported that when \'Abdullah ibn Abu Awf performed the janaza prayer over his daughter, he said the takbir four times. After saying it the fourth time, he stood for as long as it took between two takbirs, asking Allah for forgiveness for his daughter and making dua for her, then said: \"This is how the Messenger of Allah (peace and blessings of Allah be upon him) did it\" al-Hakim 1/512. See \"Sahih Sunan Ibn Majah\" 1220.'**
  String get fourthTakbirAdditionalInfo;

  /// No description provided for @taslimTitle.
  ///
  /// In en, this message translates to:
  /// **'Conclusion (Taslim)'**
  String get taslimTitle;

  /// No description provided for @taslimText.
  ///
  /// In en, this message translates to:
  /// **'📌 You can say the taslim once to the right or twice (to the right and to the left).\n\nThe Messenger of Allah (peace and blessings of Allah be upon him), when performing the janaza prayer, did both one and two greetings, but he did one greeting more often.'**
  String get taslimText;

  /// No description provided for @translateText.
  ///
  /// In en, this message translates to:
  /// **'Translation'**
  String get translateText;

  /// No description provided for @sincerity.
  ///
  /// In en, this message translates to:
  /// **'Sincerity'**
  String get sincerity;

  /// No description provided for @laws.
  ///
  /// In en, this message translates to:
  /// **'Laws'**
  String get laws;

  /// No description provided for @choiceOfCompanions.
  ///
  /// In en, this message translates to:
  /// **'Choice of Companions'**
  String get choiceOfCompanions;

  /// No description provided for @financialIndependence.
  ///
  /// In en, this message translates to:
  /// **'Financial Independence'**
  String get financialIndependence;

  /// No description provided for @nobleManners.
  ///
  /// In en, this message translates to:
  /// **'Noble Manners'**
  String get nobleManners;

  /// No description provided for @zikrAndPrayers.
  ///
  /// In en, this message translates to:
  /// **'Zikr and Prayers'**
  String get zikrAndPrayers;

  /// No description provided for @cautionInRelationships.
  ///
  /// In en, this message translates to:
  /// **'Caution in Relationships'**
  String get cautionInRelationships;

  /// No description provided for @atonementAndRewards.
  ///
  /// In en, this message translates to:
  /// **'Atonement and Rewards'**
  String get atonementAndRewards;

  /// No description provided for @hajjForWomen.
  ///
  /// In en, this message translates to:
  /// **'Hajj for Women'**
  String get hajjForWomen;

  /// No description provided for @perfectHajj.
  ///
  /// In en, this message translates to:
  /// **'Perfect Hajj'**
  String get perfectHajj;

  /// No description provided for @followingTheSunnah.
  ///
  /// In en, this message translates to:
  /// **'Following the Sunnah'**
  String get followingTheSunnah;

  /// No description provided for @hajjObligationEvidence.
  ///
  /// In en, this message translates to:
  /// **'Hajj Obligation Evidence'**
  String get hajjObligationEvidence;

  /// No description provided for @umrahObligationEvidence.
  ///
  /// In en, this message translates to:
  /// **'Umrah Obligation Evidence'**
  String get umrahObligationEvidence;

  /// No description provided for @conclusion.
  ///
  /// In en, this message translates to:
  /// **'Conclusion'**
  String get conclusion;

  /// No description provided for @preparation_before_ihram_title.
  ///
  /// In en, this message translates to:
  /// **'Preparation before Ihram'**
  String get preparation_before_ihram_title;

  /// No description provided for @preparation_before_ihram_text.
  ///
  /// In en, this message translates to:
  /// **'Before entering the state of Ihram (i.e., before the intention and beginning of Talbiyah), it is recommended:\n\nPerform ghusl (full ablution), this is sunnah.\n\nPrepare yourself according to \"fitrah\": trim nails, remove pubic and underarm hair (men should also trim their mustache), so that you don\'t have to do this while in Ihram.\n\nMen should apply perfume to the body after ghusl (not on Ihram clothing).\n\nPut on Ihram clothing (men - izaar and rida; women - regular modest clothing, without niqab and gloves while in Ihram).\n\nIf it is time for obligatory prayer - perform it, then at the Miqat make intention for Umrah and recite Talbiyah - from this moment you are in Ihram, and its prohibitions begin to apply.'**
  String get preparation_before_ihram_text;

  /// No description provided for @hajj_step1_preparation_text.
  ///
  /// In en, this message translates to:
  /// **'Before entering the state of Ihram (i.e., before the intention and beginning of Talbiyah), it is recommended:\n\nPerform ghusl (full ablution), this is sunnah.\n\nPrepare yourself according to \"fitrah\": trim nails, remove pubic and underarm hair (men should also trim their mustache), so that you don\'t have to do this while in Ihram.\n\nMen should apply perfume to the body after ghusl (not on Ihram clothing).\n\nPut on Ihram clothing (men - izaar and rida; women - regular modest clothing, without niqab and gloves while in Ihram).\n\nIf it is time for obligatory prayer - perform it, then make intention for Hajj and recite Talbiyah - from this moment you are in Ihram, and its prohibitions begin to apply.\n\n📌 Where to enter Ihram for Hajj:\n• Tamattu (you have already performed Umrah and left Ihram) — on the 8th of Dhu al-Hijjah, at the place where you are staying in Makkah.\n• Qiran (Umrah and Hajj together) and Ifrad (Hajj only) — at the Miqat. If you are already in Ihram, there is no need to enter it again on the 8th.'**
  String get hajj_step1_preparation_text;

  /// No description provided for @step1EnterIhram.
  ///
  /// In en, this message translates to:
  /// **'\nEnter the state of Ihram at the designated place (Miqat).\n'**
  String get step1EnterIhram;

  /// No description provided for @step1WhenEnteringIhram.
  ///
  /// In en, this message translates to:
  /// **'When entering the state of Ihram, say:'**
  String get step1WhenEnteringIhram;

  /// No description provided for @step1FirstArabic.
  ///
  /// In en, this message translates to:
  /// **'لَبَّيْكَ اللَّهُمَّ بِعُمْرَةٍ'**
  String get step1FirstArabic;

  /// No description provided for @step1TurnToQiblah.
  ///
  /// In en, this message translates to:
  /// **'\nLabbayka Allahumma bi-´umrah.\n\nHere I am before You, O Allah, [performing] Umrah.\n\nTurn your face towards the Qibla and say:\n'**
  String get step1TurnToQiblah;

  /// No description provided for @step1SecondArabic.
  ///
  /// In en, this message translates to:
  /// **'اَللَّهُمَّ هَذِهِ عُمْرَةٌ لَا رِيَاءَ فِيهَا وَلَا سُمْعَةَ'**
  String get step1SecondArabic;

  /// No description provided for @step1OAllahUmrah.
  ///
  /// In en, this message translates to:
  /// **'Allahumma hazihi \'umrah, la riya\'a fiha wa la sum\'ah.\n\nO Allah, this Umrah - there is no showing off or seeking fame in it!\n\n\nThen begin loudly reciting the Talbiyah:\n'**
  String get step1OAllahUmrah;

  /// No description provided for @step1ThirdArabic.
  ///
  /// In en, this message translates to:
  /// **'لَبَّيْكَ اللَّهُمَّ لَبَّيْكَ، لَبَّيْكَ لاَ شَرِيكَ لَكَ لَبَّيْكَ،\nإِنَّ الْحَمْدَ، وَالنِّعْمَةَ، لَكَ وَالْمُلْكَ، لاَ شَرِيكَ لَكَ'**
  String get step1ThirdArabic;

  /// No description provided for @step1Labbayka.
  ///
  /// In en, this message translates to:
  /// **'Labbayka Allahumma labbayk! Labbayka laa shariika laka labbayka! Innal hamda wanni\'mata laka wal mulk, laa shariika lak\n\n(«Here I am, O Allah, here I am! Here I am, there is no partner for You, here I am! Verily, all praise, grace, and sovereignty belong to You. You have no partner.»).\n\n\nUpon reaching the sacred territory of Mecca and seeing the houses of Mecca, one should stop reciting the Talbiyah.'**
  String get step1Labbayka;

  /// No description provided for @step1EnteringSacredMosque.
  ///
  /// In en, this message translates to:
  /// **'\n\nUpon entering the Sacred Mosque with the right foot, say:\n'**
  String get step1EnteringSacredMosque;

  /// No description provided for @step1EnteringSacredMosqueDuaArabic.
  ///
  /// In en, this message translates to:
  /// **'اَللَّهُمَّ صَلِّ عَلَى مُحَمَّدٍ وَ سَلِّمْ،اَللَّهُمَّ افْتَحْ لِي أَبْوَابَ رَحْمَتِكَ'**
  String get step1EnteringSacredMosqueDuaArabic;

  /// No description provided for @step1EnteringSacredMosqueDua.
  ///
  /// In en, this message translates to:
  /// **'Allahumma, solli ´ala Muhammadin wa sallim! Allahumma - ftah li abwaba rohmati-ka!\n\nO Allah, bless Muhammad and grant him peace! O Allah, open for me the gates of Your mercy!'**
  String get step1EnteringSacredMosqueDua;

  /// No description provided for @step1ConditioningHajjArabic.
  ///
  /// In en, this message translates to:
  /// **'اَللَّهُمَّ مَحِلِّي حَيْثُ حَبَسْتَنِي'**
  String get step1ConditioningHajjArabic;

  /// No description provided for @step1ConditioningHajj.
  ///
  /// In en, this message translates to:
  /// **'\nConditions for performing Hajj or Umrah.\n'**
  String get step1ConditioningHajj;

  /// No description provided for @step1ConditioningHajjText.
  ///
  /// In en, this message translates to:
  /// **'If a pilgrim is afraid that something might prevent them from completing the Hajj, such as illness or fear, then before reciting the Talbiyah, they may condition their intention for Hajj before the Almighty Lord by saying what the Prophet, peace and blessings be upon him, taught them:\n'**
  String get step1ConditioningHajjText;

  /// No description provided for @step1IhramText1.
  ///
  /// In en, this message translates to:
  /// **'«Allahumma mahilli haysu habastani»\n\n«O Allah, my place of exiting Ihram is wherever You have detained me».\n\nThis hadith is considered sahih (authentic). See also «Sahih Abi Dawud» (1776).\n\nTherefore, if a pilgrim acts in this way and is prevented by something or falls ill, then he is allowed to exit the state of ihram during the performance of hajj or umrah, and he will not have to sacrifice an animal as atonement and repeat the hajj, unless it was his first mandatory hajj, which in this case he would have to repeat again.'**
  String get step1IhramText1;

  /// No description provided for @step1UmrahForParents.
  ///
  /// In en, this message translates to:
  /// **'\n\nUmrah for parents\n'**
  String get step1UmrahForParents;

  /// No description provided for @step1UmrahForFatherArabic.
  ///
  /// In en, this message translates to:
  /// **'لَبَّيْكَ ٱللّٰهُمَّ بِعُمْرَةٍ عَنْ أَبِي'**
  String get step1UmrahForFatherArabic;

  /// No description provided for @step1UmrahForFather.
  ///
  /// In en, this message translates to:
  /// **'Labbayka Allahumma bi-\'umrah \'an abi (father\'s name) - \"O Allah, I am performing \'umrah for my father (name).\"'**
  String get step1UmrahForFather;

  /// No description provided for @step1UmrahForMotherArabic.
  ///
  /// In en, this message translates to:
  /// **'لَبَّيْكَ ٱللّٰهُمَّ بِعُمْرَةٍ عَنْ أُمِّي'**
  String get step1UmrahForMotherArabic;

  /// No description provided for @step1UmrahForMother.
  ///
  /// In en, this message translates to:
  /// **'Labbayka Allahumma bi-\'umrah \'an ummi (mother\'s name) - \"O Allah, I am performing \'umrah for my mother (name).\"'**
  String get step1UmrahForMother;

  /// No description provided for @step1UmrahForOtherArabic.
  ///
  /// In en, this message translates to:
  /// **'لَبَّيْكَ ٱللّٰهُمَّ بِعُمْرَةٍ عَنْ'**
  String get step1UmrahForOtherArabic;

  /// No description provided for @step1UmrahForOther.
  ///
  /// In en, this message translates to:
  /// **'Labbayka Allahumma bi-\'umrah \'an (person\'s name) - \"O Allah, I am performing \'umrah for (person\'s name).\"'**
  String get step1UmrahForOther;

  /// No description provided for @step1UmrahForFatherTitle.
  ///
  /// In en, this message translates to:
  /// **'Umrah for father:'**
  String get step1UmrahForFatherTitle;

  /// No description provided for @step1UmrahForMotherTitle.
  ///
  /// In en, this message translates to:
  /// **'Umrah for mother:'**
  String get step1UmrahForMotherTitle;

  /// No description provided for @step1UmrahForOtherTitle.
  ///
  /// In en, this message translates to:
  /// **'Umrah for another person:'**
  String get step1UmrahForOtherTitle;

  /// No description provided for @step1UmrahForParentsExplanation.
  ///
  /// In en, this message translates to:
  /// **'If you want to perform Umrah for your parents or another person, instead of the usual Talbiyah, recite one of the given formulas, adding after the words \"abi\" (father), \"ummi\" (mother) or simply after the word \"\'an\" the name of the person for whom Umrah is being performed. After pronouncing the Talbiyah with the mention of the name, all other actions, supplications (dua) and remembrances of Allah (dhikr) are performed as usual, as if you are doing Umrah for yourself. The only difference is the intention.'**
  String get step1UmrahForParentsExplanation;

  /// No description provided for @step2KaabaText1.
  ///
  /// In en, this message translates to:
  /// **'\nCircumambulation (Tawaf) around the Kaaba.'**
  String get step2KaabaText1;

  /// No description provided for @step2KaabaText2.
  ///
  /// In en, this message translates to:
  /// **'\nBegin the sevenfold circumambulation (Tawaf) around the Kaaba.\nFrom the beginning of this tawaf until its completion, men should bare their right shoulder.\n\nAfter that, the pilgrim touches the Black Stone with their hand and kisses it.\n\nIf it\'s not possible to kiss the Black Stone, one should touch it with their hand.\n\nIf it is not possible to touch and kiss the Black Stone, then face it, point to it with your right hand and say «Allahu Akbar»  (Allah is Great). (All of this should be done during each round of circumambulation around the Kaaba.)\n'**
  String get step2KaabaText2;

  /// No description provided for @step2KaabaText3.
  ///
  /// In en, this message translates to:
  /// **'Begin the sevenfold circumambulation (tawaf) of the Kaaba from the Black Stone. Completing a circuit from the Black Stone to the Black Stone is counted as one circuit. At the start of each new circuit, point with your right hand to the Black Stone and say the takbir. For the first three circuits, men walk at a quick pace (ramal) from the Black Stone to the Yemeni Corner, and at a normal, calm pace between the Yemeni Corner and the Black Stone (al-Bukhari, 1602). The remaining four circuits are performed at a normal pace throughout. If possible, touch the Yemeni corner during each circuit. Every time you pass between the Yemeni corner and the Black Stone, say:\n'**
  String get step2KaabaText3;

  /// No description provided for @step2KaabaText4.
  ///
  /// In en, this message translates to:
  /// **'Rabbana, atina fid-dunya hasanatan wa fil-akhiroti hasanatan wa qina azaba-n-nar\n\n(«Our Lord, grant us the good of this world and the good of the Hereafter, and protect us from the torment of the Fire!», Surah Al-Baqarah, verse 201).'**
  String get step2KaabaText4;

  /// No description provided for @step2DuaArabic.
  ///
  /// In en, this message translates to:
  /// **'رَبَّنَا آتِنَا فِي الدُّنْيَا حَسَنَةً وَفِي الْآخِرَةِ حَسَنَةً وَقِنَا عَذَابَ النَّارِ'**
  String get step2DuaArabic;

  /// No description provided for @step2TakbirArabic.
  ///
  /// In en, this message translates to:
  /// **'الله أكبر'**
  String get step2TakbirArabic;

  /// No description provided for @step3PrayerAfterTawaf.
  ///
  /// In en, this message translates to:
  /// **'Prayer after circumambulating(tawaf) the Kaaba'**
  String get step3PrayerAfterTawaf;

  /// No description provided for @step3CompletedSevenCircuits.
  ///
  /// In en, this message translates to:
  /// **'\nHaving completed the seven rounds around the Kaaba, the man covers his right shoulder. Then head towards the place of Ibrahim\'s standing and say:\n'**
  String get step3CompletedSevenCircuits;

  /// No description provided for @step3ArabicText.
  ///
  /// In en, this message translates to:
  /// **'وَاتَّخِذُوا مِن مَّقَامِ إِبْرَاهِيمَ مُصَلًّى'**
  String get step3ArabicText;

  /// No description provided for @step3PlaceOfStanding.
  ///
  /// In en, this message translates to:
  /// **'Wa-ttahizu mim-maqomi Ibrohima musollya.\n\nAnd take, [O believers], from the standing place of Ibrahim a place of prayer» (Surah Al-Baqarah, verse 125).\n\nIf possible, at the Station of Ibrahim or any place in the Sacred Mosque, perform two rak\'ahs of prayer. Remember to place a barrier in front of you so that no one passes between you and the barrier.\nIn the first rak\'ah after reciting Surah 1 «Al-Fatihah = The Opening», recite Surah 109 «Al-Kafirun = The Disbelievers», and in the second rak\'ah after Surah «Al-Fatihah», recite Surah 112 «Al-Ikhlas = The Purity of Faith». After completing the prayer, head to the Zamzam water source.'**
  String get step3PlaceOfStanding;

  /// No description provided for @step4DrinkingZamzam.
  ///
  /// In en, this message translates to:
  /// **'\nDrinking Zamzam water.'**
  String get step4DrinkingZamzam;

  /// No description provided for @step4ZamzamText.
  ///
  /// In en, this message translates to:
  /// **'\nDrink water and pour it over your head.\n\nJabir (may Allah be pleased with him) narrated: «The Prophet (peace be upon him) went to the well of Zamzam, drank from it and poured it over his head.» This hadith is authentic, and it is reported in Ahmad (3/394), Ibn Khuzaymah (4/305). The authenticity of the hadith is confirmed by az-Zarkashi, Badr al-Din al-Ayni, and Shu\'ayb al-Arnaut. See «Umdat al-Qari» (9/227), «Hashiya \'ala al-Manasik» (p. 263), «Tahridj al-Musnad» (15243).\n\nFrom the words of Jabir (may Allah be pleased with him), it is reported that the Messenger of Allah (peace be upon him) said: «The water of Zamzam helps to achieve what it is drunk for.» This hadith is reported in Ahmad (3/357), Ibn Majah (3062), and Al-Hakim (1739). The authenticity of the hadith has been confirmed by scholars such as Sufyan ibn \'Uyaynah, Al-Munziri, Ad-Dumyati, Ibn Al-Qayyim, Az-Zarkashi, Ibn Hajar, and Al-Albani. See «Al-Mudjalasa» (509), «Al-Matjar Ar-Rabih» (982), «Zadul-Ma\'ad» (4/393), «Al-Maqasid Al-Hasanah» (928), «Faidul-Qadir» (7759), and «Sahih At-Targhib» (1165).\n\nAsh-Shawkani said: «This hadith contains evidence that drinking Zamzam water is beneficial for the drinker, no matter what intention they have, whether it is for the affairs of this world or the Hereafter. The words \'it serves the purpose for which it is drunk\' are general in meaning.» See «Nayl al-Awtar» (5/105).\nAn-Nawawi said: «The meaning of this hadith is that whoever drinks this water for a specific purpose, will attain it. Truly, scholars and righteous people have tried this to achieve their needs, whether in this world or the Hereafter, and they have received it by the grace of Almighty Allah.» See «Tahzib al-asma wa al-lughat» (3/139).'**
  String get step4ZamzamText;

  /// No description provided for @step5ReturnToBlackStone.
  ///
  /// In en, this message translates to:
  /// **'\nReturn to the Black Stone.'**
  String get step5ReturnToBlackStone;

  /// No description provided for @step5ReturnReciteTakbir.
  ///
  /// In en, this message translates to:
  /// **'\nReturn to the Black Stone, saying takbir, and touch it with your hand as explained earlier, or point to it with your hand and say takbir. Allah is Great.'**
  String get step5ReturnReciteTakbir;

  /// No description provided for @step5AllahIsGreat.
  ///
  /// In en, this message translates to:
  /// **'\nAllahu Akbar.\n'**
  String get step5AllahIsGreat;

  /// No description provided for @step5TakbirArabic.
  ///
  /// In en, this message translates to:
  /// **'الله أكبر'**
  String get step5TakbirArabic;

  /// No description provided for @step6SafaAndMarwa.
  ///
  /// In en, this message translates to:
  /// **'\nSafa and Marwa'**
  String get step6SafaAndMarwa;

  /// No description provided for @step6HeadTowardsSafa.
  ///
  /// In en, this message translates to:
  /// **'\nGo to the hill of Safa to perform the seven rounds of the ritual walk (sa\'y) between the hills of Safa and Marwa. Begin the sa\'y at the hill of Safa.\n\n\n       As you approach Safa, recite:\n'**
  String get step6HeadTowardsSafa;

  /// No description provided for @step6SurahBaqarahArabic.
  ///
  /// In en, this message translates to:
  /// **'إِنَّ الصَّفَا وَالْمَرْوَةَ مِنْ شَعَائِرِ اللهِ ۖ فَمَنْ حَجَّ الْبَيْتَ أَوِ اعْتَمَرَ فَلَا جُنَاحَ عَلَيْهِ أَنْ يَطَّوَّفَ بِهِمَا ۚ وَمَنْ تَطَوَّعَ خَيْرًا فَإِنَّ اللهَ شَاكِرٌ عَلِيمٌ'**
  String get step6SurahBaqarahArabic;

  /// No description provided for @step6SurahBaqarahVerse.
  ///
  /// In en, this message translates to:
  /// **'Inna Ssofaa wal-Marwata min sha\'aaa\'iril laah, faman hajjal Baita awi\'tamaro falaa junaaha \'alaihi ayyatt´owwafa bihimaa, wa man tat´owwa\'a hoyron fa-inna-LLAha Shakirun ´alim.\n\n«Indeed, as-Safa and al-Marwah are among the symbols of Allah. So whoever makes Hajj to the House or performs \'umrah - there is no blame upon him for walking between them. And whoever volunteers good - then indeed, Allah is appreciative and Knowing.» (Surah Al-Baqarah, verse 158.\n\n    Then say:\n'**
  String get step6SurahBaqarahVerse;

  /// No description provided for @step6SurahBaqarahText.
  ///
  /// In en, this message translates to:
  /// **'Inna-s-Safa wal-Marwata min sha\'a\'iri-llah, fa-man hajja-l-bayta awi-\'tamara fala junaha \'alayhi ayy-yat\'tawwafa bihima, wa man tatawwa\'a khayran fa-inna-llaha Shakirun \'alim.\n\n\"Indeed, as-Safa and al-Marwah are among the symbols of Allah. Whoever performs Hajj to the Kaaba or \'Umrah, he will not commit a sin if he passes between them. And if anyone voluntarily does a good deed, then indeed Allah is Appreciative, Knowing.\" (Surah \"Al-Baqarah\", verse 158)'**
  String get step6SurahBaqarahText;

  /// No description provided for @step6WeBeginArabic.
  ///
  /// In en, this message translates to:
  /// **'نَبْدَأُ بِمَا بَدَأَ اللهُ بِهِ'**
  String get step6WeBeginArabic;

  /// No description provided for @step6WeBegin.
  ///
  /// In en, this message translates to:
  /// **'Nabdau bima badaa-Llahu bihi'**
  String get step6WeBegin;

  /// No description provided for @step6WeBeginText.
  ///
  /// In en, this message translates to:
  /// **'«We begin with that with which Allah began.»\n\nAscend to the hill of Safa, turn your face towards the Kaaba, and say:\n'**
  String get step6WeBeginText;

  /// No description provided for @step6RemembranceArabic.
  ///
  /// In en, this message translates to:
  /// **'اَلله أَكْبَرُ الله أَكْبَرُ الله أَكْبَرُ، لَا إِلَهَ إِلَّا اللهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَ لَهُ الْحَمْدُ، يُحْيِي وَ يُمِيتُ ، وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ، لَا إِلٰهَ إِلَّا اللهُ وَحْدَهُ لَا شَرِيكَ لَهُ، أَنْجَزَ وَعْدَهُ، وَنَصَرَ عَبْدَهُ، وَهَزَمَ الْأَحْزَابَ وَحْدَهُ.'**
  String get step6RemembranceArabic;

  /// No description provided for @step6RemembranceTitle.
  ///
  /// In en, this message translates to:
  /// **'Remembrance of Allah during the Sa\'i of Safa and Marwa.'**
  String get step6RemembranceTitle;

  /// No description provided for @step6RemembranceText.
  ///
  /// In en, this message translates to:
  /// **'Allahu Akbar! Allahu Akbar! Allahu Akbar!\nLa ilaha illa-Llahu wahdahu la sharika lahu. Lahul mulku wa lahul hamdu yuhyi wa yumitu wa huwa \'ala kulli shay\'in qodir. La ilaha illa-Llahu wahdahu la sharika lah, anjaza wa\'dahu, wa nasaro \'abdahu, wa hazamal ahzaba wahdahu\n\n«Allah is the Greatest, Allah is the Greatest, Allah is the Greatest!\nThere is no deity except Allah, the One without any partners! To Him belongs the power and to Him belongs all praise. He gives life and causes death, and He has power over all things. There is no deity except Allah, the One without any partners! He fulfilled His promise, aided His servant, and alone defeated the hostile tribes.»\n\nRecite these words three times, raising your hands for supplication (dua) after the first and second recitations. Then begin walking from Safa to Marwa. Walking from Safa to Marwa counts as one round, and the return from Marwa to Safa counts as the second round. At the top of Marwa, repeat the same pattern: zikr — dua — zikr — dua — zikr, raising your hands for dua after the first and second recitations. This zikr and dua should be repeated every time you ascend Safa or Marwa, except for the seventh and final round. Upon reaching the first green marker, men should run until the second marker, and the rest of the path should be walked at a normal pace.\n\nDuring the Sa\'i ritual, you can supplicate to Allah with the following prayer\n'**
  String get step6RemembranceText;

  /// No description provided for @step6DuasDuringSaiArabic.
  ///
  /// In en, this message translates to:
  /// **'رَبِّ اغْفِرْ وَ ارْحَمْ، إِنَّكَ أَنْتَ الْأَعَزُّ الْاَكْرَمُ.'**
  String get step6DuasDuringSaiArabic;

  /// No description provided for @step6DuasDuringSaiTitle.
  ///
  /// In en, this message translates to:
  /// **'Du\'a during the Sa\'i ritual of Safa and Marwa.'**
  String get step6DuasDuringSaiTitle;

  /// No description provided for @step6DuasDuringSaiText.
  ///
  /// In en, this message translates to:
  /// **'Rabbi-ghfir wa rham, innaka anta a´azzul-akram\n\n«O Lord, forgive and have mercy, for You are the Most Great and Generous!»,\n\nThere is nothing wrong with this, as this supplication is established by a whole group of righteous predecessors.\n\nAfter the seventh round, the pilgrim ceases to recite Zikr and Dua on the Marwa hill. This marks the completion of the Sa\'i ritual.\n\nPrayer upon exiting the Sacred Mosque. After completing the seventh circuit on the hill of Marwa, exit the Sacred Mosque with your left foot, saying:\n'**
  String get step6DuasDuringSaiText;

  /// No description provided for @step6ExitingSacredMosqueArabic.
  ///
  /// In en, this message translates to:
  /// **'اَللَّهُمَّ صَلِّ عَلَى مُحَمَّدٍ وَ سَلِّمْ ، اَللَّهُمَّ إِنِّي أَسْأَلُكَ مِنْ فَضْلِكَ.'**
  String get step6ExitingSacredMosqueArabic;

  /// No description provided for @step6ExitingSacredMosqueTitle.
  ///
  /// In en, this message translates to:
  /// **'Du\'a upon exiting the Sacred Mosque.'**
  String get step6ExitingSacredMosqueTitle;

  /// No description provided for @step6ExitingSacredMosqueText.
  ///
  /// In en, this message translates to:
  /// **'Allahumma solli \'ala Muhammadin wa sallim! Allahumma, inni as\'aluka min fadlika!\n\nO Allah, bless Muhammad and grant him peace! O Allah, indeed, I ask You for Your Mercy!'**
  String get step6ExitingSacredMosqueText;

  /// No description provided for @step6RemembranceDuringSai.
  ///
  /// In en, this message translates to:
  /// **'Allahu akbar! Allahu akbar! Allahu akbar!\n\nLa ilaha illa-llahu wahdahu la sharika lahu! Lahul-mulku wa lahul-hamdu yuhyi wa yumitu wa huwa \'ala kulli shay\'in qadir! La ilaha illa llahu wahdahu la sharika lahu anjaza wa\'dahu, wa nasara \'abdahu, wa hazama-l-ahzaba wahdahu.\n\n\"Allah is Most Great, Allah is Most Great, Allah is Most Great!\n\nThere is no deity except Allah, the One, Who has no partner! To Him belongs the dominion and to Him belongs praise, He gives life and causes death, and He has power over all things! There is no deity except Allah, the One, Who has no partner! He fulfilled His promise, helped His servant and alone defeated the hostile tribes\"\n\nSay these words three times, raising your hands for dua after the first and second time. Then begin the passage from the hill of Safa to Marwah. One passage from Safa to Marwah counts as one time, and the return journey is the second. On the hill of Marwah, repeat the same order: dhikr - dua - dhikr - dua - dhikr. These dhikrs and duas should be repeated on each ascent to Safa and Marwah, except for the seventh passage. When reaching the first mark, marked in green, men must run to the second mark. The rest of the journey is done at a normal pace.\n\nDuring the Sa\'i ritual, you can turn to Allah with such a supplication:'**
  String get step6RemembranceDuringSai;

  /// No description provided for @step6DuasDuringSai.
  ///
  /// In en, this message translates to:
  /// **'Rabbi-ghfir wa-rham, innaka antal-a\'azzu-l-akram\n\n\"Lord, forgive and have mercy, for You are the Most Great and Most Generous!\",\n\nthere is nothing wrong with this, as this supplication is established from a whole group of righteous predecessors.\n\nUpon completion of the seventh round, the pilgrim no longer recites dhikr and dua on the hill of Marwah. This means that the Sa\'i ritual is complete.\n\nSupplication upon exiting the Sacred Mosque. After completing the seventh passage on the hill of Marwah, exit the Sacred Mosque with your left foot, saying:'**
  String get step6DuasDuringSai;

  /// No description provided for @step6ExitingSacredMosque.
  ///
  /// In en, this message translates to:
  /// **'Allahumma, salli \'ala Muhammadin wa sallim! Allahumma, inni as\'alu-ka min fadli-ka!\n\nO Allah, bless Muhammad and grant him peace! O Allah, indeed, I ask You for Your Mercy!'**
  String get step6ExitingSacredMosque;

  /// No description provided for @step7ShavingHead.
  ///
  /// In en, this message translates to:
  /// **'\nShaving the head or trimming the hair.'**
  String get step7ShavingHead;

  /// No description provided for @step7MenShortenHair.
  ///
  /// In en, this message translates to:
  /// **'\nThen the man evenly trims his hair on his head or shaves it off, while the woman shortens her hair by about a fingertip.\n\nNote:\nIt is preferable for those who have arrived for Hajj to trim their hair if they do not have enough time for it to grow back before Hajj, as shaving the head is done during Hajj. For those who have come only to perform Umrah (without Hajj), it is better to shave the head.\n\nThe complete exit from the state of Ihram. With this, the Umrah is completed. The man removes the Ihram attire. The restrictions that were applicable in the state of Ihram are lifted.'**
  String get step7MenShortenHair;

  /// No description provided for @step7DuaAtEnd.
  ///
  /// In en, this message translates to:
  /// **'\nIn conclusion, I ask Allah, the Almighty, to accept all our good deeds and preserve the reward for them until the Day when we meet Him,\n\"The Day when neither wealth nor children will be of any benefit, except for those who come to Allah with a sound heart\"\n(Surah Ash-Shu\'ara, Ayahs 88–89).\n\nI also ask Allah to grant the full reward to everyone who contributed to the development, improvement, and dissemination of this application — whether through advice, knowledge, financial support, or kind words — for every Umrah performed with its help.\nAs the Messenger of Allah (peace and blessings be upon him) said:\n\"Whoever points to a good deed will have a reward equal to that of the one who does it\"\n(Sahih Muslim, No. 1893).\n\nPraise be to Allah, the Lord of the worlds!'**
  String get step7DuaAtEnd;

  /// No description provided for @etiquetteMannersText1.
  ///
  /// In en, this message translates to:
  /// **'The most important thing that a person performing Hajj and \'Umrah is obliged to do is sincerity before Allah. He must get rid of showing off and desire for fame in order to receive reward for this Hajj and this \'Umrah.\n\nIt is reported from Abu Huraira, may Allah be pleased with him, that the Messenger of Allah, may Allah bless him and grant him peace, said: \"Allah the Most High said: \'I am completely independent of partners. If someone does something not only for Me but also for someone else, I will reject both him and his polytheism!\'\" Muslim, 2985.\n\nIt is also reported that the Messenger of Allah, may Allah bless him and grant him peace, said: \"O Allah, (make this) Hajj one in which there is neither showing off nor desire for fame!\" Ibn Majah, 2890.'**
  String get etiquetteMannersText1;

  /// No description provided for @etiquetteMannersText2.
  ///
  /// In en, this message translates to:
  /// **'A person who wants to perform Hajj and \'Umrah should make an effort to study the rulings related to Hajj and \'Umrah in order to perform them based on knowledge.'**
  String get etiquetteMannersText2;

  /// No description provided for @etiquetteMannersText3.
  ///
  /// In en, this message translates to:
  /// **'A person performing Hajj and \'Umrah should try to choose the best companions for the journey to Hajj, in order to benefit from them both in knowledge and in behavior.\n\nIt is reported from Abu Musa al-Ash\'ari, may Allah be pleased with him, that the Messenger of Allah, may Allah bless him and grant him peace, said: \"The example of a righteous companion and a bad one is like that of a perfume seller and a blacksmith\'s bellows. As for the perfume seller, he will either give you a gift, or you will buy something from him, or you will smell the fragrance emanating from him. As for the one who blows the bellows, he will either burn your clothes, or you will smell the stench emanating from him.\" al-Bukhari 5534, Muslim 2628.'**
  String get etiquetteMannersText3;

  /// No description provided for @etiquetteMannersText4.
  ///
  /// In en, this message translates to:
  /// **'A person performing Hajj and \'Umrah should have a certain amount of money with them so as not to need the money of other people.\n\nIt is reported from Abu Sa\'id al-Khudri, may Allah be pleased with him, that the Prophet, may Allah bless him and grant him peace, said: \"Whoever strives for self-restraint, Allah will guide him to self-restraint, and whoever tries to be self-sufficient, Allah will save him from the need to turn to others.\" al-Bukhari, 1469; Muslim, 1053.'**
  String get etiquetteMannersText4;

  /// No description provided for @etiquetteMannersText5.
  ///
  /// In en, this message translates to:
  /// **'A person performing Hajj and \'Umrah should adorn themselves with noble manners and treat other people in the best way.\n\nIt is reported from Abu Dharr, may Allah be pleased with him, that the Prophet, may Allah bless him and grant him peace, said: \"Fear Allah wherever you are! After a bad deed, do a good deed that will erase it, and maintain the best manners in your dealings with people.\" at-Tirmidhi, 1987.\n\nIt is reported from \'Abdullah ibn \'Amr ibn al-\'As, may Allah be pleased with him and his father, that the Prophet, may Allah bless him and grant him peace, said: \"Let the one who wishes to be removed from the Fire and entered into Paradise be a believer in Allah and the Last Day when death comes to him, and let him treat people the same way he wishes people to treat him.\" Muslim, 1844.'**
  String get etiquetteMannersText5;

  /// No description provided for @etiquetteMannersText6.
  ///
  /// In en, this message translates to:
  /// **'A person performing Hajj and \'Umrah should occupy themselves with remembrance of Allah (dhikr), supplications to Him (du\'a) and requests for forgiveness (istighfar). He should protect his tongue from everything except good speech. He should occupy all his time with what will benefit him both in this worldly life and in the Hereafter.\n\nIt is reported from Abu Huraira, may Allah be pleased with him, that the Messenger of Allah, may Allah bless him and grant him peace, said: \"Let the one who believes in Allah and the Last Day speak good or remain silent.\" al-Bukhari, 6018; Muslim, 47.\n\nIt is reported from Ibn \'Abbas, may Allah be pleased with him and his father, that the Messenger of Allah, may Allah bless him and grant him peace, said: \"Two blessings that many people are deprived of: health and free time.\" al-Bukhari, 6412.'**
  String get etiquetteMannersText6;

  /// No description provided for @etiquetteMannersText7.
  ///
  /// In en, this message translates to:
  /// **'A person performing Hajj and \'Umrah should beware of offending other people with their word or deed.\n\nThe Prophet, may Allah bless him and grant him peace, said: \"A Muslim is one who does not harm (other) Muslims with his tongue and his hands.\" al-Bukhari, 10; Muslim, 41.\n\nLet a Muslim also beware of harming other Muslims with the foul smell of cigarette smoke, if he himself smokes. And this is despite the fact that he is already obliged to quit smoking and repent to Allah. Indeed, smoking harms health and destroys his property.\n\nA Muslim should strive to adhere to the above-mentioned good moral qualities always and everywhere, but especially during his journey to Hajj or \'Umrah.'**
  String get etiquetteMannersText7;

  /// No description provided for @hajjUmrahVirtuesText1.
  ///
  /// In en, this message translates to:
  /// **'Authentic hadiths from the Messenger of Allah, may Allah bless him and grant him peace, have come about the virtue of Hajj and \'Umrah. Let us cite some of them:\n\nIt is reported from Abu Huraira, may Allah be pleased with him, that the Messenger of Allah, may Allah bless him and grant him peace, said: \"Performing \'Umrah until the next \'Umrah serves as expiation for the sins committed between them, and as for the perfect Hajj, there is no reward for it except Paradise.\" al-Bukhari, 1773; Muslim, 1349.\n\nIt is reported from Ibn Mas\'ud, may Allah be pleased with him, that the Messenger of Allah, may Allah bless him and grant him peace, said: \"Perform Hajj and \'Umrah regularly, for they remove poverty and sins just as the blacksmith\'s bellows remove slag from iron, gold and silver. And for the perfect Hajj there is no reward except Paradise.\" at-Tirmidhi, 810; an-Nasa\'i, 2631.\n\nIt is reported from Ibn \'Abbas, may Allah be pleased with him and his father, that the Messenger of Allah, may Allah bless him and grant him peace, said: \"Perform Hajj and \'Umrah regularly, for they remove poverty and sins just as the blacksmith\'s bellows remove slag from iron.\" an-Nasa\'i, 2630.'**
  String get hajjUmrahVirtuesText1;

  /// No description provided for @hajjUmrahVirtuesText2.
  ///
  /// In en, this message translates to:
  /// **'It is reported from the words of the mother of the believers \'Aisha, may Allah be pleased with her, that she once said: \"O Messenger of Allah, we consider jihad to be the best deed, so should we not take part in it?\" The Prophet, may Allah bless him and grant him peace, replied: \"No! The best jihad for you (women) is the perfect Hajj.\" al-Bukhari, 1520.\n\nAlso in another version it is reported that \'Aisha, may Allah be pleased with her, said: \"O Messenger of Allah, should women perform jihad?\" The Prophet, may Allah bless him and grant him peace, replied: \"They should perform jihad in which there is no fighting, and that is Hajj and \'Umrah.\" Ibn Majah, 2901.'**
  String get hajjUmrahVirtuesText2;

  /// No description provided for @hajjUmrahVirtuesText3.
  ///
  /// In en, this message translates to:
  /// **'It is reported from Abu Huraira, may Allah be pleased with him, that the Prophet, may Allah bless him and grant him peace, said: \"Whoever performs Hajj for the sake of Allah, without approaching his wife and without committing anything sinful and unworthy, will return home as he was on the day his mother gave birth to him.\" al-Bukhari, 1521; Muslim, 1350.\n\nIt is also reported that the Prophet, may Allah bless him and grant him peace, said to \'Amr ibn al-\'As, may Allah be pleased with him: \"Do you not know that Islam destroys everything that was before, and hijrah destroys everything that was before, and Hajj destroys everything that was before?\" Muslim, 121.\n\nThe perfect Hajj (mentioned in the above hadiths) is one that conforms to the Sunnah of the Messenger of Allah, may Allah bless him and grant him peace.'**
  String get hajjUmrahVirtuesText3;

  /// No description provided for @hajjUmrahVirtuesText4.
  ///
  /// In en, this message translates to:
  /// **'It is reported from Jabir, may Allah be pleased with him, that the Prophet, may Allah bless him and grant him peace, said: \"Learn your religious rites from me, for I do not know - perhaps after this Hajj of mine I will never perform pilgrimage again.\" Muslim, 1297.\n\nIn another version of this hadith it is reported that the Prophet, may Allah bless him and grant him peace, said: \"O people, learn your religious rites from me, for I do not know - perhaps I will not perform Hajj again after this year.\" an-Nasa\'i, 3062.'**
  String get hajjUmrahVirtuesText4;

  /// No description provided for @hajjUmrahObligationObligationEvidence.
  ///
  /// In en, this message translates to:
  /// **'Performing Hajj and \'Umrah is obligatory once in a lifetime, and whoever performs them more than once, it will be considered voluntary worship.\n\nAlso, Hajj and \'Umrah may become obligatory after making a vow (nadhr). If a person has made a vow before Allah to perform Hajj or \'Umrah, then it is obligatory to fulfill one\'s vow.\n\nIf a person has already begun to perform voluntary Hajj or \'Umrah, then he is obliged to complete them, for Allah said: \"Complete Hajj and \'Umrah for Allah.\" (Surah al-Baqarah, verse 196)\n\nThe performance of Hajj is obligatory due to evidence from the Quran and Sunnah, as well as by the consensus of Muslims (ijma\').\nAllah the Most High said: \"And [due] to Allah from the people is a pilgrimage to the House - for whoever is able to find thereto a way. But whoever disbelieves - then indeed, Allah is free from need of the worlds.\" (Surah Ali \'Imran, verse 97)\n\nThe Prophet, may Allah bless him and grant him peace, said: \"Islam is built on five (pillars): testifying that there is no deity worthy of worship except Allah and that Muhammad is the Messenger of Allah, performing prayer, paying zakat, performing Hajj and fasting in Ramadan.\" al-Bukhari, 8; Muslim, 16.\nAnd also: \"(The essence of) Islam is that you testify that there is no deity worthy of worship except Allah and that Muhammad is the Messenger of Allah, perform prayer, give zakat, fast during Ramadan and perform Hajj to the House, if you are able to do so.\" Muslim, 8.\n\nIt is also reported that Abu Huraira, may Allah be pleased with him, said: \"Once the Messenger of Allah, may Allah bless him and grant him peace, addressed us with a sermon and said: \'O people, Hajj has been made obligatory for you, so perform it.\' One man asked: \'Every year, O Messenger of Allah?\' - however, the Prophet, may Allah bless him and grant him peace, remained silent until he asked his question three times. Then the Messenger of Allah, may Allah bless him and grant him peace, said: \'If I say: \'Yes\' it will definitely become your obligation, but you will not be able to fulfill it.\'\" Muslim, 1337.\n\nAnd Muslims are unanimous that Hajj is obligatory for one in whom all the conditions of the obligation of Hajj are combined.'**
  String get hajjUmrahObligationObligationEvidence;

  /// No description provided for @hajjUmrahObligationEvidenceUmrahObligation.
  ///
  /// In en, this message translates to:
  /// **'As for \'Umrah, the following hadiths indicate its obligation:\n\n1 - It is reported that \'Aisha, may Allah be pleased with her, once asked: \"O Messenger of Allah, should women perform jihad?\" The Messenger of Allah, may Allah bless him and grant him peace, replied: \"Yes, they are obliged to perform jihad in which there is no fighting, and that is Hajj and \'Umrah.\" Ahmad, 6/165; Ibn Majah, 2901.\nAfter citing this hadith, Ibn Khuzaymah, may Allah have mercy on him, said: \"In the words of the Prophet, may Allah bless him and grant him peace: \'...they are obliged to perform jihad in which there is no fighting, and that is Hajj and \'Umrah,\' there is an explanation that \'Umrah is as obligatory as Hajj.\" See \"Sahih Ibn Khuzaymah,\" hadith No. 3074.\n\n2 - It is reported from \'Umar, may Allah be pleased with him, that the Messenger of Allah, may Allah bless him and grant him peace, said: \"The essence of Islam is that you testify that there is no deity worthy of worship except Allah and that Muhammad is the Messenger of Allah, and also perform prayer, give zakat, perform Hajj and \'Umrah, perform full ablution after sexual impurity, and also perform minor ablution properly and fast in the month of Ramadan.\" See \"Sahih Ibn Khuzaymah,\" hadith No. 3065. And also this hadith is in ad-Daraqutni, 2/282.\n\n3 - It is reported from Abu Razin al-\'Uqayli that once he came to the Prophet, may Allah bless him and grant him peace, and said: \"O Messenger of Allah, indeed, my father is very old and cannot perform either Hajj or \'Umrah, and cannot even sit in the saddle.\" The Prophet, may Allah bless him and grant him peace, replied: \"Perform Hajj and \'Umrah for your father.\" at-Tirmidhi, 930.\n\n4 - It is reported from as-Subay\'i ibn Ma\'bad that once he said to \'Umar ibn al-Khattab, may Allah be pleased with him: \"O Commander of the Faithful, indeed, I was a Bedouin and professed Christianity, and then I accepted Islam. I strive to go on jihad, but I found that Hajj and \'Umrah are prescribed for me. I asked about this from one person from my people, and he said to me: \'Perform Hajj and \'Umrah together and sacrifice an animal from what will be easy for you,\' and I performed them together.\" Then \'Umar said: \"You were guided to the Sunnah of your Prophet, may Allah bless him and grant him peace.\" Abu Dawud, 1799.'**
  String get hajjUmrahObligationEvidenceUmrahObligation;

  /// No description provided for @hajjUmrahObligationConcludingEvidence.
  ///
  /// In en, this message translates to:
  /// **'Hajj and \'Umrah are obligatory for those who have the conditions for performing them. Muslims are unanimous in the obligation of Hajj when all conditions are met. It is important to note that Hajj and \'Umrah that are performed after a vow or have been started must be completed.'**
  String get hajjUmrahObligationConcludingEvidence;

  /// No description provided for @feedbackDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Feedback'**
  String get feedbackDialogTitle;

  /// No description provided for @feedbackDialogMessage.
  ///
  /// In en, this message translates to:
  /// **'Could not open email app.\n\nPlease copy the email address:'**
  String get feedbackDialogMessage;

  /// No description provided for @feedbackDialogCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get feedbackDialogCancel;

  /// No description provided for @feedbackDialogCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get feedbackDialogCopy;

  /// No description provided for @feedbackEmailCopied.
  ///
  /// In en, this message translates to:
  /// **'Email address copied to clipboard'**
  String get feedbackEmailCopied;

  /// No description provided for @feedbackEmailSubject.
  ///
  /// In en, this message translates to:
  /// **'Feedback from Umra App'**
  String get feedbackEmailSubject;

  /// No description provided for @feedbackEmailBody.
  ///
  /// In en, this message translates to:
  /// **'As-Salaamu Alaikum!\n\nI would like to share feedback about the Umra app:\n\n'**
  String get feedbackEmailBody;

  /// No description provided for @donationScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Support the Developer'**
  String get donationScreenTitle;

  /// No description provided for @donationTitle.
  ///
  /// In en, this message translates to:
  /// **'Donation'**
  String get donationTitle;

  /// No description provided for @donationSmall.
  ///
  /// In en, this message translates to:
  /// **'Small Donation'**
  String get donationSmall;

  /// No description provided for @donationSmallDescription.
  ///
  /// In en, this message translates to:
  /// **'A small amount to support development'**
  String get donationSmallDescription;

  /// No description provided for @donationMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium Donation'**
  String get donationMedium;

  /// No description provided for @donationMediumDescription.
  ///
  /// In en, this message translates to:
  /// **'A medium amount to support development'**
  String get donationMediumDescription;

  /// No description provided for @donationLarge.
  ///
  /// In en, this message translates to:
  /// **'Large Donation'**
  String get donationLarge;

  /// No description provided for @donationLargeDescription.
  ///
  /// In en, this message translates to:
  /// **'A large amount to support development'**
  String get donationLargeDescription;

  /// No description provided for @donationProductsNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Donation products are temporarily unavailable. Please try again later.'**
  String get donationProductsNotAvailable;

  /// No description provided for @donationInfo.
  ///
  /// In en, this message translates to:
  /// **'Your donation helps support the development and improvement of the app. All donations are voluntary and do not provide additional features.'**
  String get donationInfo;

  /// No description provided for @donationSuccessMessage.
  ///
  /// In en, this message translates to:
  /// **'Payment completed successfully. May Allah reward you!'**
  String get donationSuccessMessage;

  /// No description provided for @donationProcessing.
  ///
  /// In en, this message translates to:
  /// **'Processing...'**
  String get donationProcessing;

  /// No description provided for @donationErrorBillingUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Billing service is temporarily unavailable. Please try again later.'**
  String get donationErrorBillingUnavailable;

  /// No description provided for @donationErrorDeveloperError.
  ///
  /// In en, this message translates to:
  /// **'An error occurred while processing the payment. Please try again later.'**
  String get donationErrorDeveloperError;

  /// No description provided for @donationErrorFeatureNotSupported.
  ///
  /// In en, this message translates to:
  /// **'This feature is not supported on your device.'**
  String get donationErrorFeatureNotSupported;

  /// No description provided for @donationErrorItemAlreadyOwned.
  ///
  /// In en, this message translates to:
  /// **'This item has already been purchased.'**
  String get donationErrorItemAlreadyOwned;

  /// No description provided for @donationErrorItemUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Item is temporarily unavailable. Please try again later.'**
  String get donationErrorItemUnavailable;

  /// No description provided for @donationErrorServiceDisconnected.
  ///
  /// In en, this message translates to:
  /// **'Connection to the billing service was lost. Please try again.'**
  String get donationErrorServiceDisconnected;

  /// No description provided for @donationErrorServiceUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Billing service is temporarily unavailable. Please try again later.'**
  String get donationErrorServiceUnavailable;

  /// No description provided for @donationErrorUserCanceled.
  ///
  /// In en, this message translates to:
  /// **'Payment was canceled.'**
  String get donationErrorUserCanceled;

  /// No description provided for @donationErrorNetworkError.
  ///
  /// In en, this message translates to:
  /// **'Network error. Please check your internet connection and try again.'**
  String get donationErrorNetworkError;

  /// No description provided for @donationErrorUnknown.
  ///
  /// In en, this message translates to:
  /// **'An error occurred while processing the payment. Please try again later.'**
  String get donationErrorUnknown;

  /// No description provided for @donationErrorBillingUnavailableInit.
  ///
  /// In en, this message translates to:
  /// **'Google Play Billing is unavailable. Make sure your device supports Google Play Services.'**
  String get donationErrorBillingUnavailableInit;

  /// No description provided for @donationErrorInitializationFailed.
  ///
  /// In en, this message translates to:
  /// **'Payment system initialization error. Please try again later.'**
  String get donationErrorInitializationFailed;

  /// No description provided for @donationErrorLoadProductsFailed.
  ///
  /// In en, this message translates to:
  /// **'Error loading products. Please try again later.'**
  String get donationErrorLoadProductsFailed;

  /// No description provided for @donationErrorPurchaseStartFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to start purchase. Please try again.'**
  String get donationErrorPurchaseStartFailed;

  /// No description provided for @donationErrorProductsNotFound.
  ///
  /// In en, this message translates to:
  /// **'Products not found. Possible reasons:\n1. Products are not yet activated in Google Play Console (may take several hours)\n2. App is not published in the test track\n3. Incorrect product IDs\n4. Need to sign in to Google Play with a test account'**
  String get donationErrorProductsNotFound;

  /// No description provided for @audioLoadError.
  ///
  /// In en, this message translates to:
  /// **'Error loading audio'**
  String get audioLoadError;

  /// No description provided for @mecca.
  ///
  /// In en, this message translates to:
  /// **'Mecca'**
  String get mecca;

  /// No description provided for @medina.
  ///
  /// In en, this message translates to:
  /// **'Medina'**
  String get medina;

  /// No description provided for @fajr.
  ///
  /// In en, this message translates to:
  /// **'Fajr'**
  String get fajr;

  /// No description provided for @sunrise.
  ///
  /// In en, this message translates to:
  /// **'Sunrise'**
  String get sunrise;

  /// No description provided for @dhuhr.
  ///
  /// In en, this message translates to:
  /// **'Dhuhr'**
  String get dhuhr;

  /// No description provided for @asr.
  ///
  /// In en, this message translates to:
  /// **'Asr'**
  String get asr;

  /// No description provided for @maghrib.
  ///
  /// In en, this message translates to:
  /// **'Maghrib'**
  String get maghrib;

  /// No description provided for @isha.
  ///
  /// In en, this message translates to:
  /// **'Isha'**
  String get isha;

  /// No description provided for @qiyam.
  ///
  /// In en, this message translates to:
  /// **'Qiyam'**
  String get qiyam;

  /// No description provided for @prayerTimeIn.
  ///
  /// In en, this message translates to:
  /// **'in'**
  String get prayerTimeIn;

  /// No description provided for @prayerTimesTitle.
  ///
  /// In en, this message translates to:
  /// **'Prayer Times'**
  String get prayerTimesTitle;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @prayerTimeLoadError.
  ///
  /// In en, this message translates to:
  /// **'Failed to load prayer times. Please try again later.'**
  String get prayerTimeLoadError;

  /// No description provided for @hajjTarwiyahTitle.
  ///
  /// In en, this message translates to:
  /// **'Day of Tarwiyah'**
  String get hajjTarwiyahTitle;

  /// No description provided for @hajjTarwiyahSubtitle.
  ///
  /// In en, this message translates to:
  /// **'8th of Dhu al-Hijjah'**
  String get hajjTarwiyahSubtitle;

  /// No description provided for @hajjArafatTitle.
  ///
  /// In en, this message translates to:
  /// **'Day of Arafah'**
  String get hajjArafatTitle;

  /// No description provided for @hajjArafatSubtitle.
  ///
  /// In en, this message translates to:
  /// **'9th of Dhu al-Hijjah'**
  String get hajjArafatSubtitle;

  /// No description provided for @hajjNahrTitle.
  ///
  /// In en, this message translates to:
  /// **'Day of Sacrifice'**
  String get hajjNahrTitle;

  /// No description provided for @hajjNahrSubtitle.
  ///
  /// In en, this message translates to:
  /// **'10th of Dhu al-Hijjah'**
  String get hajjNahrSubtitle;

  /// No description provided for @hajjTashriqTitle.
  ///
  /// In en, this message translates to:
  /// **'Days of Tashriq'**
  String get hajjTashriqTitle;

  /// No description provided for @hajjTashriqSubtitle.
  ///
  /// In en, this message translates to:
  /// **'11th, 12th and 13th of Dhu al-Hijjah'**
  String get hajjTashriqSubtitle;

  /// No description provided for @hajjWadaTitle.
  ///
  /// In en, this message translates to:
  /// **'Farewell Tawaf'**
  String get hajjWadaTitle;

  /// No description provided for @umra.
  ///
  /// In en, this message translates to:
  /// **'Umra'**
  String get umra;

  /// No description provided for @hajj.
  ///
  /// In en, this message translates to:
  /// **'Hajj'**
  String get hajj;

  /// No description provided for @hajj_step1_title.
  ///
  /// In en, this message translates to:
  /// **'8th of Dhu al-Hijjah — Day of at-Tarwiyah'**
  String get hajj_step1_title;

  /// No description provided for @hajj_step1_ihram_title.
  ///
  /// In en, this message translates to:
  /// **'Entering the state of Ihram'**
  String get hajj_step1_ihram_title;

  /// No description provided for @hajj_step1_ihram_text.
  ///
  /// In en, this message translates to:
  /// **'Enter the state of ihram at your place of residence after dawn (fajr) and before noon (zuhr).\n\nMake the intention to perform Hajj and say:'**
  String get hajj_step1_ihram_text;

  /// No description provided for @hajj_step1_ihram_arabic.
  ///
  /// In en, this message translates to:
  /// **'لَبَّيْكَ اللَّهُمَّ بِحَجٍّ'**
  String get hajj_step1_ihram_arabic;

  /// No description provided for @hajj_step1_ihram_transliteration.
  ///
  /// In en, this message translates to:
  /// **'Lyabbay-ka Llahumma bi-hajj'**
  String get hajj_step1_ihram_transliteration;

  /// No description provided for @hajj_step1_ihram_translation.
  ///
  /// In en, this message translates to:
  /// **'Here I am before You, O Allah, [performing] Hajj.\n\nTurn your face toward the Qiblah and say:'**
  String get hajj_step1_ihram_translation;

  /// No description provided for @hajj_step1_ihram_dua_arabic.
  ///
  /// In en, this message translates to:
  /// **'اللَّهُمَّ هَذِهِ حِجَّةٌ لَا رِيَاءَ فِيهَا وَلَا سُمْعَةَ'**
  String get hajj_step1_ihram_dua_arabic;

  /// No description provided for @hajj_step1_ihram_dua_transliteration.
  ///
  /// In en, this message translates to:
  /// **'Allahumma hazihi hijja la riyā\' fī-hā wa la sum\'ah'**
  String get hajj_step1_ihram_dua_transliteration;

  /// No description provided for @hajj_step1_ihram_dua_translation.
  ///
  /// In en, this message translates to:
  /// **'O Allah, this Hajj is free from showing off and seeking fame!'**
  String get hajj_step1_ihram_dua_translation;

  /// No description provided for @hajj_step1_talbiyah_title.
  ///
  /// In en, this message translates to:
  /// **'Talbiyah'**
  String get hajj_step1_talbiyah_title;

  /// No description provided for @hajj_step1_talbiyah_text.
  ///
  /// In en, this message translates to:
  /// **'Begin reciting the Talbiyah aloud, repeating it continuously until you throw the pebbles at the Large Pillar (on the 10th of Dhu al-Hijjah):'**
  String get hajj_step1_talbiyah_text;

  /// No description provided for @hajj_step1_talbiyah_arabic.
  ///
  /// In en, this message translates to:
  /// **'لَبَّيْكَ اللَّهُمَّ لَبَّيْكَ، لَبَّيْكَ لاَ شَرِيكَ لَكَ لَبَّيْكَ، إِنَّ الْحَمْدَ، وَالنِّعْمَةَ، لَكَ وَالْمُلْكَ، لاَ شَرِيكَ لَكَ'**
  String get hajj_step1_talbiyah_arabic;

  /// No description provided for @hajj_step1_talbiyah_transliteration.
  ///
  /// In en, this message translates to:
  /// **'Lyabbay-ka Llahumma lyabbay-ka! Lyabbay-ka la sharika la-ka lyabbay-ka! Inna l-hamda wa ni\'mata la-ka wa l-mulk la sharika la-ka'**
  String get hajj_step1_talbiyah_transliteration;

  /// No description provided for @hajj_step1_talbiyah_translation.
  ///
  /// In en, this message translates to:
  /// **'Here I am before You, O Allah! Here I am before You! Here I am before You, You have no partner! Here I am before You! Truly, all praise, all blessings, and sovereignty belong to You! You have no partner!'**
  String get hajj_step1_talbiyah_translation;

  /// No description provided for @hajj_step1_mina_title.
  ///
  /// In en, this message translates to:
  /// **'Proceeding to the Valley of Mina'**
  String get hajj_step1_mina_title;

  /// No description provided for @hajj_step1_mina_text.
  ///
  /// In en, this message translates to:
  /// **'Then calmly proceed to the Valley of Mina and perform there:\n• the noon prayer (zuhr),\n• the afternoon prayer (\'asr),\n• the sunset prayer (maghrib),\n• the night prayer (\'isha),\n\nshortening them but not combining them.\n\nSpend the night in the Valley of Mina.'**
  String get hajj_step1_mina_text;

  /// No description provided for @hajj_step2_title.
  ///
  /// In en, this message translates to:
  /// **'9th of Dhu al-Hijjah — Day of Standing at \'Arafat'**
  String get hajj_step2_title;

  /// No description provided for @hajj_step2_arafat_title.
  ///
  /// In en, this message translates to:
  /// **'Proceeding to the Valley of \'Arafat'**
  String get hajj_step2_arafat_title;

  /// No description provided for @hajj_step2_arafat_text.
  ///
  /// In en, this message translates to:
  /// **'Perform the dawn prayer (fajr) in the Valley of Mina, and after sunrise proceed to the Valley of \'Arafat. Continuously recite the Talbiyah and the Takbir (the words \"Allahu Akbar\").\n\nIf possible, stop at the place called Namirah near \'Arafat and remain there until noon. Then proceed to the valley of \'Uranah (before \'Arafat).\n\nListen to the imam\'s sermon, and then, when the time for the noon prayer arrives, perform the noon (zuhr) and afternoon (\'asr) prayers together with him in shortened and combined form. For both of these prayers, one adhan and two iqamahs are pronounced. No additional prayers are performed between these two prayers.'**
  String get hajj_step2_arafat_text;

  /// No description provided for @hajj_step2_standing_title.
  ///
  /// In en, this message translates to:
  /// **'Standing at \'Arafat'**
  String get hajj_step2_standing_title;

  /// No description provided for @hajj_step2_standing_text.
  ///
  /// In en, this message translates to:
  /// **'Then proceed to \'Arafat and remain there until sunset. If possible, stay near the large stones scattered at the foot of Mount Rahmah (Jabal ar-Rahmah). If this is not possible, then the entire Valley of \'Arafat is a place of standing.\n\nOne should stand facing the Qiblah, raising the hands, calling upon Allah with supplications and reciting the Talbiyah.\n\nIt is also highly recommended to recite the following supplication:'**
  String get hajj_step2_standing_text;

  /// No description provided for @hajj_step2_dua_arabic.
  ///
  /// In en, this message translates to:
  /// **'لَا إِلٰهَ إِلَّا اللهُ وَحْدَهُ لَا شَرِيكَ لَهُ لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ'**
  String get hajj_step2_dua_arabic;

  /// No description provided for @hajj_step2_dua_transliteration.
  ///
  /// In en, this message translates to:
  /// **'Lya ilyaha illya Llahu wahda-hu lya sharika lya-hu! Lya-hu l-mulku wa lya-hu l-hamdu wa huwa \'alya kulli shay\'in qadir!'**
  String get hajj_step2_dua_transliteration;

  /// No description provided for @hajj_step2_dua_translation.
  ///
  /// In en, this message translates to:
  /// **'There is no deity except Allah alone, Who has no partner! To Him belongs sovereignty and to Him belongs praise, and He has power over all things!'**
  String get hajj_step2_dua_translation;

  /// No description provided for @hajj_step2_muzdalifah_title.
  ///
  /// In en, this message translates to:
  /// **'Proceeding from \'Arafat to Muzdalifah'**
  String get hajj_step2_muzdalifah_title;

  /// No description provided for @hajj_step2_muzdalifah_text.
  ///
  /// In en, this message translates to:
  /// **'After sunset, proceed from \'Arafat to Muzdalifah, maintaining calmness.'**
  String get hajj_step2_muzdalifah_text;

  /// No description provided for @hajj_step2_night_title.
  ///
  /// In en, this message translates to:
  /// **'Overnight Stay in Muzdalifah'**
  String get hajj_step2_night_title;

  /// No description provided for @hajj_step2_night_text.
  ///
  /// In en, this message translates to:
  /// **'Upon reaching Muzdalifah, perform the sunset (maghrib) and night (\'isha\') prayers in shortened and combined form. The adhan is pronounced, then the iqamah, and the sunset prayer (maghrib) is performed in three rak\'ahs, after which the iqamah is pronounced and the shortened night prayer (\'isha\') is performed in two rak\'ahs. No additional prayers are performed between these two prayers. Then lie down to sleep until dawn.'**
  String get hajj_step2_night_text;

  /// No description provided for @hajj_step3_title.
  ///
  /// In en, this message translates to:
  /// **'10th of Dhu al-Hijjah — Day of Sacrifice'**
  String get hajj_step3_title;

  /// No description provided for @hajj_step3_fajr_title.
  ///
  /// In en, this message translates to:
  /// **'Fajr'**
  String get hajj_step3_fajr_title;

  /// No description provided for @hajj_step3_fajr_text.
  ///
  /// In en, this message translates to:
  /// **'Perform the dawn prayer (fajr) in Muzdalifah at the earliest time prescribed for it.'**
  String get hajj_step3_fajr_text;

  /// No description provided for @hajj_step3_mashaar_title.
  ///
  /// In en, this message translates to:
  /// **'Proceeding to al-Mash\'ar al-Haram'**
  String get hajj_step3_mashaar_title;

  /// No description provided for @hajj_step3_mashaar_text.
  ///
  /// In en, this message translates to:
  /// **'Then proceed to al-Mash\'ar al-Haram (a mountain located in Muzdalifah), ascend it, and face the Qiblah. Pronounce words of praising Allah (al-hamdu li-Llah), glorifying Him (Allahu akbar), and affirming His oneness (la ilyaha illa Llah). Call upon Allah with supplications until it becomes fully light.\n\nIf it is not possible to reach al-Mash\'ar al-Haram, this may be done anywhere in the Valley of Muzdalifah.'**
  String get hajj_step3_mashaar_text;

  /// No description provided for @hajj_step3_mina_title.
  ///
  /// In en, this message translates to:
  /// **'Proceeding to the Valley of Mina'**
  String get hajj_step3_mina_title;

  /// No description provided for @hajj_step3_mina_text.
  ///
  /// In en, this message translates to:
  /// **'Then, before sunrise, proceed from Muzdalifah to Mina, maintaining calmness.'**
  String get hajj_step3_mina_text;

  /// No description provided for @hajj_step3_jamarat_title.
  ///
  /// In en, this message translates to:
  /// **'Throwing Pebbles at the Large Pillar'**
  String get hajj_step3_jamarat_title;

  /// No description provided for @hajj_step3_jamarat_text.
  ///
  /// In en, this message translates to:
  /// **'Upon arriving in the Valley of Mina, collect seven pebbles slightly larger than a pea for throwing at the Large Pillar. If possible, perform this rite before noon. If this is not possible, it may be done before nightfall.\n\nFace the Large Pillar and stand so that Mecca is on your left and Mina is on your right.\n\nThrow the pebbles at the Large Pillar one by one. With each throw of a pebble, pronounce the words \"Allahu akbar\" (\"Allah is the Greatest\").'**
  String get hajj_step3_jamarat_text;

  /// No description provided for @hajj_step3_partial_exit_title.
  ///
  /// In en, this message translates to:
  /// **'Partial Exit from the State of Ihram'**
  String get hajj_step3_partial_exit_title;

  /// No description provided for @hajj_step3_partial_exit_text.
  ///
  /// In en, this message translates to:
  /// **'After throwing the last pebble, stop reciting the Talbiyah, return to your place of residence in Mina, put on regular clothing, and apply perfume. After throwing the pebbles at the Large Pillar, all restrictions of ihram are lifted except for intimate relations.'**
  String get hajj_step3_partial_exit_text;

  /// No description provided for @hajj_step3_sacrifice_title.
  ///
  /// In en, this message translates to:
  /// **'Sacrifice'**
  String get hajj_step3_sacrifice_title;

  /// No description provided for @hajj_step3_sacrifice_text.
  ///
  /// In en, this message translates to:
  /// **'If you have purchased a certificate for the sacrifice of an animal, this is permissible. If not, proceed to the slaughterhouse and perform the sacrifice.'**
  String get hajj_step3_sacrifice_text;

  /// No description provided for @hajj_step3_shaving_title.
  ///
  /// In en, this message translates to:
  /// **'Shaving the Head'**
  String get hajj_step3_shaving_title;

  /// No description provided for @hajj_step3_shaving_text.
  ///
  /// In en, this message translates to:
  /// **'After the sacrifice, a man shaves the hair of his head (which is more preferable) or shortens it evenly (which is less preferable), while a woman shortens her hair by about a fingertip.'**
  String get hajj_step3_shaving_text;

  /// No description provided for @hajj_step3_tawaf_title.
  ///
  /// In en, this message translates to:
  /// **'Main Circumambulation of the Kaaba'**
  String get hajj_step3_tawaf_title;

  /// No description provided for @hajj_step3_tawaf_text.
  ///
  /// In en, this message translates to:
  /// **'Then proceed to Mecca to perform the main circumambulation of the Kaaba (tawaf al-ifadah). There is no need to wear the ihram garments.\n\nUpon entering the Sacred Mosque, perform everything you did during \'umrah: the supplication upon entering the mosque, the sevenfold circumambulation of the Kaaba (tawaf), the two rak\'ahs of additional prayer after the tawaf, drinking water from the Zamzam source, the sevenfold walking between the hills of Safa and Marwah, and the supplication upon exiting the mosque.\n\nAttention! This circumambulation of the Kaaba is performed at a normal walking pace from beginning to end.'**
  String get hajj_step3_tawaf_text;

  /// No description provided for @hajj_step3_attention_title.
  ///
  /// In en, this message translates to:
  /// **'Attention for Those Who Were Unable to Perform the Main Circumambulation on the 10th of Dhu al-Hijjah!'**
  String get hajj_step3_attention_title;

  /// No description provided for @hajj_step3_attention_text.
  ///
  /// In en, this message translates to:
  /// **'A pilgrim who was unable to perform the main circumambulation of the Kaaba before the evening of the 10th of Dhu al-Hijjah must re-enter the state of ihram he was in before throwing the pebbles: he must remove his regular clothing, put on the ihram garments, and remain in the state of ihram until he performs the main circumambulation of the Kaaba. The Prophet ﷺ said:\n\n\"If evening comes upon you before you have circumambulated this House, then you return to the same state of ihram in which you were before throwing the pebbles, until you circumambulate the Kaaba.\" [Abu Dawud. Sunan. No. 1999; Ibn Khuzaymah. Sahih. No. 2958; al-Hakim. Mustadrak. No. 1800; al-Bayhaqi. As-Sunan al-Kubra. No. 9601].'**
  String get hajj_step3_attention_text;

  /// No description provided for @hajj_step3_full_exit_title.
  ///
  /// In en, this message translates to:
  /// **'Complete Exit from the State of Ihram'**
  String get hajj_step3_full_exit_title;

  /// No description provided for @hajj_step3_full_exit_text.
  ///
  /// In en, this message translates to:
  /// **'After completing the walking between Safa and Marwah, the pilgrim fully exits the state of ihram. All restrictions of ihram are lifted, including intimate relations.'**
  String get hajj_step3_full_exit_text;

  /// No description provided for @hajj_step3_return_title.
  ///
  /// In en, this message translates to:
  /// **'Return to the Valley of Mina'**
  String get hajj_step3_return_title;

  /// No description provided for @hajj_step3_return_text.
  ///
  /// In en, this message translates to:
  /// **'After completing the main circumambulation of the Kaaba, return to your place of residence in the Valley of Mina.'**
  String get hajj_step3_return_text;

  /// No description provided for @hajj_step4_title.
  ///
  /// In en, this message translates to:
  /// **'11th, 12th, 13th of Dhu al-Hijjah — Days of at-Tashriq'**
  String get hajj_step4_title;

  /// No description provided for @hajj_step4_stay_title.
  ///
  /// In en, this message translates to:
  /// **'Staying in Mina'**
  String get hajj_step4_stay_title;

  /// No description provided for @hajj_step4_stay_text.
  ///
  /// In en, this message translates to:
  /// **'During the three days (Ayyam at-Tashriq), spend the nights at your place of residence in Mina.'**
  String get hajj_step4_stay_text;

  /// No description provided for @hajj_step4_jamarat_title.
  ///
  /// In en, this message translates to:
  /// **'Throwing Pebbles at the Three Pillars'**
  String get hajj_step4_jamarat_title;

  /// No description provided for @hajj_step4_jamarat_text.
  ///
  /// In en, this message translates to:
  /// **'The time for performing this rite begins after noon and lasts until nightfall. Each day, collect twenty-one pebbles slightly larger than a pea for throwing at the three pillars (seven for each pillar).\n\nProceed to throw the pebbles at the first pillar, maintaining calmness. Face the Small Pillar and stand so that Mecca is on your left and Mina is on your right.\n\nThrow the pebbles at the Small Pillar one by one. With each throw of a pebble, pronounce the words \"Allahu akbar\" (\"Allah is the Greatest\"). After completing the throwing at the first pillar, turn to face the Qiblah, raise your hands, and offer any supplication you wish.\n\nThen proceed to throw the pebbles at the second pillar, maintaining calmness. Face the Middle Pillar and stand so that Mecca is on your left and Mina is on your right.\n\nThrow the pebbles at the Middle Pillar one by one. With each throw of a pebble, pronounce the words \"Allahu akbar\" (\"Allah is the Greatest\"). After completing the throwing at the second pillar, turn to face the Qiblah, raise your hands, and offer any supplication you wish.\n\nThen proceed to throw the pebbles at the third pillar, maintaining calmness. Face the Large Pillar and stand so that Mecca is on your left and Mina is on your right.\n\nThrow the pebbles at the Large Pillar one by one. With each throw of a pebble, pronounce the words \"Allahu akbar\" (\"Allah is the Greatest\"). After completing the throwing at the third and final pillar, move on without offering supplications, unlike the first two times.\n\nThis rite is performed on all three days of at-Tashriq. After completing the throwing of pebbles on the 13th of Dhu al-Hijjah, return to Mecca.'**
  String get hajj_step4_jamarat_text;

  /// No description provided for @hajj_step5_title.
  ///
  /// In en, this message translates to:
  /// **'Farewell Tawaf of the Kaaba'**
  String get hajj_step5_title;

  /// No description provided for @hajj_step5_farewell_text.
  ///
  /// In en, this message translates to:
  /// **'Before departing for home, one should perform the farewell circumambulation of the Kaaba. There is no need to wear the ihram garments.\n\nUpon entering the Sacred Mosque, perform everything you did during \'umrah: the supplication upon entering the mosque, the sevenfold circumambulation of the Kaaba (tawaf), and the supplication upon exiting the mosque.\n\nAttention: this circumambulation of the Kaaba is performed at a normal walking pace from beginning to end. The ritual walking between the hills of Safa and Marwah is not performed.\n\n\nMay Almighty Allah accept your Hajj!'**
  String get hajj_step5_farewell_text;

  /// No description provided for @safarSunnahsTitle.
  ///
  /// In en, this message translates to:
  /// **'Journey'**
  String get safarSunnahsTitle;

  /// No description provided for @safarSunnahsContent.
  ///
  /// In en, this message translates to:
  /// **'Some Sunnahs related to setting out on a journey:\n\n1) Supplication to Allah before setting out on a journey\nIt is narrated from Ibn \'Umar (may Allah be pleased with them both) that when the Messenger of Allah (may Allah bless him and grant him peace) mounted his camel to set out on a journey, he would say three times: \"Allah is the Greatest, Allahu Akbar\", and then say: «Glory be to Him Who has subjected this to us, for we could not have done so by ourselves. And indeed, to our Lord we shall return. O Allah, indeed we ask You in this journey of ours for righteousness and piety, and for deeds that please You. O Allah, make this journey of ours easy for us and shorten its distance for us. O Allah, You will be the Companion on this journey and the Guardian over the family. O Allah, indeed I seek refuge in You from the hardship of travel, from the sorrow caused by what may be seen, and from all evil that may befall wealth and family!»\nسُبْحَانَ الَّذِي سَخَّرَ لَنَا هَذَا وَمَا كُنَّا لَهُ مُقْرِنِينَ وَإِنَّا إِلَى رَبِّنَا لَمُنْقَلِبُونَ\n\nSubhana-llazi sakhkhara lana haza, wa ma kunna lahu muqrinin, wa inna ila Rabbina la-munqalibun!\nاللَّهُمَّ إِنَّا نَسْأَلُكَ فِي سَفَرِنَا هَذَا الْبِرَّ وَالتَّقْوَى وَمِنْ الْعَمَلِ مَا تَرْضَى اللَّهُمَّ هَوِّنْ عَلَيْنَا سَفَرَنَا هَذَا وَاطْوِ عَنَّا بُعْدَهُ اللَّهُمَّ أَنْتَ الصَّاحِبُ فِي السَّفَرِ وَالْخَلِيفَةُ فِي الْأَهْلِ اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنْ وَعْثَاءِ السَّفَرِ وَكَآبَةِ الْمَنْظَرِ وَسُوءِ الْمُنْقَلِبِ فِي الْمَالِ وَالْأَهْلِ\n\nAllahumma, inna nas\'aluka fi safarina hazal-birra, wat-taqwa, wa minal-\'amali ma tarda! Allahumma, hawwin \'alayna safarana haza, watwi \'anna bu\'dahu! Allahumma, Antas-sahibu fis-safari wal-khalifatu fil-ahli, Allahumma, inni a\'uzu bika min wa\'tha\'is-safari, wa kaabatil-manzari, wa su\'il-munqalabi fil-mali wal-ahli!\nWhen returning, he would repeat these words and add:\nآيِبُونَ تَائِبُونَ عَابِدُونَ لِرَبِّنَا حَامِدُونَ\n\nAyibuna, taibuna, \'abiduna li-Rabbina hamidun\n«We return, we repent, we worship, and we praise our Lord». (Sahih Muslim, 1342)\n\nIt is reported that \'Ali ibn Rabi\'a said: «I once saw \'Ali ibn Abi Talib being brought a riding animal so that he could mount it. When he placed his foot in the stirrup, he said:\nبِسْمِ اللَّهِ\n\n\"In the name of Allah\" (Bismi-LLAH), and when he sat upright on it, he said:\nسُبْحَانَ الَّذِي سَخَّرَ لَنَا هَذَا وَمَا كُنَّا لَهُ مُقْرِنِينَ وَإِنَّا إِلَى رَبِّنَا لَمُنْقَلِبُونَ\n\"Glory be to Him Who has subjected this to us, for we could not have done so by ourselves, and indeed, to our Lord we shall return.\" Then he said three times: \"All praise is for Allah\" (الْحَمْدُ لِلَّهِ) and \"Allah is the Greatest\" (الله أكبر), and then said:\n\"Glory be to You! Indeed, I have wronged myself, so forgive me, for none forgives sins except You!\"\nسُبْحَانَكَ إِنِّي قَدْ ظَلَمْتُ نَفْسِي فَاغْفِرْ لِي فَإِنَّهُ لَا يَغْفِرُ الذُّنُوبَ إِلَّا أَنْتَ\n\nSubhana-ka! Inni zalamtu nafsi, faghfir li, fa-innahu la yaghfiru adh-dhunuba illa Ant!\n- after which he laughed. He was asked: \"O Commander of the Believers, why do you laugh?\" He replied: \"I saw the Prophet (may Allah bless him and grant him peace) do exactly what I have just done, then he laughed. So I asked him: \'O Messenger of Allah, why do you laugh?\' He said: \'Indeed, your Lord loves when His servant says:\nرَبِّ اغْفِرْ لِي ذُنُوبِي إِنَّهُ لَا يَغْفِرُ الذُّنُوبَ غَيْرُك\n\n\"My Lord, forgive me my sins, for none forgives sins except You!\"\nRabbi ighfir li dhunubi, innahu la yaghfiru adh-dhunuba ghayruk!\n- and He says: \"He knows that none forgives sins except Me\"\'.» (Sunan at-Tirmidhi, 3446; Abu Dawud, 2602; authenticated by Shaykh al-Albani as Sahih)\n\n2) Setting out on a journey on Thursday; setting out at night\nIt is narrated from Ka\'b ibn Malik (may Allah be pleased with him) that «the Prophet (may Allah bless him and grant him peace) set out for Tabuk on a Thursday and generally liked to set out on journeys on Thursdays». (Sahih al-Bukhari, 2950)\nIt is narrated from Anas that the Messenger of Allah (may Allah bless him and grant him peace) said: \"You should travel at night, for the earth is folded up during the night.\" (Sahih al-Jami\', 4064)\n\n3) Seeking companions and appointing one of them as a leader to whom they obey\nIt is narrated from Ibn \'Umar that the Messenger of Allah (may Allah bless him and grant him peace) said: \"If people knew what I know about traveling alone, no rider would travel alone at night.\" (Al-Bukhari, 2998)\nIt is narrated from Abu Sa\'id and Abu Hurayrah that the Messenger of Allah (may Allah bless him and grant him peace) said: \"If three people set out on a journey, let them appoint one of them as their leader.\" (Sahih al-Jami\', 500)\n\n4) Magnifying Allah when ascending heights and glorifying Him when descending into valleys and passes\nIt is reported that Jabir ibn \'Abdullah (may Allah be pleased with them both) said: «When we ascended, we said: \"Allah is the Greatest,\" and when we descended, we said: \"Glory be to Allah.\"» (Sahih al-Bukhari, 2993)\n\n5) Combining and shortening prayers\nIt is narrated from Anas (may Allah be pleased with him): «The Messenger of Allah (may Allah bless him and grant him peace) combined the Maghrib and \'Isha prayers while traveling.» (Sahih al-Bukhari, 1108)\nIt is narrated from Anas (may Allah be pleased with him): «We set out with the Prophet (may Allah bless him and grant him peace) from Madinah to Makkah, and he prayed two rak\'ahs until we returned to Madinah.» (Sahih al-Bukhari, 1081)\n\n6) Leaving voluntary prayers except Witr, Duha, and 2 rak\'ahs before the Fajr prayer\nAbu Qatadah reported that «the Messenger of Allah (may Allah bless him and grant him peace) would pray two rak\'ahs before the obligatory Fajr prayer while traveling». (Muslim, 681)\nUmm Hani also reported that «on the day of the conquest of Makkah, the Prophet (may Allah bless him and grant him peace) prayed 8 rak\'ahs of Duha prayer». At that time he was traveling. (Al-Bukhari, 357; Muslim, 336)\nIbn \'Umar also reported that «the Prophet (may Allah bless him and grant him peace) would pray Witr while traveling, seated on his riding animal». (Al-Bukhari, 1000)\n\n7) Performing voluntary prayers while seated on a riding animal or transport\nIbn \'Umar reported that «the Prophet (may Allah bless him and grant him peace) would pray Witr while traveling, seated on his riding animal». (Al-Bukhari, 1000)\n\n8) Increasing supplication to Allah while traveling\nThe Messenger of Allah (may Allah bless him and grant him peace) said: «Three supplications are answered: the supplication of the oppressed, the supplication of the traveler, and the supplication of a parent against his child.» (Abu Dawud, 1536; at-Tirmidhi, 1905)\n\n9) Removing what harms travelers from the road\nIt is narrated from Abu Hurayrah (may Allah be pleased with him) that the Messenger of Allah (may Allah bless him and grant him peace) said: «Faith has more than seventy (or sixty) branches, the best of which is saying: \"There is no deity worthy of worship except Allah,\" and the least of which is removing harm from the road. Modesty (haya\') is also a branch of faith.» (Mukhtasar Sahih Muslim, 31)\n\n10) Supplication when stopping at a place\nIt is reported that Khawlah bint Hakim said: \"I heard the Messenger of Allah (may Allah bless him and grant him peace) say: \'If a person stops at any place and says:\n\"I seek refuge in the perfect words of Allah from the evil of what He created!\"\nأَعُوذُ بِكَلِمَاتِ اللَّهِ التَّامَّاتِ مِنْ شَرِّ مَا خَلَقَ\nA\'uzu bikalimati-LLahi-t-tammati min sharri ma khalaq! - nothing will harm him until he leaves that place.\'\" (Muslim, 2708)\n\n11) Returning quickly after completing the purpose of the trip\nIt is narrated from Abu Hurayrah that the Messenger of Allah (may Allah bless him and grant him peace) said: \"Travel is a part of hardship, as it prevents one of you from full comfort in eating, drinking, and sleeping; so when one of you completes the purpose of his trip, let him hasten back to his family.\" (Al-Bukhari, 1804; Muslim, 1927)\n\n12) Returning to one\'s family during the day\nIt is reported that Anas said: \"The Messenger of Allah (may Allah bless him and grant him peace) did not return to his family at night; he usually returned in the morning or in the evening.\" (Al-Bukhari, 1800; Muslim, 1928)\n\n13) Praying 2 rak\'ahs after returning from a journey\nIt is reported that Ka\'b ibn Malik (may Allah be pleased with him) said: «When the Messenger of Allah (may Allah bless him and grant him peace) returned (to Madinah) from a journey, he would first go to the mosque and pray two rak\'ahs, then sit there with the people for some time». (Sahih al-Bukhari, 4418)\n'**
  String get safarSunnahsContent;

  /// No description provided for @openAndroidNotificationSettings.
  ///
  /// In en, this message translates to:
  /// **'Open notification settings'**
  String get openAndroidNotificationSettings;

  /// No description provided for @notificationsString.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsString;

  /// No description provided for @notificationSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationSheetTitle;

  /// No description provided for @notificationSettingsLink.
  ///
  /// In en, this message translates to:
  /// **'Notification Settings'**
  String get notificationSettingsLink;

  /// No description provided for @duaBookNavTitle.
  ///
  /// In en, this message translates to:
  /// **'Du\'a Book'**
  String get duaBookNavTitle;

  /// No description provided for @duaCategoryUmrah.
  ///
  /// In en, this message translates to:
  /// **'Umrah'**
  String get duaCategoryUmrah;

  /// No description provided for @duaCategoryHajj.
  ///
  /// In en, this message translates to:
  /// **'Hajj'**
  String get duaCategoryHajj;

  /// No description provided for @duaDetailTranslitLabel.
  ///
  /// In en, this message translates to:
  /// **'Transliteration'**
  String get duaDetailTranslitLabel;

  /// No description provided for @duaDetailTransLabel.
  ///
  /// In en, this message translates to:
  /// **'Translation'**
  String get duaDetailTransLabel;

  /// No description provided for @duaNiyyahUmrahTitle.
  ///
  /// In en, this message translates to:
  /// **'Intention for Umrah'**
  String get duaNiyyahUmrahTitle;

  /// No description provided for @duaNiyyahUmrahTranslit.
  ///
  /// In en, this message translates to:
  /// **'Labbayka Allahumma bi-´umrah.'**
  String get duaNiyyahUmrahTranslit;

  /// No description provided for @duaNiyyahUmrahTrans.
  ///
  /// In en, this message translates to:
  /// **'Here I am before You, O Allah, [performing] Umrah.'**
  String get duaNiyyahUmrahTrans;

  /// No description provided for @duaIhramUmrahTitle.
  ///
  /// In en, this message translates to:
  /// **'Du\'a of Ihram (Umrah)'**
  String get duaIhramUmrahTitle;

  /// No description provided for @duaIhramUmrahTranslit.
  ///
  /// In en, this message translates to:
  /// **'Allahumma hazihi \'umrah, la riya\'a fiha wa la sum\'ah.'**
  String get duaIhramUmrahTranslit;

  /// No description provided for @duaIhramUmrahTrans.
  ///
  /// In en, this message translates to:
  /// **'O Allah, this Umrah — there is no showing off or seeking fame in it!'**
  String get duaIhramUmrahTrans;

  /// No description provided for @duaTalbiyahTitle.
  ///
  /// In en, this message translates to:
  /// **'Talbiyah'**
  String get duaTalbiyahTitle;

  /// No description provided for @duaTalbiyahTranslit.
  ///
  /// In en, this message translates to:
  /// **'Labbayka Allahumma labbayk! Labbayka laa shariika laka labbayka! Innal hamda wanni\'mata laka wal mulk, laa shariika lak'**
  String get duaTalbiyahTranslit;

  /// No description provided for @duaTalbiyahTrans.
  ///
  /// In en, this message translates to:
  /// **'Here I am, O Allah, here I am! Here I am, there is no partner for You, here I am! Verily, all praise, grace, and sovereignty belong to You. You have no partner.'**
  String get duaTalbiyahTrans;

  /// No description provided for @duaMasjidEnterTitle.
  ///
  /// In en, this message translates to:
  /// **'Du\'a upon Entering the Mosque'**
  String get duaMasjidEnterTitle;

  /// No description provided for @duaMasjidEnterTranslit.
  ///
  /// In en, this message translates to:
  /// **'Allahumma, solli ´ala Muhammadin wa sallim! Allahumma - ftah li abwaba rohmati-ka!'**
  String get duaMasjidEnterTranslit;

  /// No description provided for @duaMasjidEnterTrans.
  ///
  /// In en, this message translates to:
  /// **'O Allah, bless Muhammad and grant him peace! O Allah, open for me the gates of Your mercy!'**
  String get duaMasjidEnterTrans;

  /// No description provided for @duaConditionTitle.
  ///
  /// In en, this message translates to:
  /// **'Du\'a of Stipulation'**
  String get duaConditionTitle;

  /// No description provided for @duaConditionTranslit.
  ///
  /// In en, this message translates to:
  /// **'Allahumma mahilli haysu habastani'**
  String get duaConditionTranslit;

  /// No description provided for @duaConditionTrans.
  ///
  /// In en, this message translates to:
  /// **'O Allah, my place of exiting Ihram is wherever You have detained me.'**
  String get duaConditionTrans;

  /// No description provided for @duaRabbanaTitle.
  ///
  /// In en, this message translates to:
  /// **'Du\'a between the Corners'**
  String get duaRabbanaTitle;

  /// No description provided for @duaRabbanaTranslit.
  ///
  /// In en, this message translates to:
  /// **'Rabbana, atina fid-dunya hasanatan wa fil-akhiroti hasanatan wa qina azaba-n-nar'**
  String get duaRabbanaTranslit;

  /// No description provided for @duaRabbanaTrans.
  ///
  /// In en, this message translates to:
  /// **'Our Lord, grant us the good of this world and the good of the Hereafter, and protect us from the torment of the Fire!'**
  String get duaRabbanaTrans;

  /// No description provided for @duaMaqamIbrahimTitle.
  ///
  /// In en, this message translates to:
  /// **'Verse of Maqam Ibrahim'**
  String get duaMaqamIbrahimTitle;

  /// No description provided for @duaMaqamIbrahimTranslit.
  ///
  /// In en, this message translates to:
  /// **'Wa-ttahizu mim-maqomi Ibrohima musollya.'**
  String get duaMaqamIbrahimTranslit;

  /// No description provided for @duaMaqamIbrahimTrans.
  ///
  /// In en, this message translates to:
  /// **'And take, [O believers], from the standing place of Ibrahim a place of prayer. (Surah Al-Baqarah, verse 125).'**
  String get duaMaqamIbrahimTrans;

  /// No description provided for @duaSafaAyahTitle.
  ///
  /// In en, this message translates to:
  /// **'Verse of Safa and Marwa'**
  String get duaSafaAyahTitle;

  /// No description provided for @duaSafaAyahTranslit.
  ///
  /// In en, this message translates to:
  /// **'Inna Ssofaa wal-Marwata min sha\'aaa\'iril laah, faman hajjal Baita awi\'tamaro falaa junaaha \'alaihi ayyatt´owwafa bihimaa, wa man tat´owwa\'a hoyron fa-inna-LLAha Shakirun ´alim.'**
  String get duaSafaAyahTranslit;

  /// No description provided for @duaSafaAyahTrans.
  ///
  /// In en, this message translates to:
  /// **'Indeed, as-Safa and al-Marwah are among the symbols of Allah. So whoever makes Hajj to the House or performs \'umrah — there is no blame upon him for walking between them. And whoever volunteers good — then indeed, Allah is appreciative and Knowing. (Surah Al-Baqarah, verse 158).'**
  String get duaSafaAyahTrans;

  /// No description provided for @duaNabdauTitle.
  ///
  /// In en, this message translates to:
  /// **'We Begin with What Allah Began'**
  String get duaNabdauTitle;

  /// No description provided for @duaNabdauTranslit.
  ///
  /// In en, this message translates to:
  /// **'Nabdau bima badaa-Llahu bihi'**
  String get duaNabdauTranslit;

  /// No description provided for @duaNabdauTrans.
  ///
  /// In en, this message translates to:
  /// **'We begin with that with which Allah began.'**
  String get duaNabdauTrans;

  /// No description provided for @duaZikrSafaTitle.
  ///
  /// In en, this message translates to:
  /// **'Dhikr on Safa and Marwa'**
  String get duaZikrSafaTitle;

  /// No description provided for @duaZikrSafaTranslit.
  ///
  /// In en, this message translates to:
  /// **'Allahu Akbar! Allahu Akbar! Allahu Akbar! La ilaha illa-Llahu wahdahu la sharika lahu. Lahul mulku wa lahul hamdu yuhyi wa yumitu wa huwa \'ala kulli shay\'in qodir. La ilaha illa-Llahu wahdahu la sharika lah, anjaza wa\'dahu, wa nasaro \'abdahu, wa hazamal ahzaba wahdahu'**
  String get duaZikrSafaTranslit;

  /// No description provided for @duaZikrSafaTrans.
  ///
  /// In en, this message translates to:
  /// **'Allah is the Greatest, Allah is the Greatest, Allah is the Greatest! There is no deity except Allah, the One without any partners! To Him belongs the power and to Him belongs all praise. He gives life and causes death, and He has power over all things. There is no deity except Allah, the One without any partners! He fulfilled His promise, aided His servant, and alone defeated the hostile tribes.'**
  String get duaZikrSafaTrans;

  /// No description provided for @duaRabbiIghfirTitle.
  ///
  /// In en, this message translates to:
  /// **'Du\'a during Sa\'i'**
  String get duaRabbiIghfirTitle;

  /// No description provided for @duaRabbiIghfirTranslit.
  ///
  /// In en, this message translates to:
  /// **'Rabbi-ghfir wa rham, innaka anta a´azzul-akram'**
  String get duaRabbiIghfirTranslit;

  /// No description provided for @duaRabbiIghfirTrans.
  ///
  /// In en, this message translates to:
  /// **'O Lord, forgive and have mercy, for You are the Most Great and Generous!'**
  String get duaRabbiIghfirTrans;

  /// No description provided for @duaMasjidExitTitle.
  ///
  /// In en, this message translates to:
  /// **'Du\'a upon Exiting the Mosque'**
  String get duaMasjidExitTitle;

  /// No description provided for @duaMasjidExitTranslit.
  ///
  /// In en, this message translates to:
  /// **'Allahumma solli \'ala Muhammadin wa sallim! Allahumma, inni as\'aluka min fadlika!'**
  String get duaMasjidExitTranslit;

  /// No description provided for @duaMasjidExitTrans.
  ///
  /// In en, this message translates to:
  /// **'O Allah, bless Muhammad and grant him peace! O Allah, indeed, I ask You for Your Mercy!'**
  String get duaMasjidExitTrans;

  /// No description provided for @duaNiyyahHajjTitle.
  ///
  /// In en, this message translates to:
  /// **'Intention for Hajj'**
  String get duaNiyyahHajjTitle;

  /// No description provided for @duaNiyyahHajjTrans.
  ///
  /// In en, this message translates to:
  /// **'Here I am before You, O Allah, [performing] Hajj.'**
  String get duaNiyyahHajjTrans;

  /// No description provided for @duaIhramHajjTitle.
  ///
  /// In en, this message translates to:
  /// **'Du\'a of Ihram (Hajj)'**
  String get duaIhramHajjTitle;

  /// No description provided for @duaArafatTitle.
  ///
  /// In en, this message translates to:
  /// **'Du\'a on Arafat'**
  String get duaArafatTitle;

  /// No description provided for @notificationPrayerNow.
  ///
  /// In en, this message translates to:
  /// **'Time for {prayer}'**
  String notificationPrayerNow(String prayer);

  /// No description provided for @notificationPrayerSoonTitle.
  ///
  /// In en, this message translates to:
  /// **'Prepare for next prayer'**
  String get notificationPrayerSoonTitle;

  /// No description provided for @notificationPrayerSoon.
  ///
  /// In en, this message translates to:
  /// **'{prayer} in 30 minutes'**
  String notificationPrayerSoon(String prayer);

  /// No description provided for @qiblaTitle.
  ///
  /// In en, this message translates to:
  /// **'Qibla'**
  String get qiblaTitle;

  /// No description provided for @qiblaDegreesFromNorth.
  ///
  /// In en, this message translates to:
  /// **'{degrees}° from North'**
  String qiblaDegreesFromNorth(String degrees);

  /// No description provided for @qiblaAligned.
  ///
  /// In en, this message translates to:
  /// **'You are facing the Qibla'**
  String get qiblaAligned;

  /// No description provided for @qiblaCalibrationHint.
  ///
  /// In en, this message translates to:
  /// **'Compass accuracy is low — move your phone in a figure-eight motion'**
  String get qiblaCalibrationHint;

  /// No description provided for @qiblaLocationDenied.
  ///
  /// In en, this message translates to:
  /// **'Location access is needed to calculate the Qibla direction'**
  String get qiblaLocationDenied;

  /// No description provided for @qiblaLocationServicesOff.
  ///
  /// In en, this message translates to:
  /// **'Location services are turned off'**
  String get qiblaLocationServicesOff;

  /// No description provided for @qiblaNoCompass.
  ///
  /// In en, this message translates to:
  /// **'This device has no compass sensor'**
  String get qiblaNoCompass;

  /// No description provided for @qiblaOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open Settings'**
  String get qiblaOpenSettings;

  /// No description provided for @qiblaLocationError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t determine your location'**
  String get qiblaLocationError;

  /// No description provided for @guideNoteTitle.
  ///
  /// In en, this message translates to:
  /// **'Good to know'**
  String get guideNoteTitle;

  /// No description provided for @guideSourceNote.
  ///
  /// In en, this message translates to:
  /// **'The order of the rites follows the books \"The Hajj of the Prophet ﷺ\" and \"The Rites of Hajj and Umrah\". Sources are given in brackets: surahs of the Qur\'an and hadith numbers. From the Sunan collections, only hadiths that hadith scholars have graded authentic or good are used. If something is unclear, please ask a knowledgeable person.'**
  String get guideSourceNote;

  /// No description provided for @guideIhramTitle.
  ///
  /// In en, this message translates to:
  /// **'Allowed and forbidden in Ihram'**
  String get guideIhramTitle;

  /// No description provided for @guideIhramText.
  ///
  /// In en, this message translates to:
  /// **'1) Allowed\n• Washing yourself and washing your head: the Prophet ﷺ did so in Ihram (al-Bukhari 1840; Muslim 1205). If a few hairs fall out by accident, there is no harm.\n• Sheltering from the sun under an umbrella, in a tent or in a car. During Hajj the Prophet ﷺ was shaded from the sun with a cloth (Muslim 1298).\n• Wearing a watch, glasses, a belt and a money pouch. A man\'s ring must not be gold: the Prophet ﷺ forbade gold rings (al-Bukhari 5864; Muslim 2089).\n• Changing into clean Ihram garments.\n• Cupping (hijama) (al-Bukhari 1836; Muslim 1203).\n• Killing dangerous animals: a crow, a kite, a scorpion, a mouse, a biting dog (al-Bukhari 1828; Muslim 1199).\n\n2) Forbidden for everyone\n• Shaving or cutting hair (Surah al-Baqarah, verse 196). Scholars also include trimming the nails in this. A broken nail may be removed.\n• Using perfume after entering Ihram (al-Bukhari 1838; Muslim 1177).\n• Hunting on land (Surah al-Ma\'idah, verses 95–96).\n• Proposing marriage, getting married, and marrying others off (Muslim 1409).\n• Marital relations, sinning and quarrelling (Surah al-Baqarah, verse 197).\n\n3) Forbidden for men\n• Wearing headgear, a shirt, trousers, socks and other clothes tailored to the shape of the body (al-Bukhari 1542; Muslim 1177). A seam in the cloth is not forbidden in itself.\n• Whoever cannot find an izar may wear trousers, and whoever cannot find sandals may wear leather socks (al-Bukhari 1841; Muslim 1178). They do not need to be cut: at Arafat the Prophet ﷺ allowed them without this condition.\n\n4) Forbidden for women\n• Wearing a niqab and gloves (al-Bukhari 1838). Covering the face from unrelated men with a cloth lowered from the head is allowed.\n\n5) When the restrictions are lifted\n• In Umrah: after Tawaf, sa\'i and shortening or shaving the hair.\n• In Hajj: in two stages. After throwing the pebbles on the 10th everything is allowed except marital relations, even if you have not yet shaved your head. The Prophet ﷺ applied perfume before the main Tawaf (al-Bukhari 1539; Muslim 1189). Whoever has not performed the main Tawaf by evening returns to Ihram (Abu Dawud 1999).\n• After the main Tawaf and sa\'i, everything is allowed.'**
  String get guideIhramText;

  /// No description provided for @guideMiqatsTitle.
  ///
  /// In en, this message translates to:
  /// **'Miqats: where to enter Ihram'**
  String get guideMiqatsTitle;

  /// No description provided for @guideMiqatsText.
  ///
  /// In en, this message translates to:
  /// **'1) The five miqats\n• Dhul-Hulayfah (Abyar Ali): for those coming from Madinah.\n• Al-Juhfah: for those coming from the direction of Sham, Egypt and the west. Today people enter Ihram nearby, in Rabigh.\n• Qarn al-Manazil (as-Sayl al-Kabir): for those coming from the direction of Najd.\n• Yalamlam: for those coming from the direction of Yemen.\n• Dhat Irq: for those coming from the direction of Iraq.\n• The first four were set by the Prophet ﷺ (al-Bukhari 1524; Muslim 1181). According to one hadith, he also set the fifth (Abu Dawud 1739); according to another, it was fixed by Umar for the people of Iraq (al-Bukhari 1531).\n\n2) Which miqat is yours\n• The one your route passes through, even if you live in another country (al-Bukhari 1524).\n• Whoever lives closer to Makkah than the miqat enters Ihram from home, and residents of Makkah enter Ihram for Hajj from Makkah (al-Bukhari 1524).\n• Aisha, whose menstruation had kept her from completing Umrah before Hajj, later performed it from at-Tan\'im, outside the boundary of the Sacred Territory (al-Bukhari 1785).\n\n3) If you are flying\n• Put on the Ihram garments in advance: at home or at the airport.\n• Enter Ihram shortly before the miqat: the intention is in the heart, and aloud you say \"Labbayka Allahumma bi-\'umrah\" or \"Labbayka Allahumma bi-hajj\".\n• Do not fly past the miqat without Ihram. If this happens, go back to the miqat and enter Ihram there.\n\n4) Before the miqat\n• A full bath (ghusl) is recommended, also for women during menstruation and after childbirth (Muslim 1209; Muslim 1218).\n• Men apply perfume to the body before entering Ihram, but not after (al-Bukhari 1539; Muslim 1189). The Ihram garments are not perfumed.\n• There is no special prayer for Ihram. If it is time for an obligatory prayer, pray it and then enter Ihram. In Dhul-Hulayfah it is recommended to pray because the place is blessed (al-Bukhari 1534).\n• Men say the Talbiyah aloud (at-Tirmidhi 829; Abu Dawud 1814).'**
  String get guideMiqatsText;

  /// No description provided for @guideHajjTypesTitle.
  ///
  /// In en, this message translates to:
  /// **'Which Hajj am I performing?'**
  String get guideHajjTypesTitle;

  /// No description provided for @guideHajjTypesText.
  ///
  /// In en, this message translates to:
  /// **'1) All three types are known from the Sunnah\n• On the Farewell Hajj, some Companions entered Ihram for Umrah, others for Hajj and Umrah together, and others for Hajj only (al-Bukhari 1562; Muslim 1211).\n\n2) Tamattu\n• First an Umrah in the months of Hajj, then leaving Ihram. The months of Hajj are Shawwal, Dhu al-Qa\'dah and the beginning of Dhu al-Hijjah.\n• On the 8th of Dhu al-Hijjah, a new Ihram, this time for Hajj (Muslim 1218).\n• Two sa\'is: one for the Umrah and one after the main Tawaf (al-Bukhari 1572).\n• A sacrifice is required (Surah al-Baqarah, verse 196). This does not apply to residents of Makkah.\n• The Hajj steps in this app describe Tamattu.\n\n3) Qiran\n• Umrah and Hajj together in one Ihram. On entering Ihram one says: \"Labbayka \'umratan wa hajjan\" (Muslim 1232).\n• The pilgrim stays in Ihram until the 10th of Dhu al-Hijjah.\n• One sa\'i is enough (Muslim 1213; Muslim 1215).\n• A sacrifice is required.\n\n4) Ifrad\n• Hajj only, without Umrah.\n• One sa\'i is enough.\n• A sacrifice is not obligatory.\n\n5) Which one to choose\n• The Prophet ﷺ told the Companions who had not brought sacrificial animals to make their Hajj Tamattu, and said that he would have done the same had he not brought his animals (al-Bukhari 1785; Muslim 1218).\n• So everyone who has not brought a sacrificial animal performs Tamattu. If you entered Ihram for Ifrad or Qiran without an animal, turn it into an Umrah and leave Ihram after it.\n• Ask your group leader which Hajj you are performing.'**
  String get guideHajjTypesText;

  /// No description provided for @guideWomenTitle.
  ///
  /// In en, this message translates to:
  /// **'Guide for women'**
  String get guideWomenTitle;

  /// No description provided for @guideWomenText.
  ///
  /// In en, this message translates to:
  /// **'1) Clothing and Talbiyah\n• There is no special Ihram clothing for women. A niqab, gloves and perfumed clothes must not be worn (al-Bukhari 1838).\n• A woman says the Talbiyah herself, quietly if there are unrelated men nearby.\n\n2) Tawaf and sa\'i\n• All circuits of Tawaf and all laps of sa\'i are done at a normal walking pace, without running.\n• There is no need to push at the Black Stone: it is enough to point with your hand and say \"Allahu akbar\" (al-Bukhari 1613).\n• Aisha performed Tawaf of the Kaaba apart from the men (al-Bukhari 1618).\n\n3) Hair\n• Women do not shave the head but only shorten the hair (Abu Dawud 1985), by about a fingertip.\n\n4) Menstruation and postnatal bleeding\n• They do not prevent entering Ihram. Asma gave birth on the way, and the Prophet ﷺ told her to take a full bath (ghusl) and enter Ihram (Muslim 1209; Muslim 1218).\n• \"Do everything the pilgrim does, but do not perform Tawaf of the Kaaba until you are clean\" (al-Bukhari 305; Muslim 1211). The prayer is not performed either.\n• If the bleeding begins before the Tawaf of Umrah, wait until it ends and then complete the Umrah.\n• If the bleeding has not ended by the time of Hajj, enter Ihram for Hajj and perform Tawaf after it ends. This is what the Prophet ﷺ told Aisha to do (al-Bukhari 1556; Muslim 1213).\n• The main Tawaf is a pillar of Hajj: you need to wait for it, and a sacrifice does not replace it. If waiting is impossible, for example because of a flight, ask a scholar.\n• The Farewell Tawaf is not required if the main one has already been done (al-Bukhari 1755; Muslim 1328).\n\n5) Muzdalifah\n• Women and the weak may leave Muzdalifah before dawn, in the second half of the night, to avoid the crush (al-Bukhari 1681; Muslim 1290). But the pebbles are thrown only after sunrise (Abu Dawud 1940; at-Tirmidhi 893).\n\n6) Virtue\n• Aisha asked about jihad, and the Prophet ﷺ answered that the best jihad for women is a faultless (mabrur) Hajj (al-Bukhari 1520).'**
  String get guideWomenText;

  /// No description provided for @guideWhatIfTitle.
  ///
  /// In en, this message translates to:
  /// **'What to do if…'**
  String get guideWhatIfTitle;

  /// No description provided for @guideWhatIfText.
  ///
  /// In en, this message translates to:
  /// **'1) You lost count of the circuits\n• Go by the lower number: if you are unsure whether it was 4 or 5, it is 4. This is how the Prophet ﷺ taught us to act when in doubt in prayer (Muslim 571).\n• If the doubt comes only after the Tawaf, ignore it.\n\n2) The prayer starts during Tawaf or sa\'i\n• Stop, pray, and continue from the same place.\n\n3) Your ablution breaks during Tawaf\n• Perform ablution and return to the Tawaf. The Prophet ﷺ performed ablution before his Tawaf (al-Bukhari 1614; Muslim 1235) and said that Tawaf is like prayer, except that you may talk during it (at-Tirmidhi 960).\n• For sa\'i, ablution is recommended but not obligatory.\n\n4) You mixed up the order of the rites on the 10th\n• To all such questions the Prophet ﷺ answered: \"Do it, there is no harm in it\" (al-Bukhari 1736; Muslim 1306).\n\n5) You did not throw the pebbles before midday on the 10th\n• Throw them later. To a man who had thrown the pebbles in the evening, the Prophet ﷺ said: \"There is no harm\" (al-Bukhari 1723; al-Bukhari 1735).\n\n6) You are not sure how many pebbles you threw\n• Throw the missing ones. If a pebble fell next to the Pillar but inside the basin, it counts.\n\n7) You cannot find or afford a sacrifice\n• Fast 10 days: 3 during Hajj and 7 after returning home (Surah al-Baqarah, verse 196). For this purpose fasting is allowed on the days of Tashriq as well (al-Bukhari 1997).\n\n8) You fall ill or are not allowed to go on\n• If you said the Du\'a of Stipulation when entering Ihram, you may leave Ihram (al-Bukhari 5089; Muslim 1207). A sacrifice is then not needed. If it was the obligatory Hajj, it is performed again. This dua is in the Du\'a Book.\n• If you did not say it, do not leave Ihram on your own: a person who is prevented offers a sacrifice (Surah al-Baqarah, verse 196). Ask a knowledgeable person.\n\n9) You had to shave your hair because of illness\n• An expiation of your choice is due: fasting 3 days, food for 6 poor people or a sacrifice (Surah al-Baqarah, verse 196; Muslim 1201).\n\n10) You did not reach Arafat during the day\n• Come at night. Whoever was at Arafat even briefly before dawn on the 10th has caught the Hajj (Abu Dawud 1949; at-Tirmidhi 889).\n\n11) You lost your group\n• Continue the rites on your own: follow the steps and the checklist in the app. Write down in advance the address of your hotel, the number of your camp in Mina and your group leader\'s phone number.'**
  String get guideWhatIfText;

  /// No description provided for @guideMistakesTitle.
  ///
  /// In en, this message translates to:
  /// **'Common mistakes'**
  String get guideMistakesTitle;

  /// No description provided for @guideMistakesText.
  ///
  /// In en, this message translates to:
  /// **'1) Ihram\n• Passing the miqat without Ihram if you are travelling for Hajj or Umrah.\n• Believing that Ihram has its own obligatory prayer.\n• Keeping the right shoulder uncovered all the time. The shoulder is uncovered only during the Tawaf on arrival.\n\n2) Tawaf\n• Pushing and hurting people to reach the Black Stone.\n• Kissing the Yemeni Corner or pointing to it: it is only touched.\n• Wiping the other corners of the Kaaba and Maqam Ibrahim for blessing: of the corners, the Prophet ﷺ touched only two (al-Bukhari 1609; Muslim 1267).\n• Walking between the Kaaba and the semicircular Hijr wall: it is part of the Kaaba (al-Bukhari 1584; Muslim 1333), and such a circuit does not count.\n• Believing that each circuit has its own obligatory dua.\n\n3) Sa\'i\n• Doing 14 laps instead of 7: going from Safa to Marwa is already one lap.\n• Performing a special prayer after sa\'i.\n\n4) Arafat and Muzdalifah\n• Being outside the boundaries of Arafat: check the signs.\n• Leaving Arafat before sunset. The Prophet ﷺ stood until sunset (Muslim 1218).\n• Believing you must climb Mount Rahmah: \"All of Arafat is a place of standing\" (Muslim 1218).\n• Believing that a Hajj with Arafat on a Friday equals seventy-two Hajjs: there is no authentic hadith about this.\n• Rushing and pressing people: \"Calmly! Piety is not in haste\" (al-Bukhari 1671).\n• Delaying the prayer in Muzdalifah to collect pebbles. They may be collected anywhere.\n\n5) Pebbles\n• Washing the pebbles, throwing shoes or large stones. The Prophet ﷺ threw small ones and warned against excess (an-Nasa\'i 3057; Ibn Majah 3029).\n• Throwing all seven at once: they are thrown one at a time, saying \"Allahu akbar\" (al-Bukhari 1751).\n• Thinking that Shaytan is inside the Pillars. This is remembrance of Allah and following the Sunnah.\n• Throwing on the 11th, 12th and 13th before midday: the Companions waited until the sun had passed its zenith (al-Bukhari 1746).\n\n6) Sacrifice and hair\n• Giving money to the poor instead of the obligatory sacrifice. Paying for the sacrifice itself through a reliable organisation is allowed.\n• Slaughtering the Hajj sacrifice before the 10th.\n• Shaving only part of the head. Start from the right side (Muslim 1305).\n\n7) Leaving Makkah\n• Performing the Farewell Tawaf and then still throwing pebbles: the Tawaf must be last (Muslim 1327).\n• Walking backwards out of the mosque.'**
  String get guideMistakesText;

  /// No description provided for @guideMadinahTitle.
  ///
  /// In en, this message translates to:
  /// **'Visiting Madinah'**
  String get guideMadinahTitle;

  /// No description provided for @guideMadinahText.
  ///
  /// In en, this message translates to:
  /// **'1) What to know\n• Travelling to Madinah is recommended but is not part of the rites of Hajj or Umrah. Ihram is not needed for it.\n• The journey is made with the intention of visiting the Prophet\'s Mosque ﷺ: it is one of the three mosques for which a journey is undertaken (al-Bukhari 1189; Muslim 1397).\n• A prayer there is better than a thousand prayers in other mosques, except the Sacred Mosque (al-Bukhari 1190; Muslim 1394).\n• Madinah is sacred land, like Makkah (al-Bukhari 2129; Muslim 1360).\n\n2) In the Prophet\'s Mosque ﷺ\n• Enter with the dua for entering a mosque and pray two rak\'ahs of greeting the mosque.\n• If possible, pray in the Rawdah: \"Between my house and my minbar is a garden from the gardens of Paradise\" (al-Bukhari 1196; Muslim 1391).\n\n3) Greeting the Prophet ﷺ\n• Approach calmly and say quietly: \"As-salamu alayka ya Rasulallah\".\n• Then greet Abu Bakr and Umar: \"As-salamu alayka ya Aba Bakr\", \"As-salamu alayka ya Umar\". After that, move on so as not to hinder others.\n• Allah returns the soul of the Prophet ﷺ to him so that he answers the greeting (Abu Dawud 2041).\n• Do not touch or kiss the enclosure. Address your dua to Allah alone, facing the Qiblah.\n\n4) What else to visit\n• Quba Mosque: the Prophet ﷺ used to go there every Saturday (al-Bukhari 1193; Muslim 1399). Whoever performs ablution at home and prays there receives a reward like that of an Umrah (Ibn Majah 1412; at-Tirmidhi 324).\n• Al-Baqi cemetery: the Prophet ﷺ used to go there and ask forgiveness for the deceased (Muslim 974). The words of greeting are in the Du\'a Book.\n• Uhud and the graves of those who fell there: \"Uhud is a mountain that loves us and we love it\" (al-Bukhari 1481; Muslim 1393).\n\n5) Common mistakes\n• Believing that forty prayers in Madinah are obligatory. Many hadith scholars have graded the hadith about this weak. Leave when you need to.\n• Asking the dead for help. Only Allah is asked.\n• Coming to give the greeting after every prayer and reciting loudly in chorus. Blessings reach the Prophet ﷺ from everywhere: \"…your blessings will reach me wherever you are\" (Abu Dawud 2042).\n• Believing that greetings to the Prophet ﷺ have to be sent with pilgrims: everyone can send blessings upon him from wherever they are.'**
  String get guideMadinahText;

  /// No description provided for @guideNoteTawaf.
  ///
  /// In en, this message translates to:
  /// **'• The Kaaba must be on your left.\n• Walk outside the semicircular Hijr wall: it belongs to the Kaaba (al-Bukhari 1584; Muslim 1333).\n• If it is crowded at the Black Stone, do not push: point with your hand and say \"Allahu akbar\" (al-Bukhari 1613).\n• The quick pace in the first three circuits is only for men. It is done in the Tawaf of Umrah and in the first Tawaf of Hajj on arrival in Makkah. In the main Tawaf and the Farewell Tawaf, all seven circuits are walked at a normal pace.\n• The Yemeni Corner is not kissed. If you cannot touch it, there is no need to point to it.\n• There are no obligatory duas for the circuits: remember Allah and ask in your own words.\n• If you lose count, go by the lower number.'**
  String get guideNoteTawaf;

  /// No description provided for @guideNoteArafat.
  ///
  /// In en, this message translates to:
  /// **'• The pilgrim does not fast on the Day of Arafah (al-Bukhari 1658; Muslim 1123).\n• All of Arafat is a place of standing (Muslim 1218). Make sure you are inside its boundaries.\n• Do not leave Arafat before sunset.'**
  String get guideNoteArafat;

  /// No description provided for @guideNoteMuzdalifah.
  ///
  /// In en, this message translates to:
  /// **'• Women, the weak and those accompanying them may leave at night (al-Bukhari 1676; Muslim 1295). Asma waited for the moon to set (al-Bukhari 1679; Muslim 1291).\n• Everyone else stays until the Fajr prayer and the dua after it (Muslim 1218). The Fajr prayer in Muzdalifah is a pillar of Hajj.'**
  String get guideNoteMuzdalifah;

  /// No description provided for @guideNoteStoning.
  ///
  /// In en, this message translates to:
  /// **'• The Prophet ﷺ threw the pebbles on the 10th in the morning, after sunrise (Muslim 1299). Those who are allowed to leave Muzdalifah at night do not throw before sunrise either (Abu Dawud 1940; at-Tirmidhi 893).\n• The Prophet ﷺ kept reciting the Talbiyah until he stoned the Large Pillar (al-Bukhari 1685; Muslim 1281).\n• The pebbles are small, slightly larger than a pea. They do not need to be washed.'**
  String get guideNoteStoning;

  /// No description provided for @guideNoteSacrifice.
  ///
  /// In en, this message translates to:
  /// **'• A camel or a cow may be sacrificed on behalf of seven people (Muslim 1318).\n• If you have no sacrifice, fast 3 days during Hajj and 7 days at home (Surah al-Baqarah, verse 196).\n• You may eat from your sacrifice, and part of it is given to the poor (Surah al-Hajj, verse 28).\n• The words said at the slaughter are in the Du\'a Book.'**
  String get guideNoteSacrifice;

  /// No description provided for @guideNoteOrder.
  ///
  /// In en, this message translates to:
  /// **'The recommended order on the 10th: pebbles, sacrifice, hair, Tawaf, sa\'i. If you did something earlier or later, there is no sin: the Prophet ﷺ answered such questions with \"Do it, there is no harm in it\" (al-Bukhari 1736; Muslim 1306).\n\nThe sa\'i after the main Tawaf is performed in Tamattu. In Qiran and Ifrad the first sa\'i is enough, if you have already performed it.'**
  String get guideNoteOrder;

  /// No description provided for @guideNoteReturnIhram.
  ///
  /// In en, this message translates to:
  /// **'Try to perform the main Tawaf before the evening of the 10th. Whoever does not manage it returns to Ihram and stays in it until he performs the Tawaf: this is what the Prophet ﷺ said (Abu Dawud 1999).'**
  String get guideNoteReturnIhram;

  /// No description provided for @guideNoteTashriq.
  ///
  /// In en, this message translates to:
  /// **'• You may leave on the 12th after throwing the pebbles: \"Then whoever hastens [his departure] in two days - there is no sin upon him\" (Surah al-Baqarah, verse 203). Staying for the 13th is better.\n• If sunset on the 12th finds you in Mina, stay and throw the pebbles on the 13th.\n• After the Small and Middle Pillars, step aside and make dua for a long time facing the Qiblah (al-Bukhari 1751).\n• With a valid excuse you may spend the night outside Mina: al-Abbas was allowed to do so in order to give the pilgrims water (al-Bukhari 1634; Muslim 1315).'**
  String get guideNoteTashriq;

  /// No description provided for @guideNoteFarewell.
  ///
  /// In en, this message translates to:
  /// **'• \"Let no one leave until the last thing he does is Tawaf of the House\" (Muslim 1327).\n• A menstruating woman does not need the Farewell Tawaf if she has already performed the main one (al-Bukhari 1755; Muslim 1328).\n• You may take Zamzam water home with you (at-Tirmidhi 963).'**
  String get guideNoteFarewell;

  /// No description provided for @guideToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get guideToday;

  /// No description provided for @guideChecklistTitle.
  ///
  /// In en, this message translates to:
  /// **'Hajj checklist'**
  String get guideChecklistTitle;

  /// No description provided for @guideChecklistSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tick off the rites day by day'**
  String get guideChecklistSubtitle;

  /// No description provided for @guideChecklistResetTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear all ticks?'**
  String get guideChecklistResetTitle;

  /// No description provided for @guideHijriAdjustTitle.
  ///
  /// In en, this message translates to:
  /// **'Hijri date adjustment'**
  String get guideHijriAdjustTitle;

  /// No description provided for @guideHijriAdjustHint.
  ///
  /// In en, this message translates to:
  /// **'If the date in Makkah differs by a day, shift it here: the \"Today\" card depends on it.'**
  String get guideHijriAdjustHint;

  /// No description provided for @guideChecklist1.
  ///
  /// In en, this message translates to:
  /// **'Full bath and perfume (for men, before Ihram)\nIhram and intention for Hajj where you are staying\nTalbiyah\nMoving to Mina\nFive prayers in Mina: shortened, not combined\nNight in Mina'**
  String get guideChecklist1;

  /// No description provided for @guideChecklist2.
  ///
  /// In en, this message translates to:
  /// **'Leaving for Arafat after sunrise\nDhuhr and Asr together, shortened\nDua and remembrance of Allah until sunset\nLeaving for Muzdalifah after sunset\nMaghrib and Isha together in Muzdalifah\nNight in Muzdalifah'**
  String get guideChecklist2;

  /// No description provided for @guideChecklist3.
  ///
  /// In en, this message translates to:
  /// **'Fajr prayer in Muzdalifah\nDua at al-Mash\'ar al-Haram or anywhere in Muzdalifah\nLeaving for Mina before sunrise\n7 pebbles at the Large Pillar\nSacrifice\nShaving or shortening the hair\nMain Tawaf\nSa\'i\nReturn to Mina'**
  String get guideChecklist3;

  /// No description provided for @guideChecklist4.
  ///
  /// In en, this message translates to:
  /// **'11th: pebbles at the three Pillars after midday\nNight in Mina\n12th: pebbles at the three Pillars after midday\nLeaving before sunset or one more night in Mina\n13th: pebbles at the three Pillars if you stayed'**
  String get guideChecklist4;

  /// No description provided for @guideChecklist5.
  ///
  /// In en, this message translates to:
  /// **'Pack and finish your affairs in Makkah\nFarewell Tawaf right before departure'**
  String get guideChecklist5;

  /// No description provided for @duaTalbiyah2Title.
  ///
  /// In en, this message translates to:
  /// **'Second Talbiyah'**
  String get duaTalbiyah2Title;

  /// No description provided for @duaTalbiyah2Translit.
  ///
  /// In en, this message translates to:
  /// **'Labbayka ilahal-haqq!'**
  String get duaTalbiyah2Translit;

  /// No description provided for @duaTalbiyah2Trans.
  ///
  /// In en, this message translates to:
  /// **'Here I am at Your service, God of Truth!'**
  String get duaTalbiyah2Trans;

  /// No description provided for @duaMasjidEnter2Title.
  ///
  /// In en, this message translates to:
  /// **'Another Du\'a upon Entering the Mosque'**
  String get duaMasjidEnter2Title;

  /// No description provided for @duaMasjidEnter2Translit.
  ///
  /// In en, this message translates to:
  /// **'A\'udhu billahil-\'Adhim, wa bi-wajhihil-karim, wa sultanihil-qadim, minash-shaytanir-rajim.'**
  String get duaMasjidEnter2Translit;

  /// No description provided for @duaMasjidEnter2Trans.
  ///
  /// In en, this message translates to:
  /// **'I seek refuge in Allah the Almighty, in His noble Face and His eternal authority, from the accursed Shaytan.'**
  String get duaMasjidEnter2Trans;

  /// No description provided for @duaSeeKaabaTitle.
  ///
  /// In en, this message translates to:
  /// **'Umar\'s Du\'a on Seeing the Kaaba'**
  String get duaSeeKaabaTitle;

  /// No description provided for @duaSeeKaabaTranslit.
  ///
  /// In en, this message translates to:
  /// **'Allahumma antas-Salam, wa minkas-salam, fa hayyina Rabbana bis-salam.'**
  String get duaSeeKaabaTranslit;

  /// No description provided for @duaSeeKaabaTrans.
  ///
  /// In en, this message translates to:
  /// **'O Allah, You are Peace and from You comes peace. So let us live, our Lord, in peace.'**
  String get duaSeeKaabaTrans;

  /// No description provided for @duaSacrificeTitle.
  ///
  /// In en, this message translates to:
  /// **'Words at the Sacrifice'**
  String get duaSacrificeTitle;

  /// No description provided for @duaSacrificeTranslit.
  ///
  /// In en, this message translates to:
  /// **'Bismillahi wallahu akbar. Allahumma inna hadha minka wa lak. Allahumma taqabbal minni.'**
  String get duaSacrificeTranslit;

  /// No description provided for @duaSacrificeTrans.
  ///
  /// In en, this message translates to:
  /// **'In the name of Allah, and Allah is the Greatest. O Allah, this is from You and for You. O Allah, accept it from me.'**
  String get duaSacrificeTrans;

  /// No description provided for @guideGroupPrepare.
  ///
  /// In en, this message translates to:
  /// **'Before the journey'**
  String get guideGroupPrepare;

  /// No description provided for @guideGroupIhram.
  ///
  /// In en, this message translates to:
  /// **'Ihram'**
  String get guideGroupIhram;

  /// No description provided for @guideGroupRites.
  ///
  /// In en, this message translates to:
  /// **'In Makkah and Madinah'**
  String get guideGroupRites;

  /// No description provided for @guideGroupDuas.
  ///
  /// In en, this message translates to:
  /// **'Duas'**
  String get guideGroupDuas;

  /// No description provided for @guideGroupKnowledge.
  ///
  /// In en, this message translates to:
  /// **'Knowledge and virtues'**
  String get guideGroupKnowledge;

  /// No description provided for @guidePrepareTitle.
  ///
  /// In en, this message translates to:
  /// **'Preparing for the journey'**
  String get guidePrepareTitle;

  /// No description provided for @guidePrepareText.
  ///
  /// In en, this message translates to:
  /// **'1) Sincerity and repentance\n• Set out only for the sake of Allah: \"And complete the Hajj and \'umrah for Allah\" (Surah al-Baqarah, verse 196).\n• Deeds are judged by intentions (al-Bukhari 1; Muslim 1907).\n• Repent, return to people whatever you took from them unjustly, and ask them for forgiveness (al-Bukhari 2449).\n\n2) Money and debts\n• Hajj is obligatory for those who are able to make the journey (Surah Ali \'Imran, verse 97).\n• Pay for the journey with lawful money: Allah is good and accepts only what is good (Muslim 1015).\n• Repay your debts or agree on a later date. Even one who falls in the way of Allah is forgiven everything except debt (Muslim 1886).\n• Take enough money so that you do not have to ask people: \"And take provisions, but indeed, the best provision is fear of Allah\" (Surah al-Baqarah, verse 197; al-Bukhari 1523).\n\n3) Companions\n• A woman travels with her husband or a mahram, a man she can never marry: her father, son, brother, uncle and others (al-Bukhari 1862; Muslim 1341). A group of women does not replace a mahram.\n• Do not travel alone at night (al-Bukhari 2998).\n• If there are three or more of you, choose a leader (Abu Dawud 2608).\n\n4) Before you leave\n• Learn the rites. The Prophet ﷺ said: \"Learn your rites from me\" (Muslim 1297).\n• Write a will if you have something to bequeath (al-Bukhari 2738; Muslim 1627).\n• Say goodbye to your family and friends. The words of farewell and the dua for travelling are in the Du\'a Book, in the section \"On the Road and in Madinah\".\n\n5) Returning home\n• When you have finished, do not linger but return to your family (al-Bukhari 1804; Muslim 1927).\n• On the way back the Prophet ﷺ used to say a special dua (al-Bukhari 1797). It is in the Du\'a Book.\n• On his return he would first go to the mosque and pray two rak\'ahs (al-Bukhari 3088).'**
  String get guidePrepareText;

  /// No description provided for @guidePillarsTitle.
  ///
  /// In en, this message translates to:
  /// **'Pillars and obligatory acts'**
  String get guidePillarsTitle;

  /// No description provided for @guidePillarsText.
  ///
  /// In en, this message translates to:
  /// **'1) Why you should know this\n• Scholars divide the rites into pillars, obligatory acts and Sunnah acts. What you need to do if you have missed something depends on this.\n\n2) Pillars: without them the rite does not count\n• Umrah: Ihram (intention), Tawaf, sa\'i.\n• Hajj: Ihram (intention), standing at Arafat, the Fajr prayer in Muzdalifah, the main Tawaf, sa\'i. Women and the weak are allowed to leave Muzdalifah at night, before this prayer.\n• \"Hajj is Arafat\": whoever does not get there before dawn on the 10th has missed the Hajj (Abu Dawud 1949; at-Tirmidhi 889).\n• About the main Tawaf it is said: \"and perform Tawaf around the ancient House\" (Surah al-Hajj, verse 29).\n• About sa\'i Aisha said: Allah does not regard as complete the Hajj of one who has not walked between Safa and Marwa (al-Bukhari 1790; Muslim 1277).\n\n3) Obligatory acts\n• Umrah: Ihram from the miqat, shaving or shortening the hair.\n• Hajj: Ihram from the miqat, spending the night in Mina before Arafat, staying at Arafat until sunset, spending the night in Muzdalifah, throwing the pebbles, shaving or shortening the hair, spending the nights in Mina on the days of Tashriq, the Farewell Tawaf.\n\n4) If something was missed\n• A pillar must be performed by you yourself; a sacrifice does not replace it.\n• About a missed obligatory act Ibn Abbas said: whoever forgets or leaves out any of the rites, let him offer a sacrifice (Malik, al-Muwatta). The exception is the concessions given in the Sunnah, for example the Farewell Tawaf during menstruation.\n• There is no expiation for missing a Sunnah act.\n\n5) Times\n• Arafat: the 9th, from midday until dawn on the 10th.\n• The main Tawaf: on the 10th, as the Prophet ﷺ did (Muslim 1308). It may also be done later, but then you return to Ihram from the evening of the 10th until the Tawaf (Abu Dawud 1999).\n• The sacrifice: from the 10th to the 13th.\n• The pebbles on the 11th, 12th and 13th: after midday (al-Bukhari 1746; Muslim 1299).'**
  String get guidePillarsText;

  /// No description provided for @guideFidyaTitle.
  ///
  /// In en, this message translates to:
  /// **'Violations and expiation'**
  String get guideFidyaTitle;

  /// No description provided for @guideFidyaText.
  ///
  /// In en, this message translates to:
  /// **'1) Out of ignorance or forgetfulness\n• \"Our Lord, do not impose blame upon us if we have forgotten or erred\" (Surah al-Baqarah, verse 286).\n• The Prophet ﷺ told a man who had put on a perfumed garment in Ihram to take it off and wash off the perfume (al-Bukhari 1536; Muslim 1180). The hadith does not mention any expiation.\n• As soon as you remember or learn about the prohibition, stop the violation.\n\n2) Expiation of your choice\n• Whoever had to shave the hair because of illness chooses one of three: fasting 3 days, feeding 6 poor people or slaughtering a sheep (Surah al-Baqarah, verse 196; al-Bukhari 1816; Muslim 1201).\n• Each poor person is given half a sa\' of food, about one and a half kilograms.\n• Scholars apply this rule to other deliberate violations too: clothing, headgear, perfume, nails.\n\n3) Hunting\n• For game that was killed: a sacrifice equivalent to it, or food for the poor, or fasting (Surah al-Ma\'idah, verse 95).\n\n4) Marital relations\n• This is the gravest violation: before the first release from Ihram it invalidates the Hajj. Contact a scholar immediately.\n\n5) No means for the sacrifice in Tamattu and Qiran\n• Fast 3 days during Hajj and 7 days after returning (Surah al-Baqarah, verse 196). If you did not manage it earlier, these 3 days may be fasted on the days of Tashriq (al-Bukhari 1997).\n\n6) You were unable to get there\n• \"But if you are prevented, then [offer] what can be obtained with ease of sacrificial animals\" (Surah al-Baqarah, verse 196).\n• Whoever said the Du\'a of Stipulation when entering Ihram (al-Bukhari 5089; Muslim 1207) and was unable to continue leaves Ihram. He does not need to offer a sacrifice.\n\n7) Where the expiation goes\n• The sacrifice for a missed obligatory act is slaughtered in the Sacred Territory and given to the poor. You do not eat from it yourself.\n• The expiation of your choice is given there or at the place of the violation.\n• Fasting may be done anywhere.'**
  String get guideFidyaText;

  /// No description provided for @guideOthersTitle.
  ///
  /// In en, this message translates to:
  /// **'Children, the elderly and Hajj for another person'**
  String get guideOthersTitle;

  /// No description provided for @guideOthersText.
  ///
  /// In en, this message translates to:
  /// **'1) Children\n• A woman lifted up a child and asked: \"Is there a Hajj for him?\" The Prophet ﷺ answered: \"Yes, and for you there is a reward\" (Muslim 1336).\n• Such a Hajj is voluntary. According to scholars, the person performs the obligatory Hajj after coming of age.\n• For a small child, an adult makes the intention. The child is carried or pushed during Tawaf and sa\'i, and an adult throws the pebbles for the child: first for himself, then for the child.\n\n2) The elderly and the sick\n• Tawaf and sa\'i may be done in a wheelchair. The Prophet ﷺ allowed Umm Salamah, who was ill, to perform Tawaf of the Kaaba riding (al-Bukhari 1619; Muslim 1276).\n• The weak may leave Muzdalifah in the second half of the night (al-Bukhari 1676; Muslim 1295).\n• Whoever is not able to throw the pebbles asks another pilgrim to do it for him. This is the view of scholars.\n• If you are ill and fear that you will not be able to complete the rites, say the Du\'a of Stipulation when entering Ihram (al-Bukhari 5089; Muslim 1207).\n\n3) Hajj for another person\n• Hajj may be performed for a living person who is unable to travel because of old age or an incurable illness (al-Bukhari 1513; Muslim 1334).\n• It may also be performed for a deceased person: \"Perform Hajj for her. If your mother had a debt, would you not repay it?\" (al-Bukhari 1852).\n• Umrah may also be performed for another person (at-Tirmidhi 930).\n• First perform Hajj for yourself (Abu Dawud 1811; Ibn Majah 2903).\n• When entering Ihram, mention the person by name: \"Labbayka \'an…\". The rest of the rites are the same.'**
  String get guideOthersText;

  /// No description provided for @guideDuaPlacesTitle.
  ///
  /// In en, this message translates to:
  /// **'When and where to make dua'**
  String get guideDuaPlacesTitle;

  /// No description provided for @guideDuaPlacesText.
  ///
  /// In en, this message translates to:
  /// **'1) How to make dua\n• \"Dua is worship itself\" (Abu Dawud 1479). Ask in any language, in your own words.\n• Begin by praising Allah and sending blessings upon the Prophet ﷺ, then ask (Abu Dawud 1481).\n• Raise your hands: Allah does not leave them empty (Abu Dawud 1488).\n• Do not be impatient for the answer and do not say: \"I asked, but I was not answered\" (al-Bukhari 6340; Muslim 2735).\n\n2) In Tawaf and sa\'i\n• Between the Yemeni Corner and the Black Stone: \"Rabbana atina…\" (Abu Dawud 1892).\n• The rest of the time: any dua, remembrance of Allah, recitation of the Qur\'an.\n• On Safa and Marwa, facing the Kaaba: the dhikr three times, with your own dua between the repetitions (Muslim 1218).\n\n3) At Arafat\n• After the prayer and right up to sunset, facing the Qiblah (Muslim 1218), with raised hands (an-Nasa\'i 3011).\n• \"The best dua is the dua on the Day of Arafah\" (at-Tirmidhi 3585).\n\n4) In Muzdalifah and Mina\n• After the Fajr prayer, facing the Qiblah, until it becomes fully light (Muslim 1218). \"Remember Allah at al-Mash\'ar al-Haram\" (Surah al-Baqarah, verse 198).\n• On the days of Tashriq, after the Small and after the Middle Pillar: step aside and ask for a long time with raised hands. After the Large one, people do not stop (al-Bukhari 1751).\n\n5) On any day\n• In prostration (Muslim 482).\n• In the last third of the night (al-Bukhari 1145; Muslim 758).\n• Between the adhan and the iqamah (Abu Dawud 521).\n• While travelling: the traveller\'s dua is answered (Abu Dawud 1536).'**
  String get guideDuaPlacesText;

  /// No description provided for @guideHaramTitle.
  ///
  /// In en, this message translates to:
  /// **'Makkah and the Sacred Mosque'**
  String get guideHaramTitle;

  /// No description provided for @guideHaramText.
  ///
  /// In en, this message translates to:
  /// **'1) The Sacred Territory\n• Allah made Makkah sacred. Here it is forbidden to hunt or scare game, to cut wild trees and grass, or to keep things you find (al-Bukhari 1834; Muslim 1353).\n• Someone else\'s property is picked up only in order to return it to its owner. Hand it in at the lost property office.\n• Beware of sins: Allah has warned those who intend wrongdoing here (Surah al-Hajj, verse 25).\n\n2) Prayer\n• A prayer in the Sacred Mosque is better than a hundred thousand prayers in other mosques (Ibn Majah 1406).\n• Tawaf and prayer in the Sacred Mosque may be performed at any time of the day or night (Abu Dawud 1894; at-Tirmidhi 868).\n• A prayer inside the semicircular Hijr wall is like a prayer inside the Kaaba (Abu Dawud 2028; at-Tirmidhi 876).\n• A traveller shortens the prayer when praying on his own, but performs it in full behind a local imam (Muslim 688; Muslim 694). If you are staying in Makkah for more than a few days, ask a knowledgeable person: scholars differ about the period.\n\n3) Respect for people\n• \"A Muslim is one from whose tongue and hands other Muslims are safe\" (al-Bukhari 10).\n• Do not pass in front of someone who is praying (al-Bukhari 510; Muslim 507). This applies in the Sacred Mosque too. When you pray, have a barrier (sutrah) in front of you.\n• Do not sit down to rest where people are performing Tawaf.\n\n4) Entering the mosque\n• Whoever has come for Umrah begins with Tawaf: this is what the Prophet ﷺ did (al-Bukhari 1614; Muslim 1235). A separate prayer of greeting the mosque is not needed before Tawaf.\n• If you are not performing Tawaf, pray two rak\'ahs of greeting the mosque (al-Bukhari 444; Muslim 714).\n\n5) Zamzam\n• Drink your fill: it is blessed water and nourishing food (Muslim 2473). The Prophet ﷺ drank it standing (al-Bukhari 1637).\n• You may take the water home: Aisha did so (at-Tirmidhi 963).\n\n6) Free time in Makkah\n• Perform Tawaf often, read the Qur\'an, remember Allah.\n• Do not leave Makkah for an additional Umrah: this was not the practice of the Prophet ﷺ.'**
  String get guideHaramText;

  /// No description provided for @guideMeritsTitle.
  ///
  /// In en, this message translates to:
  /// **'Virtues of the rites and days'**
  String get guideMeritsTitle;

  /// No description provided for @guideMeritsText.
  ///
  /// In en, this message translates to:
  /// **'1) Talbiyah\n• When a Muslim says the Talbiyah, the stones, trees and earth to his right and left say it with him (at-Tirmidhi 828; Ibn Majah 2921).\n\n2) Tawaf\n• For every step in Tawaf Allah erases a sin and records a good deed (at-Tirmidhi 959).\n• Whoever performs Tawaf of the Kaaba and prays two rak\'ahs is like one who has freed a slave (Ibn Majah 2956).\n\n3) The Black Stone and the Yemeni Corner\n• Touching them erases sins (at-Tirmidhi 959).\n• On the Day of Judgement the Stone will testify for those who touched it sincerely (at-Tirmidhi 961; Ibn Majah 2944).\n• Umar said: \"I know that you are a stone and bring neither harm nor benefit. Had I not seen the Prophet ﷺ kissing you, I would not have kissed you\" (al-Bukhari 1597; Muslim 1270).\n\n4) The Day of Arafah\n• There is no day on which Allah frees more servants from the Fire than the Day of Arafah (Muslim 1348).\n• For those not on Hajj, fasting on this day expiates the sins of two years: the past one and the coming one (Muslim 1162).\n• The pilgrim does not fast on this day: the Prophet ﷺ drank milk in full view of the people (al-Bukhari 1989; Muslim 1124).\n\n5) The first ten days of Dhu al-Hijjah\n• There are no days on which good deeds are more beloved to Allah than these ten days (al-Bukhari 969; Abu Dawud 2438).\n\n6) The Day of Sacrifice and the days of Tashriq\n• The greatest day before Allah is the Day of Sacrifice (Abu Dawud 1765).\n• The Prophet ﷺ asked forgiveness three times for those who shave their heads and once for those who shorten their hair (al-Bukhari 1728; Muslim 1302).\n• \"The days of Tashriq are days of eating, drinking and remembrance of Allah\" (Muslim 1141).\n\n7) Umrah in Ramadan\n• Umrah in Ramadan is equal in reward to Hajj (al-Bukhari 1782). It does not replace the obligatory Hajj.'**
  String get guideMeritsText;

  /// No description provided for @guideFarewellTitle.
  ///
  /// In en, this message translates to:
  /// **'The Farewell Hajj of the Prophet ﷺ'**
  String get guideFarewellTitle;

  /// No description provided for @guideFarewellText.
  ///
  /// In en, this message translates to:
  /// **'1) The announcement and the road\n• For nine years in Madinah the Prophet ﷺ did not perform Hajj. In the tenth year it was announced that he was setting out, and a great many people came to Madinah: all of them wanted to follow him.\n• In Dhul-Hulayfah Asma bint Umays gave birth to a son. The Prophet ﷺ told her to take a full bath (ghusl) and enter Ihram.\n• He mounted the she-camel al-Qaswa and began the Talbiyah. There were people around him as far as the eye could see.\n\n2) In Makkah\n• He touched the Black Stone and performed Tawaf of the Kaaba: three circuits at a quick pace and four at a normal pace.\n• Behind Maqam Ibrahim he prayed two rak\'ahs with the surahs al-Kafirun and al-Ikhlas, then returned to the Black Stone.\n• On Safa he said: \"I begin with what Allah began with.\" On seeing the Kaaba, he remembered Allah three times and made dua in between. In the low ground he ran, on the ascent he walked.\n• On Marwa he said: \"Had I known beforehand what I came to know later, I would not have brought the animals and would have made this an Umrah.\" Those without sacrificial animals left Ihram.\n\n3) The 8th of Dhu al-Hijjah\n• Everyone set out for Mina. There they prayed five prayers: from Dhuhr to Fajr.\n\n4) The 9th: Arafat\n• After sunrise he set out. A tent was pitched for him in Namirah, and he stayed there until midday.\n• In the valley he addressed the people: your blood and your property are sacred, as this day, this month and this city are sacred. He abolished the blood feuds and usury of the times of ignorance.\n• He said: \"Fear Allah concerning women\", and reminded them of the rights of wives and husbands.\n• \"I have left you that which, if you hold fast to it, you will not go astray: the Book of Allah.\" The people testified that he had conveyed the message, and he said three times: \"O Allah, bear witness!\"\n• He prayed Dhuhr and Asr together, with one adhan and two iqamahs. Then, on his she-camel, he remained facing the Qiblah until sunset.\n\n5) The night in Muzdalifah\n• On the way he motioned with his hand: \"O people, calmly, calmly!\"\n• He prayed Maghrib and Isha together, with one adhan and two iqamahs, and lay down to sleep until dawn.\n• After the Fajr prayer he stood at al-Mash\'ar al-Haram, remembering Allah, until it became fully light, and set out before sunrise.\n\n6) The 10th: the Day of Sacrifice\n• At the Large Pillar he threw seven small pebbles, saying \"Allahu akbar\" with each one.\n• He sacrificed sixty-three camels with his own hand, and Ali sacrificed the rest, up to a hundred.\n• Then he went to the Kaaba, performed Tawaf and drank Zamzam water.\n\n7) Source\n• All this was narrated by Jabir ibn Abdullah, who took part in this Hajj (Muslim 1218).'**
  String get guideFarewellText;

  /// No description provided for @guideNoteSai.
  ///
  /// In en, this message translates to:
  /// **'• From Safa to Marwa is one lap, going back is the second. The seventh ends on Marwa.\n• Between the green lights men run (al-Bukhari 1644). Women walk at a normal pace.\n• It is better to do Sa\'i on foot, but it may also be done in a wheelchair: the Prophet ﷺ began it on foot, and when many people gathered, he rode (Muslim 1264).'**
  String get guideNoteSai;

  /// No description provided for @duaCategoryQuranSunnah.
  ///
  /// In en, this message translates to:
  /// **'Duas from the Qur\'an and Sunnah'**
  String get duaCategoryQuranSunnah;

  /// No description provided for @duaCategoryTravel.
  ///
  /// In en, this message translates to:
  /// **'On the Road and in Madinah'**
  String get duaCategoryTravel;

  /// No description provided for @duaDetailSourceLabel.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get duaDetailSourceLabel;

  /// No description provided for @duaSrcQuran.
  ///
  /// In en, this message translates to:
  /// **'Qur\'an'**
  String get duaSrcQuran;

  /// No description provided for @duaSrcBukhari.
  ///
  /// In en, this message translates to:
  /// **'al-Bukhari'**
  String get duaSrcBukhari;

  /// No description provided for @duaSrcMuslim.
  ///
  /// In en, this message translates to:
  /// **'Muslim'**
  String get duaSrcMuslim;

  /// No description provided for @duaSrcAbuDawud.
  ///
  /// In en, this message translates to:
  /// **'Abu Dawud'**
  String get duaSrcAbuDawud;

  /// No description provided for @duaSrcTirmidhi.
  ///
  /// In en, this message translates to:
  /// **'at-Tirmidhi'**
  String get duaSrcTirmidhi;

  /// No description provided for @duaSrcNasai.
  ///
  /// In en, this message translates to:
  /// **'an-Nasa\'i'**
  String get duaSrcNasai;

  /// No description provided for @duaSrcIbnMajah.
  ///
  /// In en, this message translates to:
  /// **'Ibn Majah'**
  String get duaSrcIbnMajah;

  /// No description provided for @duaNoteIhram.
  ///
  /// In en, this message translates to:
  /// **'In the hadith these words were said about Hajj. Ad-Diya al-Maqdisi also transmitted them with an authentic chain. Ibn Majah\'s text does not have the word \"هَذِهِ\" (\"this\").'**
  String get duaNoteIhram;

  /// No description provided for @duaNoteSeeKaaba.
  ///
  /// In en, this message translates to:
  /// **'Words of Umar, transmitted by al-Bayhaqi (5/72) and Ibn Abi Shaybah (4/97). No special dua of the Prophet ﷺ on seeing the Kaaba has been transmitted, so you may ask Allah for whatever you wish.'**
  String get duaNoteSeeKaaba;

  /// No description provided for @duaNoteRabbiIghfir.
  ///
  /// In en, this message translates to:
  /// **'Words of the Companions Ibn Mas\'ud and Ibn Umar, transmitted by Ibn Abi Shaybah with authentic chains.'**
  String get duaNoteRabbiIghfir;

  /// No description provided for @duaNoteCondition.
  ///
  /// In en, this message translates to:
  /// **'Words the Prophet ﷺ taught Duba\'ah, who wanted to perform Hajj but was ill.'**
  String get duaNoteCondition;

  /// No description provided for @duaNoteSafaAyah.
  ///
  /// In en, this message translates to:
  /// **'The Prophet ﷺ recited the beginning of this verse at Safa (Muslim 1218).'**
  String get duaNoteSafaAyah;

  /// No description provided for @duaNoteArafat.
  ///
  /// In en, this message translates to:
  /// **'\"The best dua is the dua on the Day of Arafah, and the best of what I and the prophets before me have said is…\"'**
  String get duaNoteArafat;

  /// No description provided for @duaNoteSacrifice.
  ///
  /// In en, this message translates to:
  /// **'The Prophet ﷺ would mention the name of Allah and say the takbir, and when offering a sacrifice he asked Allah to accept it from him, his family and his community. \"Accept it from me\" is said by the person offering the sacrifice. The words \"this is from You and for You\" were transmitted by Jabir (Abu Dawud 2795) and are supported by a hadith of Abu Sa\'id al-Khudri in Abu Ya\'la.'**
  String get duaNoteSacrifice;

  /// No description provided for @duaNoteYunus.
  ///
  /// In en, this message translates to:
  /// **'The dua of the prophet Yunus. Whichever Muslim calls upon Allah with it, He will answer him (at-Tirmidhi 3505).'**
  String get duaNoteYunus;

  /// No description provided for @duaNoteSayyid.
  ///
  /// In en, this message translates to:
  /// **'The Prophet ﷺ called these words the best way of asking for forgiveness.'**
  String get duaNoteSayyid;

  /// No description provided for @duaNoteAfuww.
  ///
  /// In en, this message translates to:
  /// **'Aisha asked what to say on the Night of Decree, and the Prophet ﷺ taught her this dua.'**
  String get duaNoteAfuww;

  /// No description provided for @duaNoteTasbih.
  ///
  /// In en, this message translates to:
  /// **'Two phrases that are light on the tongue, heavy on the Scales and beloved to the Most Merciful.'**
  String get duaNoteTasbih;

  /// No description provided for @duaNoteLeavingHome.
  ///
  /// In en, this message translates to:
  /// **'Whoever says this when leaving home is protected from Shaytan.'**
  String get duaNoteLeavingHome;

  /// No description provided for @duaNoteLodging.
  ///
  /// In en, this message translates to:
  /// **'Whoever stops at a place and says this, nothing will harm him until he leaves it.'**
  String get duaNoteLodging;

  /// No description provided for @duaNoteIbrahim.
  ///
  /// In en, this message translates to:
  /// **'The dua of Ibrahim and Ismail when they were raising the Kaaba.'**
  String get duaNoteIbrahim;

  /// No description provided for @duaNoteFarewellResident.
  ///
  /// In en, this message translates to:
  /// **'This is how the Prophet ﷺ said farewell to Abu Hurayrah. The one leaving says it to those who stay.'**
  String get duaNoteFarewellResident;

  /// No description provided for @duaNoteFarewellTraveler.
  ///
  /// In en, this message translates to:
  /// **'Said to the person who is leaving.'**
  String get duaNoteFarewellTraveler;

  /// No description provided for @duaNoteReturn.
  ///
  /// In en, this message translates to:
  /// **'The Prophet ﷺ used to say this when returning from a military expedition, Hajj or Umrah, after three takbirs on every elevation.'**
  String get duaNoteReturn;

  /// No description provided for @duaNoteTravel.
  ///
  /// In en, this message translates to:
  /// **'The Prophet ﷺ used to say this after mounting his camel for a journey, following three takbirs.'**
  String get duaNoteTravel;

  /// No description provided for @duaPebbleTitle.
  ///
  /// In en, this message translates to:
  /// **'Takbir with Each Pebble'**
  String get duaPebbleTitle;

  /// No description provided for @duaPebbleTranslit.
  ///
  /// In en, this message translates to:
  /// **'Allahu akbar'**
  String get duaPebbleTranslit;

  /// No description provided for @duaPebbleTrans.
  ///
  /// In en, this message translates to:
  /// **'Allah is the Greatest'**
  String get duaPebbleTrans;

  /// No description provided for @duaIbrahimTitle.
  ///
  /// In en, this message translates to:
  /// **'Du\'a for the Acceptance of Worship'**
  String get duaIbrahimTitle;

  /// No description provided for @duaIbrahimTranslit.
  ///
  /// In en, this message translates to:
  /// **'Rabbana taqabbal minna, innaka antas-Sami\'ul-\'Alim. Rabbana waj\'alna muslimayni laka wa min dhurriyyatina ummatan muslimatan lak, wa arina manasikana wa tub \'alayna, innaka antat-Tawwabur-Rahim.'**
  String get duaIbrahimTranslit;

  /// No description provided for @duaIbrahimTrans.
  ///
  /// In en, this message translates to:
  /// **'Our Lord, accept [this] from us. Indeed You are the Hearing, the Knowing. Our Lord, and make us Muslims [in submission] to You and from our descendants a Muslim nation [in submission] to You. And show us our rites and accept our repentance. Indeed, You are the Accepting of repentance, the Merciful.'**
  String get duaIbrahimTrans;

  /// No description provided for @duaPrayerFamilyTitle.
  ///
  /// In en, this message translates to:
  /// **'Du\'a for Prayer and Forgiveness of Parents'**
  String get duaPrayerFamilyTitle;

  /// No description provided for @duaPrayerFamilyTranslit.
  ///
  /// In en, this message translates to:
  /// **'Rabbi-j\'alni muqimas-salati wa min dhurriyyati, Rabbana wa taqabbal du\'a\'. Rabbana-ghfir li wa liwalidayya wa lil-mu\'minina yawma yaqumul-hisab.'**
  String get duaPrayerFamilyTranslit;

  /// No description provided for @duaPrayerFamilyTrans.
  ///
  /// In en, this message translates to:
  /// **'My Lord, make me an establisher of prayer, and [many] from my descendants. Our Lord, and accept my supplication. Our Lord, forgive me and my parents and the believers the Day the account is established.'**
  String get duaPrayerFamilyTrans;

  /// No description provided for @duaParentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Du\'a for Parents'**
  String get duaParentsTitle;

  /// No description provided for @duaParentsTranslit.
  ///
  /// In en, this message translates to:
  /// **'Rabbi-rhamhuma kama rabbayani saghira.'**
  String get duaParentsTranslit;

  /// No description provided for @duaParentsTrans.
  ///
  /// In en, this message translates to:
  /// **'My Lord, have mercy upon them as they brought me up [when I was] small.'**
  String get duaParentsTrans;

  /// No description provided for @duaHeartsTitle.
  ///
  /// In en, this message translates to:
  /// **'Du\'a for Steadfastness of the Heart'**
  String get duaHeartsTitle;

  /// No description provided for @duaHeartsTranslit.
  ///
  /// In en, this message translates to:
  /// **'Rabbana la tuzigh qulubana ba\'da idh hadaytana wa hab lana mil-ladunka rahmah, innaka antal-Wahhab.'**
  String get duaHeartsTranslit;

  /// No description provided for @duaHeartsTrans.
  ///
  /// In en, this message translates to:
  /// **'Our Lord, let not our hearts deviate after You have guided us and grant us from Yourself mercy. Indeed, You are the Bestower.'**
  String get duaHeartsTrans;

  /// No description provided for @duaAdamTitle.
  ///
  /// In en, this message translates to:
  /// **'Du\'a of Adam and Hawwa for Forgiveness'**
  String get duaAdamTitle;

  /// No description provided for @duaAdamTranslit.
  ///
  /// In en, this message translates to:
  /// **'Rabbana zalamna anfusana wa in lam taghfir lana wa tarhamna lanakunanna minal-khasirin.'**
  String get duaAdamTranslit;

  /// No description provided for @duaAdamTrans.
  ///
  /// In en, this message translates to:
  /// **'Our Lord, we have wronged ourselves, and if You do not forgive us and have mercy upon us, we will surely be among the losers.'**
  String get duaAdamTrans;

  /// No description provided for @duaYunusTitle.
  ///
  /// In en, this message translates to:
  /// **'Du\'a of Yunus in Distress'**
  String get duaYunusTitle;

  /// No description provided for @duaYunusTranslit.
  ///
  /// In en, this message translates to:
  /// **'La ilaha illa anta, subhanaka inni kuntu minaz-zalimin.'**
  String get duaYunusTranslit;

  /// No description provided for @duaYunusTrans.
  ///
  /// In en, this message translates to:
  /// **'There is no deity except You; exalted are You. Indeed, I have been of the wrongdoers.'**
  String get duaYunusTrans;

  /// No description provided for @duaFamilyTitle.
  ///
  /// In en, this message translates to:
  /// **'Du\'a for the Family'**
  String get duaFamilyTitle;

  /// No description provided for @duaFamilyTranslit.
  ///
  /// In en, this message translates to:
  /// **'Rabbana hab lana min azwajina wa dhurriyyatina qurrata a\'yun, waj\'alna lil-muttaqina imama.'**
  String get duaFamilyTranslit;

  /// No description provided for @duaFamilyTrans.
  ///
  /// In en, this message translates to:
  /// **'Our Lord, grant us from among our wives and offspring comfort to our eyes and make us an example for the righteous.'**
  String get duaFamilyTrans;

  /// No description provided for @duaBelieversTitle.
  ///
  /// In en, this message translates to:
  /// **'Du\'a for Brothers in Faith'**
  String get duaBelieversTitle;

  /// No description provided for @duaBelieversTranslit.
  ///
  /// In en, this message translates to:
  /// **'Rabbana-ghfir lana wa li-ikhwaninal-ladhina sabaquna bil-iman, wa la taj\'al fi qulubina ghillal-lilladhina amanu, Rabbana innaka Ra\'ufur-Rahim.'**
  String get duaBelieversTranslit;

  /// No description provided for @duaBelieversTrans.
  ///
  /// In en, this message translates to:
  /// **'Our Lord, forgive us and our brothers who preceded us in faith and put not in our hearts [any] resentment toward those who have believed. Our Lord, indeed You are Kind and Merciful.'**
  String get duaBelieversTrans;

  /// No description provided for @duaBurdenTitle.
  ///
  /// In en, this message translates to:
  /// **'Du\'a for Forgiveness and Relief'**
  String get duaBurdenTitle;

  /// No description provided for @duaBurdenTranslit.
  ///
  /// In en, this message translates to:
  /// **'Rabbana la tu\'akhidhna in nasina aw akhta\'na, Rabbana wa la tahmil \'alayna isran kama hamaltahu \'alal-ladhina min qablina, Rabbana wa la tuhammilna ma la taqata lana bih, wa\'fu \'anna, waghfir lana, warhamna, anta mawlana fansurna \'alal-qawmil-kafirin.'**
  String get duaBurdenTranslit;

  /// No description provided for @duaBurdenTrans.
  ///
  /// In en, this message translates to:
  /// **'Our Lord, do not impose blame upon us if we have forgotten or erred. Our Lord, and lay not upon us a burden like that which You laid upon those before us. Our Lord, and burden us not with that which we have no ability to bear. And pardon us; and forgive us; and have mercy upon us. You are our protector, so give us victory over the disbelieving people.'**
  String get duaBurdenTrans;

  /// No description provided for @duaSayyidTitle.
  ///
  /// In en, this message translates to:
  /// **'The Best Du\'a for Forgiveness'**
  String get duaSayyidTitle;

  /// No description provided for @duaSayyidTranslit.
  ///
  /// In en, this message translates to:
  /// **'Allahumma anta Rabbi, la ilaha illa anta, khalaqtani wa ana \'abduk, wa ana \'ala \'ahdika wa wa\'dika mastata\'t. A\'udhu bika min sharri ma sana\'t, abu\'u laka bini\'matika \'alayya, wa abu\'u laka bidhanbi, faghfir li, fa-innahu la yaghfirudh-dhunuba illa ant.'**
  String get duaSayyidTranslit;

  /// No description provided for @duaSayyidTrans.
  ///
  /// In en, this message translates to:
  /// **'O Allah, You are my Lord, there is no deity except You. You created me and I am Your servant. I keep my covenant and promise to You as best I can. I seek refuge in You from the evil of what I have done. I acknowledge Your favour upon me and I acknowledge my sin. So forgive me, for no one forgives sins except You.'**
  String get duaSayyidTrans;

  /// No description provided for @duaAbuBakrTitle.
  ///
  /// In en, this message translates to:
  /// **'The Du\'a the Prophet ﷺ Taught Abu Bakr'**
  String get duaAbuBakrTitle;

  /// No description provided for @duaAbuBakrTranslit.
  ///
  /// In en, this message translates to:
  /// **'Allahumma inni zalamtu nafsi zulman kathiran, wa la yaghfirudh-dhunuba illa ant, faghfir li maghfiratan min \'indika, warhamni, innaka antal-Ghafurur-Rahim.'**
  String get duaAbuBakrTranslit;

  /// No description provided for @duaAbuBakrTrans.
  ///
  /// In en, this message translates to:
  /// **'O Allah, I have wronged myself many times, and no one forgives sins except You. So forgive me with forgiveness from You and have mercy upon me. Indeed, You are the Forgiving, the Merciful.'**
  String get duaAbuBakrTrans;

  /// No description provided for @duaReligionTitle.
  ///
  /// In en, this message translates to:
  /// **'Du\'a for Religion and Life'**
  String get duaReligionTitle;

  /// No description provided for @duaReligionTranslit.
  ///
  /// In en, this message translates to:
  /// **'Allahumma aslih li diniyal-ladhi huwa \'ismatu amri, wa aslih li dunyayal-lati fiha ma\'ashi, wa aslih li akhiratil-lati fiha ma\'adi, waj\'alil-hayata ziyadatan li fi kulli khayr, waj\'alil-mawta rahatan li min kulli sharr.'**
  String get duaReligionTranslit;

  /// No description provided for @duaReligionTrans.
  ///
  /// In en, this message translates to:
  /// **'O Allah, set right my religion, which safeguards me, set right my worldly life, in which is my livelihood, and set right my Hereafter, to which I shall return. Make life an increase in every good for me, and make death a relief for me from every evil.'**
  String get duaReligionTrans;

  /// No description provided for @duaGuidanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Du\'a for Guidance and Sufficiency'**
  String get duaGuidanceTitle;

  /// No description provided for @duaGuidanceTranslit.
  ///
  /// In en, this message translates to:
  /// **'Allahumma inni as\'alukal-huda wat-tuqa wal-\'afafa wal-ghina.'**
  String get duaGuidanceTranslit;

  /// No description provided for @duaGuidanceTrans.
  ///
  /// In en, this message translates to:
  /// **'O Allah, I ask You for guidance, piety, chastity and sufficiency.'**
  String get duaGuidanceTrans;

  /// No description provided for @duaMercyTitle.
  ///
  /// In en, this message translates to:
  /// **'A Short Du\'a for Everything You Need'**
  String get duaMercyTitle;

  /// No description provided for @duaMercyTranslit.
  ///
  /// In en, this message translates to:
  /// **'Allahumma-ghfir li, warhamni, wahdini, warzuqni.'**
  String get duaMercyTranslit;

  /// No description provided for @duaMercyTrans.
  ///
  /// In en, this message translates to:
  /// **'O Allah, forgive me, have mercy upon me, guide me and provide for me.'**
  String get duaMercyTrans;

  /// No description provided for @duaMuqallibTitle.
  ///
  /// In en, this message translates to:
  /// **'Du\'a for Firmness in Faith'**
  String get duaMuqallibTitle;

  /// No description provided for @duaMuqallibTranslit.
  ///
  /// In en, this message translates to:
  /// **'Ya Muqallibal-qulub, thabbit qalbi \'ala dinik.'**
  String get duaMuqallibTranslit;

  /// No description provided for @duaMuqallibTrans.
  ///
  /// In en, this message translates to:
  /// **'O Turner of hearts, make my heart firm in Your religion.'**
  String get duaMuqallibTrans;

  /// No description provided for @duaWorryTitle.
  ///
  /// In en, this message translates to:
  /// **'Du\'a against Worry, Grief and Debt'**
  String get duaWorryTitle;

  /// No description provided for @duaWorryTranslit.
  ///
  /// In en, this message translates to:
  /// **'Allahumma inni a\'udhu bika minal-hammi wal-hazan, wal-\'ajzi wal-kasal, wal-jubni wal-bukhl, wa dala\'id-dayn, wa ghalabatir-rijal.'**
  String get duaWorryTranslit;

  /// No description provided for @duaWorryTrans.
  ///
  /// In en, this message translates to:
  /// **'O Allah, I seek refuge in You from worry and grief, from incapacity and laziness, from cowardice and miserliness, from the burden of debt and from being overpowered by people.'**
  String get duaWorryTrans;

  /// No description provided for @duaBlessingLossTitle.
  ///
  /// In en, this message translates to:
  /// **'Du\'a for Keeping Blessings'**
  String get duaBlessingLossTitle;

  /// No description provided for @duaBlessingLossTranslit.
  ///
  /// In en, this message translates to:
  /// **'Allahumma inni a\'udhu bika min zawali ni\'matik, wa tahawwuli \'afiyatik, wa fuja\'ati niqmatik, wa jami\'i sakhatik.'**
  String get duaBlessingLossTranslit;

  /// No description provided for @duaBlessingLossTrans.
  ///
  /// In en, this message translates to:
  /// **'O Allah, I seek refuge in You from the loss of Your favour, from a change in the well-being You have granted, from the suddenness of Your punishment and from all that brings Your anger.'**
  String get duaBlessingLossTrans;

  /// No description provided for @duaAfuwwTitle.
  ///
  /// In en, this message translates to:
  /// **'Du\'a for Pardon'**
  String get duaAfuwwTitle;

  /// No description provided for @duaAfuwwTranslit.
  ///
  /// In en, this message translates to:
  /// **'Allahumma innaka \'afuwwun tuhibbul-\'afwa fa\'fu \'anni.'**
  String get duaAfuwwTranslit;

  /// No description provided for @duaAfuwwTrans.
  ///
  /// In en, this message translates to:
  /// **'O Allah, You are Pardoning and love to pardon, so pardon me.'**
  String get duaAfuwwTrans;

  /// No description provided for @duaTasbihTitle.
  ///
  /// In en, this message translates to:
  /// **'Words Beloved to Allah'**
  String get duaTasbihTitle;

  /// No description provided for @duaTasbihTranslit.
  ///
  /// In en, this message translates to:
  /// **'Subhanallahil-\'Azim, subhanallahi wa bihamdih.'**
  String get duaTasbihTranslit;

  /// No description provided for @duaTasbihTrans.
  ///
  /// In en, this message translates to:
  /// **'Glory be to Allah the Magnificent, glory be to Allah, and praise be to Him.'**
  String get duaTasbihTrans;

  /// No description provided for @duaLeavingHomeTitle.
  ///
  /// In en, this message translates to:
  /// **'On Leaving Home'**
  String get duaLeavingHomeTitle;

  /// No description provided for @duaLeavingHomeTranslit.
  ///
  /// In en, this message translates to:
  /// **'Bismillah, tawakkaltu \'alallah, la hawla wa la quwwata illa billah.'**
  String get duaLeavingHomeTranslit;

  /// No description provided for @duaLeavingHomeTrans.
  ///
  /// In en, this message translates to:
  /// **'In the name of Allah, I rely upon Allah. There is no power and no strength except through Allah.'**
  String get duaLeavingHomeTrans;

  /// No description provided for @duaFarewellResidentTitle.
  ///
  /// In en, this message translates to:
  /// **'Farewell to Those Who Stay'**
  String get duaFarewellResidentTitle;

  /// No description provided for @duaFarewellResidentTranslit.
  ///
  /// In en, this message translates to:
  /// **'Astawdi\'ukallahal-ladhi la tadi\'u wada\'i\'uh.'**
  String get duaFarewellResidentTranslit;

  /// No description provided for @duaFarewellResidentTrans.
  ///
  /// In en, this message translates to:
  /// **'I entrust you to Allah, with Whom what is entrusted is never lost.'**
  String get duaFarewellResidentTrans;

  /// No description provided for @duaFarewellTravelerTitle.
  ///
  /// In en, this message translates to:
  /// **'Farewell to the One Who Is Leaving'**
  String get duaFarewellTravelerTitle;

  /// No description provided for @duaFarewellTravelerTranslit.
  ///
  /// In en, this message translates to:
  /// **'Astawdi\'ullaha dinaka wa amanataka wa khawatima \'amalik.'**
  String get duaFarewellTravelerTranslit;

  /// No description provided for @duaFarewellTravelerTrans.
  ///
  /// In en, this message translates to:
  /// **'I entrust to Allah your religion, your trustworthiness and the outcome of your deeds.'**
  String get duaFarewellTravelerTrans;

  /// No description provided for @duaTravelTitle.
  ///
  /// In en, this message translates to:
  /// **'Du\'a at the Start of a Journey'**
  String get duaTravelTitle;

  /// No description provided for @duaTravelTranslit.
  ///
  /// In en, this message translates to:
  /// **'Subhanal-ladhi sakhkhara lana hadha wa ma kunna lahu muqrinin, wa inna ila Rabbina lamunqalibun. Allahumma inna nas\'aluka fi safarina hadhal-birra wat-taqwa, wa minal-\'amali ma tarda. Allahumma hawwin \'alayna safarana hadha watwi \'anna bu\'dah. Allahumma antas-Sahibu fis-safar, wal-Khalifatu fil-ahl. Allahumma inni a\'udhu bika min wa\'tha\'is-safar, wa ka\'abatil-manzar, wa su\'il-munqalabi fil-mali wal-ahl.'**
  String get duaTravelTranslit;

  /// No description provided for @duaTravelTrans.
  ///
  /// In en, this message translates to:
  /// **'Glory be to Him Who has subjected this to us, for we could not have done it ourselves. Indeed, to our Lord we will return. O Allah, we ask You on this journey of ours for righteousness, piety and deeds that please You. O Allah, make this journey easy for us and shorten its distance. O Allah, You are the Companion on the journey and the Guardian of the family. O Allah, I seek refuge in You from the hardships of travel, from distressing sights and from a bad turn in property and family.'**
  String get duaTravelTrans;

  /// No description provided for @duaLodgingTitle.
  ///
  /// In en, this message translates to:
  /// **'On Stopping at a New Place'**
  String get duaLodgingTitle;

  /// No description provided for @duaLodgingTranslit.
  ///
  /// In en, this message translates to:
  /// **'A\'udhu bikalimatillahit-tammati min sharri ma khalaq.'**
  String get duaLodgingTranslit;

  /// No description provided for @duaLodgingTrans.
  ///
  /// In en, this message translates to:
  /// **'I seek refuge in the perfect words of Allah from the evil of what He has created.'**
  String get duaLodgingTrans;

  /// No description provided for @duaReturnTitle.
  ///
  /// In en, this message translates to:
  /// **'On Returning Home'**
  String get duaReturnTitle;

  /// No description provided for @duaReturnTranslit.
  ///
  /// In en, this message translates to:
  /// **'La ilaha illallahu wahdahu la sharika lah, lahul-mulku wa lahul-hamd, wa huwa \'ala kulli shay\'in qadir. Ayibuna ta\'ibuna \'abiduna sajiduna li-Rabbina hamidun. Sadaqallahu wa\'dah, wa nasara \'abdah, wa hazamal-ahzaba wahdah.'**
  String get duaReturnTranslit;

  /// No description provided for @duaReturnTrans.
  ///
  /// In en, this message translates to:
  /// **'There is no deity except Allah alone, Who has no partner. To Him belongs sovereignty and to Him belongs praise, and He has power over all things. We are returning, repenting, worshipping, prostrating and praising our Lord. Allah fulfilled His promise, helped His servant and alone defeated the confederate tribes.'**
  String get duaReturnTrans;

  /// No description provided for @duaGravesTitle.
  ///
  /// In en, this message translates to:
  /// **'Greeting at the Cemetery'**
  String get duaGravesTitle;

  /// No description provided for @duaGravesTranslit.
  ///
  /// In en, this message translates to:
  /// **'As-salamu \'alaykum ahlad-diyari minal-mu\'minina wal-muslimin, wa inna in sha\'allahu lalahiqun, as\'alullaha lana wa lakumul-\'afiyah.'**
  String get duaGravesTranslit;

  /// No description provided for @duaGravesTrans.
  ///
  /// In en, this message translates to:
  /// **'Peace be upon you, inhabitants of these dwellings, believers and Muslims. We, if Allah wills, will join you. I ask Allah for well-being for us and for you.'**
  String get duaGravesTrans;

  /// No description provided for @readingTextSize.
  ///
  /// In en, this message translates to:
  /// **'Text Size'**
  String get readingTextSize;

  /// No description provided for @searchNoResults.
  ///
  /// In en, this message translates to:
  /// **'No Results'**
  String get searchNoResults;

  /// No description provided for @playerPlay.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get playerPlay;

  /// No description provided for @playerPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get playerPause;

  /// No description provided for @playerRepeat.
  ///
  /// In en, this message translates to:
  /// **'Repeat'**
  String get playerRepeat;

  /// No description provided for @playerSpeed.
  ///
  /// In en, this message translates to:
  /// **'Speed'**
  String get playerSpeed;

  /// No description provided for @checklistDone.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get checklistDone;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'ar',
    'de',
    'en',
    'fr',
    'id',
    'ru',
    'tr',
    'ur',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
    case 'id':
      return AppLocalizationsId();
    case 'ru':
      return AppLocalizationsRu();
    case 'tr':
      return AppLocalizationsTr();
    case 'ur':
      return AppLocalizationsUr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
