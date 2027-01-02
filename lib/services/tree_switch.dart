import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart' show kReleaseMode;

import '../constants/app_constants.dart';
import '../repositories/preferences_repository.dart';
import '../utils/app_logger.dart';
import 'invite_service.dart';

/// Выключатель «Моего дерева»: файл `app.json` на сайте приглашений.
///
/// Прячет дерево у всех сразу, без новой версии приложения: `{"tree": false}`.
/// Ссылки и деревья людей при этом остаются на сервере. Последний ответ
/// хранится на устройстве и действует, пока сайт недоступен или отвечает
/// непонятно: сбой сам по себе дерево не прячет и не возвращает.
class TreeSwitch {
  /// Дерево ещё не выпущено: в сборку для магазина не попадает.
  static const isReleased = !kReleaseMode;

  final Uri address;
  final PreferencesRepository _preferences;
  final Future<String> Function(Uri address) _read;

  TreeSwitch({
    InviteServer? server,
    PreferencesRepository? preferences,
    Future<String> Function(Uri address) read = _download,
  }) : address = (server ?? InviteServer.current).page.resolve('/app.json'),
       _preferences = preferences ?? PreferencesRepository(),
       _read = read;

  /// Последний известный ответ. До первого ответа дерево включено.
  Future<bool> isOn() async =>
      await _preferences.getBool(PrefsKeys.isTreeOn) ?? true;

  /// Спрашивает сайт и запоминает ответ.
  Future<bool> refresh() async {
    try {
      final answer = jsonDecode(await _read(address));
      if (answer case {'tree': final bool isOn}) {
        await _preferences.setBool(PrefsKeys.isTreeOn, isOn);
      }
    } on Exception catch (error) {
      // Нет сети — обычное дело, в отчёты об ошибках это не нужно.
      AppLogger.d('Выключатель дерева не ответил: $error');
    }
    return isOn();
  }

  static Future<String> _download(Uri address) async {
    const patience = Duration(seconds: 8);
    final client = HttpClient()..connectionTimeout = patience;
    try {
      final request = await client.getUrl(address);
      final response = await request.close().timeout(patience);
      if (response.statusCode != HttpStatus.ok) {
        throw HttpException('${response.statusCode}', uri: address);
      }
      return await response.transform(utf8.decoder).join().timeout(patience);
    } finally {
      client.close(force: true);
    }
  }
}
