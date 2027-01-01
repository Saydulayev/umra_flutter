import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:umra_flutter/repositories/preferences_repository.dart';
import 'package:umra_flutter/services/play_invitation.dart';

void main() {
  final messenger =
      TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;
  const channel = MethodChannel('umra/install_referrer');
  int calls = 0;

  /// Магазин, который на вопрос отвечает [answer].
  void store(String? Function() answer) =>
      messenger.setMockMethodCallHandler(channel, (call) async {
        calls++;
        return answer();
      });

  setUp(() {
    calls = 0;
    SharedPreferences.setMockInitialValues({});
    PreferencesRepository().resetCacheForTesting();
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
  });
  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
    messenger.setMockMethodCallHandler(channel, null);
  });

  test('ответ магазина запоминается с первого раза', () async {
    store(() => 'invite-Guest1234567');
    await PlayInvitation().remember();
    // Через 90 дней магазин уже ничего не скажет.
    store(() => null);
    expect(await PlayInvitation().code(), 'Guest1234567');
    expect(calls, 1);
  });

  test('кто пришёл сам, того больше не спрашиваем', () async {
    for (final answer in [
      null,
      '',
      'utm_source=google-play&utm_medium=organic',
      'invite-short',
      'invite-Guest12345678',
      'x-invite-Guest1234567',
    ]) {
      calls = 0;
      SharedPreferences.setMockInitialValues({});
      PreferencesRepository().resetCacheForTesting();
      store(() => answer);
      expect(await PlayInvitation().code(), isNull, reason: '$answer');
      expect(await PlayInvitation().code(), isNull, reason: '$answer');
      expect(calls, 1, reason: '$answer');
    }
  });

  test('если магазин не ответил, спросим ещё раз', () async {
    store(() => throw PlatformException(code: 'unavailable'));
    expect(await PlayInvitation().code(), isNull);
    store(() => 'invite-Guest1234567');
    expect(await PlayInvitation().code(), 'Guest1234567');
  });

  test('молчащий магазин не держит человека', () async {
    messenger.setMockMethodCallHandler(
      channel,
      (_) => Completer<Object?>().future,
    );
    expect(await PlayInvitation().code(), isNull);
  });

  test('на iPhone магазин не спрашиваем', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    store(() => 'invite-Guest1234567');
    expect(await PlayInvitation().code(), isNull);
    expect(calls, 0);
  });
}
