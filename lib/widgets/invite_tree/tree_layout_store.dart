import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../constants/app_constants.dart';
import '../../models/invite_tree.dart';
import '../../repositories/preferences_repository.dart';
import 'tree_layout.dart';

/// Помнит дерево, каким человек видел его в последний раз: места листьев не
/// меняются, а новых людей можно показать отдельно. Хранится только на устройстве; имён и контактов в записи нет.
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

  /// Забывает дерево: в следующий раз оно вырастет целиком.
  Future<void> clear() => _preferences.remove(_key);
}

/// Больше этого числа людей раскладываем в отдельном изоляте.
const int _backgroundFrom = 60;

/// Раскладка для [tree] и `seen` — дерево из записи [saved], если она от него
/// же. Прежние листья остаются на местах — из [previous] или из записи.
/// `seenCount` — сколько людей было в записи вместе с исчезнувшими почками.
Future<({TreeLayout layout, TreeLayout? seen, int seenCount})> layoutInviteTree(
  InviteTree tree, {
  TreeLayout? previous,
  String? saved,
}) {
  final job = (tree: tree, previous: previous, saved: saved);
  return tree.nodes.length < _backgroundFrom
      ? SynchronousFuture(_layout(job))
      : compute(_layout, job);
}

({TreeLayout layout, TreeLayout? seen, int seenCount}) _layout(
  ({InviteTree tree, TreeLayout? previous, String? saved}) j,
) {
  final saved = j.saved;
  if (saved != null) {
    try {
      final json = jsonDecode(saved) as Map<String, Object?>;
      final seen = TreeLayout.fromJson(json, j.tree);
      if (seen != null) {
        return (
          layout: TreeLayout.update(seen, j.tree),
          seen: seen,
          seenCount: (json['people']! as List).length,
        );
      }
    } on Object catch (error) {
      // Испорченная запись — не повод не показать дерево: разложим заново.
      debugPrint('Раскладка дерева не прочиталась: $error');
    }
  }
  return (
    layout: TreeLayout.update(j.previous, j.tree),
    seen: null,
    seenCount: 0,
  );
}
