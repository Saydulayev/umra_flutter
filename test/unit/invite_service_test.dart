import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:umra_flutter/constants/app_constants.dart';
import 'package:umra_flutter/models/invite_tree.dart';
import 'package:umra_flutter/repositories/preferences_repository.dart';

import '../helpers/fake_invite_server.dart';

List<(int, int?, bool, int)> _people(InviteTree? tree) => [
  for (final n in tree!.nodes) (n.id, n.parentId, n.installed, n.depth),
];

void main() {
  late FakeInviteServer server;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    PreferencesRepository().resetCacheForTesting();
    server = FakeInviteServer();
  });

  test('ссылка появляется один раз и переживает перезапуск', () async {
    final first = server.service();
    expect(first.link, isNull);
    expect(await first.saved(), isNull);
    expect((await first.refresh()).nodes, isEmpty);
    expect('${first.link}', matches(RegExp(r'/i/[A-Za-z0-9]{12}$')));

    final second = server.service();
    expect((await second.saved())!.nodes, isEmpty);
    expect(second.link, first.link);
    await second.refresh();
    expect(second.link, first.link);
    expect(server.starts, 1);
  });

  test('почка, лист и друг друга', () async {
    final service = server.service();
    server
      ..open('a')
      ..open('b')
      ..install('b')
      ..open('c', parent: 'b')
      // Пригласивший изменился позже того, кого привёл.
      ..install('a')
      ..open('d', parent: 'a')
      ..install('a');
    final tree = await service.refresh();
    expect(_people(tree), [
      (0, null, true, 1),
      (1, null, true, 1),
      (2, 1, false, 2),
      (3, 0, false, 2),
    ]);
  });

  test('загружается только новое, места людей не меняются', () async {
    final service = server.service();
    server
      ..open('a')
      ..open('b');
    await service.refresh();
    expect(server.since, isNull);

    server
      ..open('c')
      ..install('a');
    final tree = await service.refresh();
    expect(server.since, isNotNull);
    expect(_people(tree), [
      (0, null, true, 1),
      (1, null, false, 1),
      (2, null, false, 1),
    ]);
    expect(_people(await server.service().saved()), _people(tree));
  });

  test('без связи дерево остаётся прежним', () async {
    server.open('a');
    await server.service().refresh();
    server.isDown = true;
    final service = server.service();
    expect((await service.saved())!.nodes, hasLength(1));
    await expectLater(service.refresh(), throwsException);
    expect((await service.saved())!.nodes, hasLength(1));
    expect(service.link, isNotNull);
  });

  test('если сервер забыл вход, дерево начинается заново', () async {
    server.open('a');
    final first = server.service();
    await first.refresh();
    server.knowsUser = false;
    final second = server.service();
    await second.refresh();
    expect(server.starts, 2);
    expect(second.link, isNot(first.link));
  });

  test('испорченная запись не мешает открыть дерево', () async {
    SharedPreferences.setMockInitialValues({PrefsKeys.inviteAccount: '{'});
    PreferencesRepository().resetCacheForTesting();
    final service = server.service();
    expect(await service.saved(), isNull);
    await service.refresh();
    expect(service.link, isNotNull);
  });
}
