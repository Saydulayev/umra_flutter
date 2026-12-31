import 'package:umra_flutter/services/invite_service.dart';

/// База приглашений в памяти: отвечает так же, как настоящая.
class FakeInviteServer {
  static const uid = 'me';

  final Map<String, Map<String, Object?>> _people = {};
  DateTime _now = DateTime.utc(2026, 12, 31, 10);

  bool isDown = false;
  bool knowsUser = true;
  int requests = 0;
  int starts = 0;

  /// С какого времени в последний раз просили изменения.
  String? since;

  InviteService service() =>
      InviteService(server: InviteServer.local, transport: _answer);

  String _tick() {
    _now = _now.add(const Duration(minutes: 1));
    return _now.toIso8601String();
  }

  void open(String code, {String parent = 'root'}) {
    final time = _tick();
    _people[code] = {
      'parent': {'stringValue': parent},
      'openedAt': {'timestampValue': time},
      'installedAt': {'nullValue': null},
      'changedAt': {'timestampValue': time},
    };
  }

  void install(String code) {
    final time = _tick();
    _people[code]!['installedAt'] = {'timestampValue': time};
    _people[code]!['changedAt'] = {'timestampValue': time};
  }

  String _changedAt(Map<String, Object?> person) =>
      (person['changedAt']! as Map)['timestampValue']! as String;

  Future<Object?> _answer(Uri url, Object body, {String? token}) async {
    requests++;
    if (isDown) throw const InviteServerException(503, '');
    final json = body as Map<String, Object?>;
    switch (url.path.split(RegExp('[:/]')).last) {
      case 'signUp':
        starts++;
        knowsUser = true;
        return {'localId': uid, 'idToken': 'token', 'refreshToken': 'refresh'};
      case 'token':
        if (!knowsUser) {
          throw const InviteServerException(400, 'INVALID_REFRESH_TOKEN');
        }
        return {'id_token': 'token'};
      case 'commit':
        return <String, Object?>{};
      case 'runQuery':
        final where = (json['structuredQuery']! as Map)['where'] as Map;
        final filters = (where['compositeFilter'] as Map)['filters'] as List;
        since = filters.length < 2
            ? null
            : (((filters[1] as Map)['fieldFilter'] as Map)['value']
                      as Map)['timestampValue']
                  as String;
        final from = since;
        final found =
            _people.entries
                .where(
                  (p) =>
                      from == null || _changedAt(p.value).compareTo(from) >= 0,
                )
                .toList()
              ..sort(
                (a, b) => _changedAt(a.value).compareTo(_changedAt(b.value)),
              );
        return [
          for (final person in found)
            {
              'document': {
                'name': 'documents/invites/${person.key}',
                'fields': person.value,
              },
            },
          // Пустой ответ базы — строка без записи.
          if (found.isEmpty) {'readTime': ''},
        ];
    }
    throw StateError('Неизвестный запрос: $url');
  }
}
