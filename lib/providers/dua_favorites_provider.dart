import 'package:flutter/foundation.dart';

import '../constants/app_constants.dart';
import '../models/dua_model.dart';
import '../repositories/preferences_repository.dart';

/// Избранные дуа. Хранятся на устройстве в порядке добавления.
class DuaFavoritesProvider extends ChangeNotifier {
  final PreferencesRepository _prefs = PreferencesRepository();
  List<String> _ids = [];

  DuaFavoritesProvider() {
    _load();
  }

  Future<void> _load() async {
    final raw = await _prefs.getString(PrefsKeys.favoriteDuas) ?? '';
    _ids = raw.split(',').where((id) => id.isNotEmpty).toList();
    notifyListeners();
  }

  bool contains(String duaId) => _ids.contains(duaId);

  /// Дуа из «Книги Дуа» и «Полезного»; те, которых больше нет, пропускаются.
  List<Dua> get duas {
    final byId = {
      for (final category in DuaBookData.allCategories)
        for (final dua in category.duas) dua.id: dua,
    };
    return [for (final id in _ids) ?byId[id]];
  }

  Future<void> toggle(String duaId) async {
    _ids = contains(duaId)
        ? _ids.where((id) => id != duaId).toList()
        : [..._ids, duaId];
    notifyListeners();
    await _prefs.setString(PrefsKeys.favoriteDuas, _ids.join(','));
  }
}
