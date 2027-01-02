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

  test('сборка для магазина всегда работает с базой в интернете', () {
    InviteServer server({required bool release, String override = ''}) =>
        InviteServer.forBuild(release: release, override: override);
    expect(server(release: true), same(InviteServer.firebase));
    expect(
      server(release: true, override: 'local'),
      same(InviteServer.firebase),
    );
    expect(server(release: false), same(InviteServer.local));
    expect(
      server(release: false, override: 'firebase'),
      same(InviteServer.firebase),
    );
    expect(InviteServer.current, same(InviteServer.local));
  });

  test('адреса сервера в интернете', () {
    final web = InviteServer.firebase;
    for (final url in [
      web.database,
      web.signIn,
      web.refreshToken,
      web.deleteUser,
    ]) {
      expect(url.scheme, 'https');
      expect(url.host, endsWith('.googleapis.com'));
    }
    expect(web.project, isNot(InviteServer.local.project));
    expect('${web.page}', 'https://umraguide.web.app/i/');
  });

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

  group('удаление', () {
    // Пригласивший → я → друг → его человек.
    Future<(InviteService, InviteService, InviteService)> chain() async {
      final inviter = server.service('inviter');
      await inviter.start();
      server.open('Mine12345678', parent: inviteCode(inviter));
      final me = server.service();
      await me.joinByCode('Mine12345678');
      server.open('Friend123456', parent: 'Mine12345678');
      final friend = server.service('friend');
      await friend.joinByCode('Friend123456');
      server.open('next', parent: 'Friend123456');
      await Future.wait([inviter.refresh(), me.refresh(), friend.refresh()]);
      return (inviter, me, friend);
    }

    test('обо мне ничего не остаётся, чужие деревья растут дальше', () async {
      final (inviter, me, friend) = await chain();
      expect(server.remembers('user2'), isTrue);
      await me.erase();

      expect(me.link, isNull);
      expect(server.has('Mine12345678'), isFalse);
      expect(server.remembers('user2'), isFalse);
      expect(server.deletedUsers, {'user2'});
      expect(await server.service().saved(), isNull);

      server.open('later', parent: 'Friend123456');
      expect(_people(await friend.refresh()), hasLength(2));
      expect(_people(await inviter.refresh()), [
        (0, null, true, 1),
        (1, 0, true, 2),
        (2, 1, false, 3),
        (3, 1, false, 3),
      ]);

      // Можно начать заново, с другой ссылкой.
      await me.start();
      expect(inviteCode(me), isNot('Mine12345678'));
      expect((await me.refresh()).nodes, isEmpty);
    });

    test('если связь прервалась, второй раз удаляет остальное', () async {
      for (int step = 1; step <= 6; step++) {
        SharedPreferences.setMockInitialValues({});
        PreferencesRepository().resetCacheForTesting();
        server = FakeInviteServer();
        final (_, me, _) = await chain();
        server.failsAt = server.requests + step;
        await expectLater(me.erase(), throwsException, reason: 'шаг $step');
        expect(me.link, isNotNull, reason: 'шаг $step');

        // Приложение за это время могли закрыть.
        final again = server.service();
        await again.erase();
        expect(again.link, isNull, reason: 'шаг $step');
        expect(server.has('Mine12345678'), isFalse, reason: 'шаг $step');
        expect(server.remembers('user2'), isFalse, reason: 'шаг $step');
        expect(server.deletedUsers, {'user2'}, reason: 'шаг $step');
      }
    });

    test('вход уже удалён, а ответ не дошёл', () async {
      final (_, me, _) = await chain();
      await me.erase();
      final account = server.service('copy');
      await account.start();
      await server.service('copy').erase();
      // Вход и запись удалены, но на устройстве они ещё есть.
      await account.erase();
      expect(account.link, isNull);
    });

    test('удалять нечего — ничего не отправляем', () async {
      await server.service().erase();
      expect(server.requests, 0);
    });

    test('кого больше никто не увидит, исчезает сразу', () async {
      final (_, me, _) = await chain();
      final only = server.service('only');
      await only.start();
      server
        ..open('onlyMine', parent: inviteCode(only))
        ..open('installed', parent: inviteCode(only))
        ..install('installed')
        ..open('Sharing12345', parent: inviteCode(only))
        ..open('shared', parent: inviteCode(me))
        ..install('shared');
      final sharing = server.service('sharing');
      await sharing.joinByCode('Sharing12345');
      await only.erase();
      await me.erase();
      expect(server.has('onlyMine'), isFalse);
      expect(server.has('installed'), isFalse);
      expect(server.has('Sharing12345'), isTrue, reason: 'делится сам');
      expect(server.has('shared'), isTrue, reason: 'его видит пригласивший');
    });
  });

  group('почка живёт тридцать дней', () {
    late InviteService service;

    setUp(() async {
      service = await started();
      final me = inviteCode(service);
      server
        ..open('old', parent: me)
        ..open('leaf', parent: me)
        ..install('leaf')
        ..wait(const Duration(days: 20))
        ..open('young', parent: me);
      await service.refresh();
    });

    test('и исчезает с дерева, остальные остаются на местах', () async {
      server.wait(const Duration(days: 9));
      expect((await service.saved())!.nodes, hasLength(3));
      server.wait(const Duration(days: 1, hours: 2));
      final left = [(1, null, true, 1), (2, null, false, 1)];
      expect(_people(await server.service().saved()), left, reason: 'без сети');
      expect(_people(await service.refresh()), left);

      // Сервер ещё помнит её, но на дерево она не возвращается, а новый
      // человек не занимает чужое место.
      expect(server.has('old'), isTrue);
      await service.refresh();
      server.open('new', parent: inviteCode(service));
      expect(_people(await service.refresh()), [...left, (3, null, false, 1)]);
      expect(_people(await server.service().saved()), hasLength(3));
    });

    test('и стирается с сервера, даже если дерево не открывают', () async {
      server.wait(const Duration(days: 10, hours: 2));
      await server.service().erasePastBuds();
      expect(server.has('old'), isFalse);
      expect(server.has('leaf'), isTrue);
      expect(server.has('young'), isTrue);

      // Не чаще раза в сутки.
      final requests = server.requests;
      await server.service().erasePastBuds();
      expect(server.requests, requests);
      server.wait(const Duration(days: 20));
      await server.service().erasePastBuds();
      expect(server.has('young'), isFalse);
      expect(server.has('leaf'), isTrue);
    });

    test('но вернувшийся человек остаётся', () async {
      server
        ..wait(const Duration(days: 10, hours: 2))
        ..install('old');
      expect((await service.refresh()).installed, 2);
      await service.erasePastBuds();
      expect(server.has('old'), isTrue);
    });

    test('без связи ждёт следующего раза', () async {
      server
        ..wait(const Duration(days: 31))
        ..isDown = true;
      await expectLater(server.service().erasePastBuds(), throwsException);
      server.isDown = false;
      await server.service().erasePastBuds();
      expect(server.has('old'), isFalse);
    });

    test('без своего дерева приложение ничего не отправляет', () async {
      await service.erase();
      final requests = server.requests;
      await server.service().erasePastBuds();
      expect(server.requests, requests);
    });
  });
}
