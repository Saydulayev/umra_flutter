import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:umra_flutter/constants/app_constants.dart';
import 'package:umra_flutter/models/invite_tree.dart';
import 'package:umra_flutter/repositories/preferences_repository.dart';
import 'package:umra_flutter/services/invite_service.dart';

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

  Future<InviteService> started() async {
    final service = server.service();
    await service.start();
    return service;
  }

  test('пока человек не делится, приложение ничего не отправляет', () async {
    final service = server.service();
    expect(await service.saved(), isNull);
    expect((await service.refresh()).nodes, isEmpty);
    expect(service.link, isNull);
    expect(server.requests, 0);
  });

  test('ссылка появляется один раз и переживает перезапуск', () async {
    final first = await started();
    expect((await first.refresh()).nodes, isEmpty);
    expect('${first.link}', matches(RegExp(r'/i/[A-Za-z0-9]{12}$')));

    final second = server.service();
    expect((await second.saved())!.nodes, isEmpty);
    expect(second.link, first.link);
    await second.start();
    await second.refresh();
    expect(second.link, first.link);
    expect(server.users, 1);
  });

  test('почка, лист и друг друга', () async {
    final service = await started();
    final me = inviteCode(service);
    server
      ..open('a', parent: me)
      ..open('b', parent: me)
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
    final service = await started();
    final me = inviteCode(service);
    server
      ..open('a', parent: me)
      ..open('b', parent: me);
    await service.refresh();
    expect(server.since, isNull);

    server
      ..open('c', parent: me)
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
    final first = await started();
    server.open('a', parent: inviteCode(first));
    await first.refresh();
    server.isDown = true;
    final service = server.service();
    expect((await service.saved())!.nodes, hasLength(1));
    await expectLater(service.refresh(), throwsException);
    expect((await service.saved())!.nodes, hasLength(1));
    expect(service.link, isNotNull);
  });

  test('если сервер забыл вход, дерево начинается заново', () async {
    final first = await started();
    server.open('a', parent: inviteCode(first));
    await first.refresh();
    server.knowsUser = false;
    final second = server.service();
    expect((await second.refresh()).nodes, isEmpty);
    expect(second.link, isNull);
    await second.start();
    expect(second.link, isNot(first.link));
  });

  test('испорченная запись не мешает открыть дерево', () async {
    SharedPreferences.setMockInitialValues({PrefsKeys.inviteAccount: '{'});
    PreferencesRepository().resetCacheForTesting();
    final service = await started();
    expect(service.link, isNotNull);
  });

  group('ветвь друга', () {
    const guest = 'Guest1234567';
    const link = 'http://localhost:5002/i/$guest';

    test('люди друга видны и ему, и пригласившему', () async {
      final me = await started();
      server
        ..open(guest, parent: inviteCode(me))
        ..install(guest);

      final friend = server.service('friend');
      expect(await friend.join('Приглашение: $link'), InviteJoin.joined);
      expect('${friend.link}', link);
      server
        ..open('c', parent: guest)
        ..install('c');
      expect(_people(await friend.refresh()), [(0, null, true, 1)]);
      final mine = await me.refresh();
      expect(_people(mine), [(0, null, true, 1), (1, 0, true, 2)]);
      expect(mine.shared, 1);
    });

    test('кто вставил приглашение, тот уже установил', () async {
      final me = await started();
      server.open(guest, parent: inviteCode(me));
      expect(server.isInstalled(guest), isFalse);
      expect(await server.service('friend').join(link), InviteJoin.joined);
      expect(server.isInstalled(guest), isTrue);
    });

    test('чужой текст, чужое и неизвестное приглашение', () async {
      final me = await started();
      server.open(guest, parent: inviteCode(me));
      final friend = server.service('friend');
      final requests = server.requests;
      for (final text in [
        '',
        'привет',
        'https://example.com/i/short',
        '${link}8',
      ]) {
        expect(await friend.join(text), InviteJoin.notFound);
      }
      expect(server.requests, requests);
      expect(await friend.join('/i/Unknown12345'), InviteJoin.notFound);
      // Личную ссылку того, кто начал сам, продолжить нельзя.
      expect(await friend.join('${me.link}'), InviteJoin.taken);
      expect(friend.link, isNull);

      expect(await friend.join(link), InviteJoin.joined);
      expect(await server.service('other').join(link), InviteJoin.taken);
    });
  });
}
