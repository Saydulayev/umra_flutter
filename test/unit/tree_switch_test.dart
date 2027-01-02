import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:umra_flutter/repositories/preferences_repository.dart';
import 'package:umra_flutter/services/invite_service.dart';
import 'package:umra_flutter/services/tree_switch.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    PreferencesRepository().resetCacheForTesting();
  });

  TreeSwitch answering(String text) => TreeSwitch(read: (_) async => text);

  test('файл лежит на сайте приглашений', () {
    expect(
      '${TreeSwitch(server: InviteServer.firebase).address}',
      'https://umraguide.web.app/app.json',
    );
  });

  test('файл в проекте понятен приложению и оставляет дерево', () async {
    final file = File('invite_server/public/app.json').readAsStringSync();
    SharedPreferences.setMockInitialValues({'isTreeOn': false});
    expect(await answering(file).refresh(), isTrue);
  });

  test('до первого ответа дерево включено', () async {
    expect(await TreeSwitch().isOn(), isTrue);
  });

  test('выключает, помнит ответ и включает обратно', () async {
    expect(await answering('{"tree": false}').refresh(), isFalse);
    expect(await TreeSwitch().isOn(), isFalse);
    expect(await answering('{"tree": true}').refresh(), isTrue);
    expect(await TreeSwitch().isOn(), isTrue);
  });

  for (final wasOn in [true, false]) {
    test('сбой ничего не меняет, было ${wasOn ? 'вкл' : 'выкл'}', () async {
      await answering('{"tree": $wasOn}').refresh();
      for (final text in ['', '<html>', '[]', '{}', '{"tree": "false"}']) {
        expect(await answering(text).refresh(), wasOn, reason: text);
      }
      final offline = TreeSwitch(
        read: (_) => throw const SocketException('нет сети'),
      );
      expect(await offline.refresh(), wasOn);
    });
  }
}
