import '../constants/app_constants.dart';
import 'preferences_repository.dart';

/// Отметки чек-листа хаджа и поправка даты хиджры.
class HajjGuideRepository {
  final PreferencesRepository _prefs = PreferencesRepository();

  /// Отметки в виде «день:пункт», например «3:0» — первый пункт третьего дня.
  Future<Set<String>> loadChecked() async {
    final raw = await _prefs.getString(PrefsKeys.hajjChecklist) ?? '';
    return raw.split(',').where((id) => id.isNotEmpty).toSet();
  }

  Future<void> saveChecked(Set<String> checked) =>
      _prefs.setString(PrefsKeys.hajjChecklist, checked.join(','));

  Future<int> loadHijriAdjustment() async {
    final value = await _prefs.getInt(PrefsKeys.hijriAdjustment) ?? 0;
    return value.clamp(-1, 1);
  }

  Future<void> saveHijriAdjustment(int value) =>
      _prefs.setInt(PrefsKeys.hijriAdjustment, value.clamp(-1, 1));
}
