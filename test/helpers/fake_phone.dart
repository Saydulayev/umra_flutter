import 'dart:async';
import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:umra_flutter/l10n/app_localizations.dart';
import 'package:umra_flutter/services/app_usage_tracker.dart';
import 'package:umra_flutter/services/error_reporter.dart';
import 'package:umra_flutter/services/notification_service.dart';
import 'package:umra_flutter/widgets/notification_settings_sheet.dart';

import 'screen_harness.dart';

/// Телефон: помнит ответ на системный запрос и то, что запланировано.
///
/// Плагин уведомлений выбирает платформу один раз, поэтому проверки iPhone и
/// Android живут в разных файлах.
class FakePhone {
  /// `null` — ещё не спрашивали.
  bool? isAllowed;

  /// Что человек ответит на системный запрос.
  bool answer;

  /// Системный запрос на экране, пока это не завершат.
  Completer<void>? prompt;
  bool _isPrompting = false;

  /// Планирование падает не из-за разрешения.
  bool isBroken = false;

  int prompts = 0;
  int settingsOpened = 0;
  final scheduled = <int>{};

  /// Ошибки, которые ушли бы в Crashlytics.
  final reported = <Object>[];

  FakePhone(WidgetTester tester, {this.isAllowed, this.answer = true}) {
    final isIOS = defaultTargetPlatform == TargetPlatform.iOS;
    void on(String channel, FutureOr<Object?> Function(MethodCall) handler) {
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        MethodChannel(channel),
        (call) async => handler(call),
      );
    }

    on('dexterous.com/flutter/local_notifications', (call) async {
      switch (call.method) {
        case 'initialize':
          return true;
        case 'areNotificationsEnabled':
          return isAllowed ?? false;
        case 'checkPermissions':
          return {
            for (final key in [
              'isEnabled',
              'isSoundEnabled',
              'isAlertEnabled',
              'isBadgeEnabled',
              'isProvisionalEnabled',
              'isCriticalEnabled',
            ])
              key: isAllowed ?? false,
          };
        case 'requestPermissions' || 'requestNotificationsPermission':
          if (_isPrompting) {
            throw PlatformException(code: 'permissionRequestInProgress');
          }
          if (isAllowed == null) {
            prompts++;
            _isPrompting = true;
            await prompt?.future;
            _isPrompting = false;
            isAllowed = answer;
          }
          return isAllowed;
        case 'cancel':
          final arguments = call.arguments;
          scheduled.remove(arguments is Map ? arguments['id'] : arguments);
          return null;
        case 'zonedSchedule':
          if (isBroken) throw PlatformException(code: 'broken');
          if (isIOS && isAllowed != true) {
            throw PlatformException(code: 'Error 2003');
          }
          scheduled.add((call.arguments as Map)['id'] as int);
          return null;
      }
      return null;
    });
    on('umra/notifications', (_) => isAllowed == null);
    on('com.spencerccf.app_settings/methods', (_) {
      settingsOpened++;
      return null;
    });
    // Отчёты нужны, а перехват ошибок самих тестов — нет.
    final onError = FlutterError.onError;
    final onPlatformError = PlatformDispatcher.instance.onError;
    ErrorReporter.install(backend: _Reports(reported));
    FlutterError.onError = onError;
    PlatformDispatcher.instance.onError = onPlatformError;
  }
}

class _Reports implements CrashReportingBackend {
  final List<Object> errors;

  _Reports(this.errors);

  @override
  Future<void> recordError(
    Object error,
    StackTrace? stackTrace, {
    bool fatal = false,
    String? reason,
  }) async => errors.add(error);

  @override
  Future<void> log(String message) async {}
}

final notificationL10n = lookupAppLocalizations(const Locale('ru'));

Finder notificationSwitch(String label) => find.descendant(
  of: find.ancestor(of: find.text(label), matching: find.byType(Row)).first,
  matching: find.byType(CupertinoSwitch),
);

bool isSwitchOn(WidgetTester tester, String label) =>
    tester.widget<CupertinoSwitch>(notificationSwitch(label)).value;

Future<void> openNotificationSheet(
  WidgetTester tester, {
  Map<String, Object> preferences = const {},
  Locale locale = const Locale('ru'),
  double textScale = 1,
}) async {
  usePhoneViewport(tester);
  await NotificationService.init();
  await pumpScreen(
    tester,
    const Scaffold(body: NotificationSettingsSheet()),
    locale: locale,
    textScale: textScale,
    preferences: preferences,
  );
  await tester.pumpAndSettle();
}

/// Человек ушёл в настройки телефона и вернулся.
Future<void> leaveAndReturn(WidgetTester tester) async {
  for (final state in [
    AppLifecycleState.inactive,
    AppLifecycleState.hidden,
    AppLifecycleState.paused,
    AppLifecycleState.hidden,
    AppLifecycleState.inactive,
    AppLifecycleState.resumed,
  ]) {
    tester.binding.handleAppLifecycleStateChanged(state);
  }
  // Возврат включает счётчик времени в приложении, тестам он не нужен.
  AppUsageTracker().stopTracking();
  await tester.pumpAndSettle();
}
