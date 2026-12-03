import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:umra_flutter/screens/home_screen.dart';

import '../helpers/screen_harness.dart';

/// Таб-бар зависит от платформы: на Android — плавающая пилюля обычными
/// виджетами, без шейдеров liquid glass (их компиляция в драйвере MediaTek
/// давала ANR), на iOS — GlassTabBar. См. useLiquidGlass в app_constants.dart.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Android: пилюля с подписями вкладок, без GlassTabBar', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    final handle = tester.ensureSemantics();
    stubNotificationsChannel(tester);
    usePhoneViewport(tester);

    await pumpScreen(tester, const HomeScreen(), locale: const Locale('ru'));

    expect(find.byKey(const ValueKey('android_tab_bar')), findsOneWidget);
    expect(find.byType(GlassTabBar), findsNothing);
    // TalkBack должен озвучивать вкладки, а не безымянные кнопки.
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

    // Переключение вкладки работает.
    await tester.tap(find.byKey(const ValueKey('android_tab_3')));
    await tester.pumpAndSettle();
    final stack = tester.widget<IndexedStack>(find.byType(IndexedStack).first);
    expect(stack.index, 3);

    await unmountScreen(tester);
    handle.dispose();
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('iOS: GlassTabBar, без Android-пилюли', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    stubNotificationsChannel(tester);
    usePhoneViewport(tester);

    await pumpScreen(tester, const HomeScreen(), locale: const Locale('ru'));

    expect(find.byType(GlassTabBar), findsOneWidget);
    expect(find.byKey(const ValueKey('android_tab_bar')), findsNothing);

    await unmountScreen(tester);
    debugDefaultTargetPlatformOverride = null;
  });
}
