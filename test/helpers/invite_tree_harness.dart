import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:umra_flutter/models/invite_tree.dart';
import 'package:umra_flutter/screens/invite_tree_screen.dart';
import 'package:umra_flutter/widgets/invite_tree/tree_painter.dart';
import 'package:umra_flutter/widgets/invite_tree_view.dart';

import 'fake_invite_server.dart';
import 'invite_tree_samples.dart';
import 'screen_harness.dart';

InviteTreePainter treePainter(WidgetTester tester) => tester
    .widgetList<CustomPaint>(
      find.descendant(
        of: find.byType(InviteTreeView),
        matching: find.byType(CustomPaint),
      ),
    )
    .map((paint) => paint.painter)
    .whereType<InviteTreePainter>()
    .single;

/// Большое дерево раскладывается в изоляте: ждём его по-настоящему.
Future<void> settleTree(WidgetTester tester) async {
  // Экран сначала читает запись и только потом показывает дерево.
  for (int i = 0; i < 5; i++) {
    await tester.pump();
  }
  for (int i = 0; i < 100; i++) {
    await tester.pump();
    final view = tester.state<InviteTreeViewState>(find.byType(InviteTreeView));
    if (view.layout?.tree.nodes.length == view.widget.tree.nodes.length) break;
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
  }
  await tester.pumpAndSettle();
}

/// Открывает экран. [people] — кто уже пришёл по личной ссылке; `null` —
/// ссылки ещё нет.
Future<InviteTreeVisits> openInviteTree(
  WidgetTester tester, {
  InviteTree? people,
  FakeInviteServer? server,
  double textScale = 1,
  Locale locale = const Locale('ru'),
  bool settle = true,
}) async {
  final screen = InviteTreeVisits(tester, server: server);
  await screen.start(textScale: textScale, locale: locale);
  if (people != null) await screen.plant(people);
  await screen.open();
  if (settle) await settleTree(tester);
  return screen;
}

/// Экран дерева, который закрывают и открывают снова, не перезапуская
/// приложение: записи на устройстве остаются. Люди приходят через сервер.
class InviteTreeVisits {
  final WidgetTester tester;
  final FakeInviteServer server;
  final _isOpen = ValueNotifier(false);
  final _random = math.Random(7);

  late String _root;

  /// Кто сейчас на сервере.
  InviteTree people = InviteTree.empty;

  InviteTreeVisits(this.tester, {FakeInviteServer? server})
    : server = server ?? FakeInviteServer();

  Future<void> start({
    double textScale = 1,
    Locale locale = const Locale('ru'),
  }) async {
    usePhoneViewport(tester);
    stubNotificationsChannel(tester);
    await pumpScreen(
      tester,
      ValueListenableBuilder(
        valueListenable: _isOpen,
        builder: (context, isOpen, _) => isOpen
            ? InviteTreeScreen(createService: server.service)
            : const SizedBox(),
      ),
      locale: locale,
      textScale: textScale,
    );
  }

  /// Создаёт личную ссылку, по которой пришли [tree].
  Future<void> plant(InviteTree tree) async {
    final service = server.service();
    await service.start();
    _root = inviteCode(service);
    people = tree;
    server.plant(tree, root: _root);
  }

  /// Открывает экран и останавливается в самом начале анимации.
  Future<void> open() async {
    _isOpen.value = true;
    await _frames();
  }

  Future<void> close() async {
    _isOpen.value = false;
    await tester.pump();
  }

  /// Человек вернулся в приложение: экран сразу спрашивает сервер.
  Future<void> refresh() async {
    tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await _frames();
  }

  /// Кто-то открыл ссылку.
  Future<void> openLink() => _come(1, installed: false);

  /// Кто-то скачал приложение: сначала те, кто уже открыл ссылку.
  Future<void> install() async {
    final waiting = people.nodes.where((n) => !n.installed);
    if (waiting.isEmpty) return _come(1, installed: true);
    final id = waiting.last.id;
    people = people.installing(id);
    server.install(FakeInviteServer.personCode(id));
    await refresh();
  }

  /// Сразу [count] человек скачали приложение.
  Future<void> installMany(int count) => _come(count, installed: true);

  Future<void> _come(int count, {required bool installed}) async {
    final before = people.nodes.length;
    final nodes = [...people.nodes];
    // Чаще приглашают те, кто уже поделился.
    final stages = people.stages;
    final sharers = [
      for (final n in nodes)
        if (stages[n.id] == InviteStage.fruit) n,
    ];
    final hosts = [
      for (final n in nodes)
        if (n.installed) n,
    ];
    InviteNode? host() {
      if (hosts.isEmpty || _random.nextDouble() < 0.2) return null;
      final from = sharers.isNotEmpty && _random.nextDouble() < 0.6
          ? sharers
          : hosts;
      return from[_random.nextInt(from.length)];
    }

    for (int i = 0; i < count; i++) {
      final parent = host();
      nodes.add(
        InviteNode(
          id: nodes.length,
          parentId: parent?.id,
          installed: installed,
          depth: (parent?.depth ?? 0) + 1,
        ),
      );
    }
    people = InviteTree(nodes);
    server.plant(people, root: _root, from: before);
    await refresh();
  }

  Future<void> _frames() async {
    for (int i = 0; i < 12; i++) {
      await tester.pump();
    }
  }
}
