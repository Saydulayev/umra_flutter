/// Стадия человека на дереве. Назад стадии не идут. Исчезнуть может только
/// почка, см. `InviteService.budLife`.
enum InviteStage {
  /// Открыл ссылку, но установка (пока) не засчитана.
  bud,

  /// Нажал кнопку магазина на странице приглашения. Поставил ли человек
  /// приложение, магазины не сообщают, поэтому дальше в коде «установил»
  /// значит именно это нажатие.
  leaf,

  /// По его ссылке приложение установил кто-то ещё.
  fruit,
}

/// Человек в дереве приглашений. Имён и контактов нет — только связь
/// «кто от кого».
class InviteNode {
  final int id;

  /// Кто пригласил; `null` — пригласил сам пользователь.
  final int? parentId;

  /// `false` — открыл ссылку, но установка (пока) не засчитана.
  final bool installed;

  /// 1 — приглашён пользователем напрямую, 2 и больше — через других.
  final int depth;

  const InviteNode({
    required this.id,
    required this.parentId,
    required this.installed,
    required this.depth,
  });
}

/// Ветвь первого уровня: её начало, скачал ли этот человек приложение и
/// сколько человек пришло через него.
typedef InviteBranch = ({int id, bool installed, int further});

/// Дерево приглашений пользователя.
///
/// В [nodes] родитель всегда стоит раньше своих детей.
class InviteTree {
  final List<InviteNode> nodes;

  const InviteTree(this.nodes);

  static const InviteTree empty = InviteTree([]);

  /// Открыли ссылку, но ещё не установили: столько на дереве почек.
  int get waiting => nodes.where((n) => !n.installed).length;

  /// Установили приложение. Это же число — в заголовке экрана.
  int get installed => nodes.where((n) => n.installed).length;

  /// Поделились дальше, и по их ссылке приложение установили.
  int get shared => stages.values.where((s) => s == InviteStage.fruit).length;

  /// Стадия каждого человека по его id.
  Map<int, InviteStage> get stages {
    final sharers = {
      for (final node in nodes)
        if (node.installed) node.parentId,
    };
    return {
      for (final node in nodes)
        node.id: !node.installed
            ? InviteStage.bud
            : sharers.contains(node.id)
            ? InviteStage.fruit
            : InviteStage.leaf,
    };
  }

  /// Для каждого узла — ветвь первого уровня, на которой он растёт.
  Map<int, int> get branchOf {
    final result = <int, int>{};
    for (final node in nodes) {
      result[node.id] = node.parentId == null
          ? node.id
          : result[node.parentId]!;
    }
    return result;
  }

  /// Сколько человек пришло через ветвь [branchId], не считая её начала.
  int furtherInBranch(int branchId) {
    final branches = branchOf;
    return nodes
        .where((n) => n.installed && n.depth > 1 && branches[n.id] == branchId)
        .length;
  }

  /// Все ветви: самые большие впереди, почки в конце.
  List<InviteBranch> get branches {
    final branches = branchOf;
    final further = <int, int>{};
    for (final node in nodes) {
      if (node.installed && node.depth > 1) {
        further.update(branches[node.id]!, (n) => n + 1, ifAbsent: () => 1);
      }
    }
    int order(InviteBranch a, InviteBranch b) {
      if (a.installed != b.installed) return a.installed ? -1 : 1;
      final size = b.further.compareTo(a.further);
      return size != 0 ? size : a.id.compareTo(b.id);
    }

    return [
      for (final node in nodes)
        if (node.parentId == null)
          (
            id: node.id,
            installed: node.installed,
            further: further[node.id] ?? 0,
          ),
    ]..sort(order);
  }

  /// Первые [count] человек. Родитель всегда стоит раньше детей, поэтому
  /// связи не рвутся.
  InviteTree firstPeople(int count) =>
      nodes.length <= count ? this : InviteTree(nodes.sublist(0, count));

  /// Это же дерево без тех, кого в [other] больше нет.
  InviteTree keeping(InviteTree other) {
    final left = {for (final n in other.nodes) n.id};
    final stayed = nodes.where((n) => left.contains(n.id)).toList();
    return stayed.length == nodes.length ? this : InviteTree(stayed);
  }
}
