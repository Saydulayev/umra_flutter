import 'package:flutter/foundation.dart';
import '../repositories/preferences_repository.dart';
import '../constants/app_constants.dart';
import '../services/notification_service.dart';
import '../services/prayer_time_service.dart';
import '../utils/app_logger.dart';

class NotificationPreferencesProvider extends ChangeNotifier {
  bool _atTimeEnabled = false;
  bool _beforeEnabled = false;
  bool _sunriseEnabled = true;
  bool _isLoaded = false;
  bool _isAllowed = true;

  bool get atTimeEnabled => _atTimeEnabled;
  bool get beforeEnabled => _beforeEnabled;
  bool get sunriseEnabled => _sunriseEnabled;

  /// true после загрузки сохранённых флагов. До этого нельзя перепланировать —
  /// иначе флаги ещё false и scheduleAll сотрёт реально включённые уведомления.
  bool get isLoaded => _isLoaded;

  /// Завершается, когда сохранённые флаги загружены.
  late final Future<void> loaded;

  /// Разрешает ли телефон показывать уведомления.
  bool get isAllowed => _isAllowed;

  /// Напоминания включены, но телефон их не показывает.
  bool get isBlocked => (_atTimeEnabled || _beforeEnabled) && !_isAllowed;

  final _repo = PreferencesRepository();

  /// Планирования идут по одному. Системный запрос разрешения возвращает
  /// приложение на экран, и перепланирование оттуда совпадает с включением
  /// напоминания: вперемешку одно стирало бы то, что поставило другое.
  Future<void> _queue = Future.value();

  NotificationPreferencesProvider() {
    loaded = _load();
  }

  Future<void> _load() async {
    _atTimeEnabled = await _repo.getBool(PrefsKeys.notifAtTime) ?? false;
    _beforeEnabled = await _repo.getBool(PrefsKeys.notifBefore) ?? false;
    _sunriseEnabled = await _repo.getBool(PrefsKeys.notifSunrise) ?? true;
    _isLoaded = true;
    notifyListeners();
  }

  Future<void> setAtTime(
    bool v,
    PrayerCity city,
    PrayerNotificationTexts texts,
  ) async {
    _atTimeEnabled = v;
    await _repo.setBool(PrefsKeys.notifAtTime, v);
    notifyListeners();
    await _reschedule(city, texts);
  }

  Future<void> setBefore(
    bool v,
    PrayerCity city,
    PrayerNotificationTexts texts,
  ) async {
    _beforeEnabled = v;
    await _repo.setBool(PrefsKeys.notifBefore, v);
    notifyListeners();
    await _reschedule(city, texts);
  }

  Future<void> setSunrise(
    bool v,
    PrayerCity city,
    PrayerNotificationTexts texts,
  ) async {
    _sunriseEnabled = v;
    await _repo.setBool(PrefsKeys.notifSunrise, v);
    notifyListeners();
    await _reschedule(city, texts);
  }

  Future<void> rescheduleForCity(
    PrayerCity city,
    PrayerNotificationTexts texts,
  ) => _reschedule(city, texts);

  /// Узнаёт у телефона, разрешены ли уведомления сейчас.
  Future<void> updatePermission() async {
    try {
      final isAllowed = await NotificationService.hasPermission();
      if (isAllowed == _isAllowed) return;
      _isAllowed = isAllowed;
      notifyListeners();
    } catch (e) {
      AppLogger.e('Не удалось узнать разрешение на уведомления', e);
    }
  }

  /// Предлагать ли разрешить уведомления: напоминания включены, но не приходят,
  /// и человек на это ещё не отвечал.
  Future<bool> shouldOfferPermission() async {
    await loaded;
    await updatePermission();
    return isBlocked &&
        !(await _repo.getBool(PrefsKeys.notifPermissionOffered) ?? false);
  }

  Future<void> markPermissionOffered() =>
      _repo.setBool(PrefsKeys.notifPermissionOffered, true);

  Future<void> _reschedule(PrayerCity city, PrayerNotificationTexts texts) {
    final result = _queue.then((_) async {
      await updatePermission();
      await NotificationService.scheduleAll(
        city: city,
        atTimeEnabled: _atTimeEnabled,
        beforeEnabled: _beforeEnabled,
        sunriseEnabled: _sunriseEnabled,
        texts: texts,
      );
    });
    _queue = result.then((_) {}, onError: (_) {});
    return result;
  }
}
