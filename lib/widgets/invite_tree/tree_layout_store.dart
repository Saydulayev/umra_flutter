import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../constants/app_constants.dart';
import '../../models/invite_tree.dart';
import '../../repositories/preferences_repository.dart';
import 'tree_layout.dart';

/// Помнит места листьев между запусками, чтобы дерево не выглядело каждый раз
/// другим. Хранится только на устройстве; имён и контактов в записи нет.
class InviteTreeLayoutStore {
  final PreferencesRepository _preferences;
  final String _key;

  InviteTreeLayoutStore({
    PreferencesRepository? preferences,
    String key = PrefsKeys.inviteTreeLayout,
  }) : _preferences = preferences ?? PreferencesRepository(),
       _key = key;

  Future<String?> read() => _preferences.getString(_key);

  Future<void> write(TreeLayout layout) =>
      _preferences.setString(_key, jsonEncode(layout.toJson()));
}

/// Больше этого числа людей раскладываем в отдельном изоляте.
const int _backgroundFrom = 60;

/// Раскладка для [tree]. Прежние листья остаются на местах — из [previous] или
/// из записи [saved].
Future<TreeLayout> layoutInviteTree(
  InviteTree tree, {
  TreeLayout? previous,
  String? saved,
}) {
  final job = (tree: tree, previous: previous, saved: saved);
  return tree.nodes.length < _backgroundFrom
      ? SynchronousFuture(_layout(job))
      : compute(_layout, job);
}

TreeLayout _layout(({InviteTree tree, TreeLayout? previous, String? saved}) j) {
  final saved = j.saved;
  if (saved != null) {
    try {
      final json = jsonDecode(saved) as Map<String, Object?>;
      final layout = TreeLayout.fromJson(json, j.tree);
      if (layout != null) return layout;
    } on Object catch (error) {
      // Испорченная запись — не повод не показать дерево: разложим заново.
      debugPrint('Раскладка дерева не прочиталась: $error');
    }
  }
  return TreeLayout.update(j.previous, j.tree);
}
