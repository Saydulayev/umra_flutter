import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform;
import 'package:flutter/services.dart';

import '../constants/app_constants.dart';
import '../repositories/preferences_repository.dart';
import '../utils/app_logger.dart';

/// Приглашение, с которым приложение скачали из Google Play.
///
/// Страница приглашения дописывает его в ссылку на магазин, а магазин отдаёт
/// приложению после установки. Ответ остаётся на устройстве: на сервер он
/// уходит, только когда человек сам решит поделиться.
class PlayInvitation {
  static const _channel = MethodChannel('umra/install_referrer');
  static final _invitation = RegExp(r'^invite-([A-Za-z0-9]{12})$');

  final PreferencesRepository _preferences;

  PlayInvitation({PreferencesRepository? preferences})
    : _preferences = preferences ?? PreferencesRepository();

  /// Один раз спрашивает магазин и запоминает ответ. Google Play хранит его
  /// только 90 дней после установки, поэтому спрашивать надо при первом
  /// запуске, а не когда человек решит поделиться.
  Future<void> remember() async {
    if (defaultTargetPlatform != TargetPlatform.android) return;
    if (await _preferences.getString(PrefsKeys.playInvitation) != null) return;
    try {
      final answer = await _channel.invokeMethod<String>('read');
      await _preferences.setString(
        PrefsKeys.playInvitation,
        _invitation.firstMatch(answer ?? '')?.group(1) ?? '',
      );
    } on Exception catch (error) {
      // Магазин занят или его нет: спросим в следующий раз.
      AppLogger.e('Google Play не ответил, кто пригласил', error);
    }
  }

  /// Код приглашения; `null` — человек пришёл сам.
  Future<String?> code() async {
    if (defaultTargetPlatform != TargetPlatform.android) return null;
    // Человек уже нажал «Поделиться»: молчащего магазина долго не ждём.
    await remember().timeout(const Duration(seconds: 3), onTimeout: () {});
    final code = await _preferences.getString(PrefsKeys.playInvitation);
    return code == null || code.isEmpty ? null : code;
  }
}
