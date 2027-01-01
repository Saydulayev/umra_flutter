import 'dart:math' as math;

import 'package:umra_flutter/models/invite_tree.dart';

final demo3 = demoTree(direct: 2, further: 1, buds: 2);
final demo30 = demoTree(direct: 8, further: 22, buds: 1, furtherBuds: 3);
final demo300 = demoTree(direct: 18, further: 282, buds: 9, furtherBuds: 26);
final demo100k = demoTree(
  direct: 40,
  further: 99960,
  buds: 10,
  furtherBuds: 6190,
);

extension GrowingInviteTree on InviteTree {
  /// Дерево, на котором появился ещё один человек.
  InviteTree adding({required int? parentId, required bool installed}) {
    final parent = parentId == null
        ? null
        : nodes.firstWhere((n) => n.id == parentId);
    final lastId = nodes.fold(-1, (id, n) => math.max(id, n.id));
    return InviteTree([
      ...nodes,
      InviteNode(
        id: lastId + 1,
        parentId: parentId,
        installed: installed,
        depth: (parent?.depth ?? 0) + 1,
      ),
    ]);
  }

  /// Дерево, на котором человек [id] установил приложение.
  InviteTree installing(int id) => InviteTree([
    for (final n in nodes)
      n.id != id
          ? n
          : InviteNode(
              id: n.id,
              parentId: n.parentId,
              installed: true,
              depth: n.depth,
            ),
  ]);
}

/// Дерево заданной величины, одинаковое при каждом запуске.
InviteTree demoTree({
  required int direct,
  required int further,
  required int buds,
  int furtherBuds = 0,
}) {
  assert(direct > 0 || further + furtherBuds == 0);
  final random = math.Random(7);
  final nodes = <InviteNode>[];

  for (int i = 0; i < direct + buds; i++) {
    nodes.add(
      InviteNode(id: i, parentId: null, installed: i < direct, depth: 1),
    );
  }

  // Кто уже пригласил кого-то, приглашает и дальше чаще остальных:
  // ветви получаются разной густоты, как в жизни.
  final candidates = List<int>.generate(direct, (i) => i);
  for (int i = 0; i < further + furtherBuds; i++) {
    final parent = nodes[candidates[random.nextInt(candidates.length)]];
    final node = InviteNode(
      id: nodes.length,
      parentId: parent.id,
      installed: i < further,
      depth: parent.depth + 1,
    );
    nodes.add(node);
    if (!node.installed) continue;
    candidates.add(parent.id);
    if (node.depth < 5) candidates.add(node.id);
  }
  return InviteTree(nodes);
}
