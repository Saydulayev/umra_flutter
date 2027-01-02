import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

/// Platform-adaptive icons: CupertinoIcons on iOS, Material Icons on Android.
class PlatformIcons {
  static bool get _isIOS => Platform.isIOS;

  static IconData get settings =>
      _isIOS ? CupertinoIcons.settings : Icons.settings_outlined;
  static IconData get clock =>
      _isIOS ? CupertinoIcons.clock : Icons.access_time_rounded;
  // RTL-мирроринг (для арабской локали):
  // • Icons.chevron_right (Material) и CupertinoIcons.back — уже имеют
  //   matchTextDirection: true в исходниках Flutter, зеркалятся сами.
  // • CupertinoIcons.chevron_right его НЕ имеет, поэтому для iOS используем
  //   const-копию с matchTextDirection: true. Именно const — иначе runtime
  //   IconData ломает tree-shaker в release-сборке (--tree-shake-icons).
  static const IconData _chevronRightCupertinoRtl = IconData(
    0xf3d3, // = CupertinoIcons.chevron_right
    fontFamily: CupertinoIcons.iconFont,
    fontPackage: CupertinoIcons.iconFontPackage,
    matchTextDirection: true,
  );
  static IconData get chevronRight =>
      _isIOS ? _chevronRightCupertinoRtl : Icons.chevron_right;
  static const IconData _chevronLeftCupertinoRtl = IconData(
    0xf3d2, // = CupertinoIcons.chevron_left
    fontFamily: CupertinoIcons.iconFont,
    fontPackage: CupertinoIcons.iconFontPackage,
    matchTextDirection: true,
  );
  static IconData get chevronLeft =>
      _isIOS ? _chevronLeftCupertinoRtl : Icons.chevron_left;
  static IconData get info =>
      _isIOS ? CupertinoIcons.info : Icons.info_outline_rounded;
  static IconData get arrowBack =>
      _isIOS ? CupertinoIcons.back : Icons.arrow_back;
  static IconData get refresh =>
      _isIOS ? CupertinoIcons.arrow_clockwise : Icons.refresh;
  static IconData get check => _isIOS ? CupertinoIcons.checkmark : Icons.check;
  static IconData get checkCircle =>
      _isIOS ? CupertinoIcons.checkmark_circle_fill : Icons.check_circle;
  static IconData get plus => _isIOS ? CupertinoIcons.plus : Icons.add;
  static IconData get cancel =>
      _isIOS ? CupertinoIcons.xmark_circle_fill : Icons.cancel;
  static IconData get close => _isIOS ? CupertinoIcons.xmark : Icons.close;
  static IconData get repeat => _isIOS ? CupertinoIcons.repeat : Icons.repeat;
  static IconData get pause => _isIOS ? CupertinoIcons.pause_fill : Icons.pause;
  static IconData get playArrow =>
      _isIOS ? CupertinoIcons.play_fill : Icons.play_arrow;
  static IconData get errorOutline =>
      _isIOS ? CupertinoIcons.exclamationmark_circle : Icons.error_outline;
  static IconData get chevronDown =>
      _isIOS ? CupertinoIcons.chevron_down : Icons.keyboard_arrow_down;
  static IconData get textFormat =>
      _isIOS ? CupertinoIcons.textformat : Icons.text_fields;
  static IconData get notifications =>
      _isIOS ? CupertinoIcons.bell : Icons.notifications_outlined;
  static IconData get feedback =>
      _isIOS ? CupertinoIcons.chat_bubble_text : Icons.feedback_outlined;
  static IconData get starOutline =>
      _isIOS ? CupertinoIcons.star : Icons.star_outline;
  static IconData get language =>
      _isIOS ? CupertinoIcons.globe : Icons.language;
  static IconData get palette =>
      _isIOS ? CupertinoIcons.paintbrush : Icons.palette_outlined;
  static IconData get illustrations =>
      _isIOS ? CupertinoIcons.photo : Icons.image_outlined;
  static IconData get donation =>
      _isIOS ? CupertinoIcons.heart : Icons.paid_outlined;
  static IconData get share =>
      _isIOS ? CupertinoIcons.share : Icons.share_outlined;

  /// Дерево приглашений. На iPhone — контурный системный символ «tree»
  /// (SF Symbols). Apple разрешает его только на своих устройствах, поэтому на
  /// Android остаётся залитое дерево: в наборе Material есть только ёлки.
  static Widget tree({required Color color}) => _isIOS
      ? ImageIcon(const AssetImage('assets/icons/ios/tree.png'), color: color)
      : Icon(CupertinoIcons.tree, color: color);
  static IconData get privacy =>
      _isIOS ? CupertinoIcons.lock_shield : Icons.privacy_tip_outlined;
  static IconData get copy => _isIOS ? CupertinoIcons.doc_on_doc : Icons.copy;
  static IconData get expandMore =>
      _isIOS ? CupertinoIcons.chevron_down : Icons.expand_more;
  static IconData get book =>
      _isIOS ? CupertinoIcons.book : Icons.auto_stories_outlined;
  static IconData get compass =>
      _isIOS ? CupertinoIcons.compass : Icons.explore_outlined;

  // ─── Дуа: значок категории ───────────────────────────────────────

  static IconData duaCategory(String id) => switch (id) {
    'travel' => _isIOS ? CupertinoIcons.map : Icons.map_outlined,
    'hajj' => _isIOS ? CupertinoIcons.sun_max : Icons.wb_sunny_outlined,
    'umrah' => _isIOS ? CupertinoIcons.cube : Icons.mosque_outlined,
    _ => _isIOS ? CupertinoIcons.book : Icons.menu_book_outlined,
  };

  // ─── «Полезное»: значок раздела ──────────────────────────────────────────

  static IconData chapter(String id) => _isIOS
      ? switch (id) {
          'guide_prepare' => CupertinoIcons.bag,
          'guide_hajjtypes' => CupertinoIcons.square_list,
          'guide_miqats' => CupertinoIcons.map_pin_ellipse,
          'safar' => CupertinoIcons.airplane,
          'guide_ihram' => CupertinoIcons.hand_raised,
          'guide_women' => CupertinoIcons.person,
          'guide_others' => CupertinoIcons.person_2,
          'guide_duaplaces' => CupertinoIcons.moon_stars,
          'guide_haram' => CupertinoIcons.building_2_fill,
          'guide_whatif' => CupertinoIcons.question_circle,
          'guide_mistakes' => CupertinoIcons.exclamationmark_triangle,
          'guide_madinah' => CupertinoIcons.location,
          'janaza' => CupertinoIcons.person_3,
          'guide_farewell' => CupertinoIcons.clock,
          'guide_merits' || 'virtues' => CupertinoIcons.star,
          'obligation' => CupertinoIcons.doc_text,
          'etiquette' => CupertinoIcons.heart,
          _ => CupertinoIcons.info,
        }
      : switch (id) {
          'guide_prepare' => Icons.luggage_outlined,
          'guide_hajjtypes' => Icons.format_list_bulleted,
          'guide_miqats' => Icons.pin_drop_outlined,
          'safar' => Icons.flight_outlined,
          'guide_ihram' => Icons.back_hand_outlined,
          'guide_women' => Icons.person_outline,
          'guide_others' => Icons.people_outline,
          'guide_duaplaces' => Icons.nights_stay_outlined,
          'guide_haram' => Icons.mosque_outlined,
          'guide_whatif' => Icons.help_outline,
          'guide_mistakes' => Icons.warning_amber_outlined,
          'guide_madinah' => Icons.place_outlined,
          'janaza' => Icons.groups_outlined,
          'guide_farewell' => Icons.history_edu_outlined,
          'guide_merits' || 'virtues' => Icons.star_outline,
          'obligation' => Icons.article_outlined,
          'etiquette' => Icons.favorite_border,
          _ => Icons.info_outline,
        };

  // ─── Bottom tab bar: outline (inactive) / filled (active) pairs ─────────────
  static IconData get home =>
      _isIOS ? CupertinoIcons.house : Icons.home_outlined;
  static IconData get homeFill =>
      _isIOS ? CupertinoIcons.house_fill : Icons.home;
  static IconData get location =>
      _isIOS ? CupertinoIcons.location : Icons.place_outlined;
  static IconData get locationFill =>
      _isIOS ? CupertinoIcons.location_solid : Icons.place;
  static IconData get bookFill =>
      _isIOS ? CupertinoIcons.book_fill : Icons.auto_stories;
  static IconData get clockFill =>
      _isIOS ? CupertinoIcons.clock_fill : Icons.access_time_filled;
}
