import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show kReleaseMode;

import '../constants/app_constants.dart';
import '../firebase_options.dart';
import '../models/invite_tree.dart';
import '../repositories/preferences_repository.dart';
import '../utils/app_logger.dart';

/// Где живут ссылки и база приглашений.
class InviteServer {
  final String project;
  final Uri database;
  final Uri signIn;
  final Uri refreshToken;
  final Uri deleteUser;
  final String apiKey;
  final Uri page;

  const InviteServer({
    required this.project,
    required this.database,
    required this.signIn,
    required this.refreshToken,
    required this.deleteUser,
    required this.apiKey,
    required this.page,
  });

  /// Пробная база на компьютере разработчика, см. invite_server/start.sh.
  /// Симулятор iPhone видит её по этому же адресу, настоящий телефон — нет.
  static final InviteServer local = InviteServer(
    project: 'demo-umra',
    database: Uri.parse('http://127.0.0.1:8080/v1/'),
    signIn: Uri.parse(
      'http://127.0.0.1:9099/identitytoolkit.googleapis.com/v1/accounts:signUp',
    ),
    refreshToken: Uri.parse(
      'http://127.0.0.1:9099/securetoken.googleapis.com/v1/token',
    ),
    deleteUser: Uri.parse(
      'http://127.0.0.1:9099/identitytoolkit.googleapis.com/v1/accounts:delete',
    ),
    apiKey: 'local',
    page: Uri.parse('http://localhost:5002/i/'),
  );

  /// Страница и база в интернете, см. invite_server/publish.sh.
  static final InviteServer firebase = () {
    final options = DefaultFirebaseOptions.currentPlatform;
    const accounts = 'https://identitytoolkit.googleapis.com/v1/accounts';
    return InviteServer(
      project: options.projectId,
      database: Uri.parse('https://firestore.googleapis.com/v1/'),
      signIn: Uri.parse('$accounts:signUp'),
      refreshToken: Uri.parse('https://securetoken.googleapis.com/v1/token'),
      deleteUser: Uri.parse('$accounts:delete'),
      apiKey: options.apiKey,
      page: Uri.parse('https://umraguide.web.app/i/'),
    );
  }();

  /// Сервер этой сборки, см. [forBuild].
  static InviteServer get current => forBuild(
    release: kReleaseMode,
    override: const String.fromEnvironment('INVITE_SERVER'),
  );

  /// Сборка для магазина всегда работает с базой в интернете. Остальные — с
  /// пробной базой на компьютере, если не собраны с
  /// `--dart-define=INVITE_SERVER=firebase`.
  static InviteServer forBuild({
    required bool release,
    required String override,
  }) => release || override == 'firebase' ? firebase : local;
}

/// Сервер ответил отказом.
class InviteServerException implements Exception {
  final int status;
  final String body;

  const InviteServerException(this.status, this.body);

  @override
  String toString() => 'InviteServerException($status): $body';
}

/// Чем закончилась попытка продолжить ветвь друга.
enum InviteJoin {
  joined,

  /// В тексте нет приглашения, или сервер его не знает.
  notFound,

  /// По этому приглашению уже делится другой человек.
  taken,
}

/// Отправляет [body] и возвращает разобранный ответ. В тестах подменяется.
typedef InviteTransport =
    Future<Object?> Function(Uri url, Object body, {String? token});

/// Личная ссылка пользователя и люди, которые по ней пришли.
///
/// Имён и контактов нет: сервер знает только случайные коды и даты. Пока
/// человек сам не решил поделиться, приложение ничего не отправляет. Всё
/// полученное хранится на устройстве, поэтому дерево видно и без сети, а
/// загружаются только изменения.
class InviteService {
  final InviteServer server;
  final PreferencesRepository _preferences;
  final String _key;
  final InviteTransport _send;
  final DateTime Function() _now;

  /// Столько живёт почка: кто за это время не скачал приложение, тот исчезает
  /// с дерева, а его запись — с сервера. Срок тот же, что в правилах базы и на
  /// странице приглашения.
  static const budLife = Duration(days: 30);

  InviteService({
    required this.server,
    PreferencesRepository? preferences,
    String key = PrefsKeys.inviteAccount,
    InviteTransport? transport,
    DateTime Function() now = DateTime.now,
  }) : _preferences = preferences ?? PreferencesRepository(),
       _key = key,
       _send = transport ?? _post,
       _now = now;

  _Account? _account;
  String? _token;
  DateTime? _tokenExpires;

  /// Личная ссылка; `null`, пока человек ни разу не делился.
  Uri? get link {
    final account = _account;
    return account == null ? null : server.page.resolve(account.code);
  }

  /// Страница приложения без личного кода: никого не считает.
  Uri get plainLink => server.page;

  /// Дерево, каким оно было в прошлый раз. Сеть не нужна.
  Future<InviteTree?> saved() async {
    await _restore();
    return _account?.treeSince(_budsSince);
  }

  /// Почки, которые появились раньше, уже исчезли.
  DateTime get _budsSince => _now().subtract(budLife);

  /// Загружает новых людей и новые установки.
  Future<InviteTree> refresh() async {
    await _restore();
    final account = _account;
    if (account == null) return InviteTree.empty;
    try {
      await _renewToken(account);
    } on InviteServerException catch (error) {
      // Сервер больше не знает этого входа (пробную базу очистили): дерево
      // начинается заново. Другие отказы его не трогают.
      if (!_isForgotten(error)) rethrow;
      await forget();
      return InviteTree.empty;
    }
    final since = account.since;
    final response = await _send(_documents(':runQuery'), {
      'structuredQuery': {
        'from': [
          {'collectionId': _collection},
        ],
        'where': {
          'compositeFilter': {
            'op': 'AND',
            'filters': [
              _filter('viewers', 'ARRAY_CONTAINS', {
                'stringValue': account.uid,
              }),
              if (since != null)
                _filter('changedAt', 'GREATER_THAN_OR_EQUAL', {
                  // С запасом: записи могли появиться не по порядку.
                  'timestampValue': since
                      .subtract(const Duration(seconds: 5))
                      .toIso8601String(),
                }),
            ],
          },
        },
        'orderBy': [
          {
            'field': {'fieldPath': 'changedAt'},
            'direction': 'ASCENDING',
          },
        ],
      },
    }, token: _token);
    final changes = [
      for (final row in response! as List<Object?>)
        if ((row! as Map<String, Object?>)['document']
            case final Map<String, Object?> document)
          _Person.fromDocument(document),
    ];
    // Пока ждали ответа, дерево удалили.
    if (!identical(_account, account)) return InviteTree.empty;
    final budsSince = _budsSince;
    final isForgotten = account.forgetBuds(budsSince);
    final isMerged = account.merge([
      for (final person in changes)
        if (!person.isPast(budsSince)) person,
    ]);
    if (isForgotten || isMerged) await _save();
    return account.treeSince(budsSince);
  }

  static bool _isForgotten(InviteServerException error) =>
      error.body.contains('INVALID_REFRESH_TOKEN') ||
      error.body.contains('USER_NOT_FOUND');

  // ─── Вход и личная ссылка ─────────────────────────────────────────────────

  Future<void> _renewToken(_Account account) async {
    final expires = _tokenExpires;
    if (expires != null && _now().isBefore(expires)) return;
    final response =
        await _send(_keyed(server.refreshToken), {
              'grant_type': 'refresh_token',
              'refresh_token': account.refreshToken,
            })
            as Map<String, Object?>;
    _keepToken(response['id_token']! as String);
  }

  /// Личная ссылка для того, кто пришёл сам: своё дерево с самого начала.
  Future<void> start() async {
    await _restore();
    if (_account != null) return;
    final code = _newCode();
    await _claim(
      code,
      (uid) => {
        'update': {
          'name': _name(code),
          'fields': {
            'parent': {'nullValue': null},
            'viewers': {
              'arrayValue': {'values': <Object>[]},
            },
            'owner': {'stringValue': uid},
          },
        },
        'updateTransforms': _serverTime([
          'openedAt',
          'installedAt',
          'changedAt',
        ]),
        'currentDocument': {'exists': false},
      },
    );
  }

  /// Личная ссылка для того, кого пригласили: его люди продолжат ветвь друга.
  /// [invitation] — текст, который скопировала страница приглашения.
  Future<InviteJoin> join(String invitation) async {
    final code = _invitation.firstMatch(invitation)?.group(1);
    return code == null ? InviteJoin.notFound : joinByCode(code);
  }

  /// То же для приглашения, которое передал Google Play.
  Future<InviteJoin> joinByCode(String code) async {
    await _restore();
    assert(_account == null, 'Личная ссылка уже есть');
    final rows =
        await _send(_documents(':batchGet'), {
              'documents': [_name(code)],
            })
            as List<Object?>;
    final found = (rows.first! as Map<String, Object?>)['found'];
    if (found == null) return InviteJoin.notFound;
    final fields =
        (found as Map<String, Object?>)['fields']! as Map<String, Object?>;
    bool has(String field, String type) =>
        (fields[field]! as Map<String, Object?>)[type] != null;
    if (has('owner', 'stringValue')) return InviteJoin.taken;
    if (!has('parent', 'stringValue')) return InviteJoin.notFound;

    await _claim(
      code,
      (uid) => {
        'update': {
          'name': _name(code),
          'fields': {
            'owner': {'stringValue': uid},
          },
        },
        'updateMask': {
          'fieldPaths': ['owner'],
        },
        'updateTransforms': _serverTime([
          // Приложение уже стоит, даже если кнопку магазина не отметили.
          if (!has('installedAt', 'timestampValue')) 'installedAt',
          'changedAt',
        ]),
        'currentDocument': {'exists': true},
      },
    );
    return InviteJoin.joined;
  }

  static final _invitation = RegExp(r'/i/([A-Za-z0-9]{12})(?![A-Za-z0-9])');

  /// Анонимный вход и запись [code], на которую будет вести личная ссылка.
  Future<void> _claim(
    String code,
    Map<String, Object?> Function(String uid) write,
  ) async {
    final user =
        await _send(_keyed(server.signIn), {'returnSecureToken': true})
            as Map<String, Object?>;
    final uid = user['localId']! as String;
    final token = user['idToken']! as String;
    await _send(_documents(':commit'), {
      'writes': [write(uid)],
    }, token: token);
    _keepToken(token);
    _account = _Account(
      code: code,
      uid: uid,
      refreshToken: user['refreshToken']! as String,
    );
    await _save();
  }

  /// Удаляет своё дерево: запись со ссылкой, свой вход из записей всех, кого
  /// человек привёл, сам вход и память устройства. Записи других людей
  /// остаются, их деревья растут дальше. Кто только открыл ссылку и больше ни
  /// на чьём дереве не растёт, исчезает сразу: потом стереть его было бы некому.
  ///
  /// Если связь прервалась, можно вызвать ещё раз: удалится остальное.
  Future<void> erase() async {
    await _restore();
    final account = _account;
    if (account == null) return;
    final rows =
        await _send(_documents(':batchGet'), {
              'documents': [_name(account.code)],
            })
            as List<Object?>;
    final isOnServer = (rows.first! as Map<String, Object?>)['found'] != null;
    try {
      await _renewToken(account);
    } on InviteServerException catch (error) {
      if (isOnServer || !_isForgotten(error)) rethrow;
      // Вход уже удалили, когда связь прервалась в прошлый раз.
      return forget();
    }
    // Сначала ссылка: после этого по ней никто новый не появится.
    if (isOnServer) {
      await _commit([
        {'delete': _name(account.code)},
        {'delete': '$_root/$_limits/${account.code}'},
      ]);
    }
    while (true) {
      final people = await _peopleSeenBy(account.uid);
      if (people.isEmpty) break;
      await _commit([
        for (final (:name, :isOnlyMine) in people)
          if (isOnlyMine)
            {'delete': name}
          else
            {
              'update': {'name': name},
              'updateMask': {'fieldPaths': <String>[]},
              'updateTransforms': [
                {
                  'fieldPath': 'viewers',
                  'removeAllFromArray': {
                    'values': [
                      {'stringValue': account.uid},
                    ],
                  },
                },
              ],
              'currentDocument': {'exists': true},
            },
      ]);
    }
    await _send(_keyed(server.deleteUser), {'idToken': _token});
    await forget();
  }

  /// Записи людей, на которых отмечен вход [uid]; не больше, чем база меняет
  /// за один раз.
  Future<List<({String name, bool isOnlyMine})>> _peopleSeenBy(
    String uid,
  ) async {
    final rows = await _send(_documents(':runQuery'), {
      'structuredQuery': {
        'select': {
          'fields': [
            {'fieldPath': 'viewers'},
            {'fieldPath': 'installedAt'},
          ],
        },
        'from': [
          {'collectionId': _collection},
        ],
        'where': _filter('viewers', 'ARRAY_CONTAINS', {'stringValue': uid}),
        'limit': _batch,
      },
    }, token: _token);
    return [
      for (final row in rows! as List<Object?>)
        if (row case {
          'document': {
            'name': final String name,
            'fields': {
              'viewers': {
                'arrayValue': {'values': final List<Object?> viewers},
              },
              'installedAt': final Map<String, Object?> installedAt,
            },
          },
        })
          (
            name: name,
            isOnlyMine:
                viewers.length == 1 && installedAt['timestampValue'] == null,
          ),
    ];
  }

  // ─── Почки, которым вышел срок ────────────────────────────────────────────

  /// Стирает с сервера тех, кто открыл ссылку и за [budLife] так и не скачал
  /// приложение: сами они этого сделать не могут. Спрашивает сервер не чаще
  /// раза в сутки и только у того, у кого есть дерево.
  ///
  /// С устройства такие люди исчезают в [refresh]. Здесь запись о дереве не
  /// меняется, поэтому вызывать можно и тогда, когда открыт его экран.
  Future<void> erasePastBuds() async {
    await _restore();
    final account = _account;
    if (account == null) return;
    final last = DateTime.tryParse(
      await _preferences.getString(_erasedKey) ?? '',
    );
    final now = _now();
    if (last != null &&
        !now.isBefore(last) &&
        now.difference(last) < const Duration(days: 1)) {
      return;
    }
    await _renewToken(account);
    while (true) {
      final rows = await _send(_documents(':runQuery'), {
        'structuredQuery': {
          'select': {
            'fields': [
              {'fieldPath': '__name__'},
            ],
          },
          'from': [
            {'collectionId': _collection},
          ],
          'where': {
            'compositeFilter': {
              'op': 'AND',
              'filters': [
                _filter('viewers', 'ARRAY_CONTAINS', {
                  'stringValue': account.uid,
                }),
                {
                  'unaryFilter': {
                    'field': {'fieldPath': 'installedAt'},
                    'op': 'IS_NULL',
                  },
                },
                _filter('openedAt', 'LESS_THAN', {
                  // С запасом: часы телефона могут спешить, а сервер сверяет
                  // срок по своим.
                  'timestampValue': _budsSince
                      .subtract(const Duration(hours: 1))
                      .toUtc()
                      .toIso8601String(),
                }),
              ],
            },
          },
          'limit': _batch,
        },
      }, token: _token);
      final names = [
        for (final row in rows! as List<Object?>)
          if (row case {'document': {'name': final String name}}) name,
      ];
      if (names.isNotEmpty) {
        await _commit([
          for (final name in names) {'delete': name},
        ]);
      }
      if (names.length < _batch) break;
    }
    // Пока ждали ответа, дерево могли удалить.
    if (await _preferences.getString(_key) == null) return;
    await _preferences.setString(_erasedKey, now.toIso8601String());
  }

  String get _erasedKey => '$_key.erasedBudsAt';

  Future<void> _commit(List<Object> writes) =>
      _send(_documents(':commit'), {'writes': writes}, token: _token);

  /// Забывает личную ссылку на этом устройстве. На сервере ничего не меняет.
  Future<void> forget() async {
    _account = null;
    _token = null;
    _tokenExpires = null;
    await _preferences.remove(_key);
    await _preferences.remove(_erasedKey);
  }

  void _keepToken(String token) {
    _token = token;
    // Пропуск действует час; обновляем заранее.
    _tokenExpires = _now().add(const Duration(minutes: 50));
  }

  static String _newCode() {
    // Без похожих знаков: 0 и O, 1, l и I.
    const letters = 'ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz23456789';
    final random = math.Random.secure();
    return String.fromCharCodes([
      for (int i = 0; i < 12; i++)
        letters.codeUnitAt(random.nextInt(letters.length)),
    ]);
  }

  // ─── Память устройства ────────────────────────────────────────────────────

  Future<void> _restore() async {
    if (_account != null) return;
    final saved = await _preferences.getString(_key);
    if (saved == null) return;
    try {
      _account = _Account.fromJson(jsonDecode(saved) as Map<String, Object?>);
    } on Object catch (error) {
      AppLogger.e('Запись о личной ссылке не прочиталась', error);
    }
  }

  Future<void> _save() =>
      _preferences.setString(_key, jsonEncode(_account!.toJson()));

  // ─── Запросы ──────────────────────────────────────────────────────────────

  static const _collection = 'invites';
  static const _limits = 'limits';

  /// Сколько записей меняем за один раз; база принимает до пятисот.
  static const _batch = 300;

  String get _root =>
      'projects/${server.project}/databases/(default)/documents';

  String _name(String code) => '$_root/$_collection/$code';

  Uri _documents(String action) => server.database.resolve('$_root$action');

  static List<Object> _serverTime(List<String> fields) => [
    for (final field in fields)
      {'fieldPath': field, 'setToServerValue': 'REQUEST_TIME'},
  ];

  Uri _keyed(Uri url) => url.replace(queryParameters: {'key': server.apiKey});

  static Map<String, Object> _filter(String field, String op, Object value) => {
    'fieldFilter': {
      'field': {'fieldPath': field},
      'op': op,
      'value': value,
    },
  };

  static Future<Object?> _post(Uri url, Object body, {String? token}) async {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 8);
    try {
      final request = await client.postUrl(url);
      request.headers.contentType = ContentType.json;
      if (token != null) {
        request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
      }
      request.write(jsonEncode(body));
      final response = await request.close().timeout(
        const Duration(seconds: 8),
      );
      final text = await response.transform(utf8.decoder).join();
      if (response.statusCode != HttpStatus.ok) {
        throw InviteServerException(response.statusCode, text);
      }
      return jsonDecode(text);
    } finally {
      client.close(force: true);
    }
  }
}

/// Человек, каким его знает сервер.
class _Person {
  final String code;
  final String parent;
  final DateTime openedAt;
  final bool installed;
  final DateTime changedAt;

  const _Person({
    required this.code,
    required this.parent,
    required this.openedAt,
    required this.installed,
    required this.changedAt,
  });

  factory _Person.fromDocument(Map<String, Object?> document) {
    final fields = document['fields']! as Map<String, Object?>;
    Object? value(String field, String type) =>
        (fields[field]! as Map<String, Object?>)[type];
    return _Person(
      code: (document['name']! as String).split('/').last,
      parent: value('parent', 'stringValue')! as String,
      openedAt: DateTime.parse(value('openedAt', 'timestampValue')! as String),
      installed: value('installedAt', 'timestampValue') != null,
      changedAt: DateTime.parse(
        value('changedAt', 'timestampValue')! as String,
      ),
    );
  }

  factory _Person.fromJson(List<Object?> json) => _Person(
    code: json[0]! as String,
    parent: json[1]! as String,
    openedAt: DateTime.parse(json[2]! as String),
    installed: json[3]! as bool,
    changedAt: DateTime.parse(json[4]! as String),
  );

  /// Только открыл ссылку, и было это раньше [since].
  bool isPast(DateTime since) => !installed && openedAt.isBefore(since);

  List<Object> toJson() => [
    code,
    parent,
    openedAt.toIso8601String(),
    installed,
    changedAt.toIso8601String(),
  ];
}

class _Account {
  final String code;
  final String uid;
  final String refreshToken;

  /// В порядке появления на этом устройстве: место в списке — это id человека
  /// на дереве, поэтому оно не должно меняться. От исчезнувшей почки остаётся
  /// пустое место.
  final List<_Person?> _people;

  _Account({
    required this.code,
    required this.uid,
    required this.refreshToken,
    List<_Person?>? people,
  }) : _people = people ?? [];

  /// Когда произошло последнее известное изменение.
  DateTime? get since => _people.nonNulls
      .map((p) => p.changedAt)
      .fold(null, (a, b) => a != null && a.isAfter(b) ? a : b);

  /// Забывает почки, которые появились раньше [since]; `false` — таких нет.
  bool forgetBuds(DateTime since) {
    bool isChanged = false;
    for (final (index, person) in _people.indexed) {
      if (person == null || !person.isPast(since)) continue;
      _people[index] = null;
      isChanged = true;
    }
    return isChanged;
  }

  /// Запоминает [changes]; `false` — нового в них нет.
  bool merge(List<_Person> changes) {
    final places = {
      for (final (index, person) in _people.indexed)
        if (person != null) person.code: index,
    };
    bool isChanged = false;
    final added = <_Person>[];
    for (final person in changes) {
      final place = places[person.code];
      if (place == null) {
        added.add(person);
      } else if (person.changedAt.isAfter(_people[place]!.changedAt)) {
        _people[place] = person;
        isChanged = true;
      }
    }
    // Пригласивший открыл свою ссылку раньше, чем те, кого он привёл.
    added.sort((a, b) => a.openedAt.compareTo(b.openedAt));
    _people.addAll(added);
    return isChanged || added.isNotEmpty;
  }

  /// Дерево без почек, которые появились раньше [since].
  InviteTree treeSince(DateTime since) {
    final nodes = <String, InviteNode>{};
    for (final (index, person) in _people.indexed) {
      if (person == null || person.isPast(since)) continue;
      final parent = nodes[person.parent];
      nodes[person.code] = InviteNode(
        id: index,
        parentId: parent?.id,
        installed: person.installed,
        depth: (parent?.depth ?? 0) + 1,
      );
    }
    return InviteTree(nodes.values.toList());
  }

  factory _Account.fromJson(Map<String, Object?> json) => _Account(
    code: json['code']! as String,
    uid: json['uid']! as String,
    refreshToken: json['refreshToken']! as String,
    people: [
      for (final person in json['people']! as List<Object?>)
        person == null ? null : _Person.fromJson(person as List<Object?>),
    ],
  );

  Map<String, Object?> toJson() => {
    'code': code,
    'uid': uid,
    'refreshToken': refreshToken,
    'people': [for (final person in _people) person?.toJson()],
  };
}
