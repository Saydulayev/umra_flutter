import 'package:umra_flutter/constants/app_constants.dart';
import 'package:umra_flutter/services/invite_service.dart';

/// База приглашений в памяти: отвечает так же, как настоящая.
class FakeInviteServer {
  final Map<String, Map<String, Object?>> _people = {};
  DateTime _now = DateTime.utc(2026, 12, 31, 10);

  bool isDown = false;
  bool knowsUser = true;
  int requests = 0;
  int users = 0;

  /// С какого времени в последний раз просили изменения.
  String? since;

  InviteService service([String key = PrefsKeys.inviteAccount]) =>
      InviteService(server: InviteServer.local, key: key, transport: _answer);

  String _tick() {
    _now = _now.add(const Duration(minutes: 1));
    return _now.toIso8601String();
  }

  static List<Object?> _viewers(Map<String, Object?> person) =>
      ((person['viewers']! as Map)['arrayValue'] as Map)['values']
          as List<Object?>;

  bool isInstalled(String code) =>
      (_people[code]!['installedAt']! as Map)['timestampValue'] != null;

  /// Ссылку [parent] открыл человек [code].
  void open(String code, {required String parent}) {
    final time = _tick();
    final inviter = _people[parent]!;
    _people[code] = {
      'parent': {'stringValue': parent},
      'viewers': {
        'arrayValue': {
          'values': [..._viewers(inviter), inviter['owner']],
        },
      },
      'owner': {'nullValue': null},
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
        final uid = 'user${++users}';
        knowsUser = true;
        return {'localId': uid, 'idToken': uid, 'refreshToken': uid};
      case 'token':
        if (!knowsUser) {
          throw const InviteServerException(400, 'INVALID_REFRESH_TOKEN');
        }
        return {'id_token': json['refresh_token']};
      case 'commit':
        final write = (json['writes']! as List).single as Map;
        final update = write['update'] as Map;
        final code = (update['name'] as String).split('/').last;
        final time = _tick();
        (_people[code] ??= {})
          ..addAll((update['fields'] as Map).cast())
          ..addAll({
            for (final change in write['updateTransforms'] as List)
              (change as Map)['fieldPath'] as String: {'timestampValue': time},
          });
        return <String, Object?>{};
      case 'batchGet':
        final name = (json['documents']! as List).single as String;
        final fields = _people[name.split('/').last];
        return [
          fields == null
              ? {'missing': name}
              : {
                  'found': {'name': name, 'fields': fields},
                },
        ];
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
                      _viewers(
                        p.value,
                      ).any((v) => (v! as Map)['stringValue'] == token) &&
                      (from == null ||
                          _changedAt(p.value).compareTo(from) >= 0),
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

/// Код личной ссылки.
String inviteCode(InviteService service) => service.link!.pathSegments.last;
