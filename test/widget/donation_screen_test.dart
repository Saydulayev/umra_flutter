import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:provider/provider.dart';
import 'package:umra_flutter/l10n/app_localizations.dart';
import 'package:umra_flutter/models/app_theme.dart';
import 'package:umra_flutter/models/donation_product.dart';
import 'package:umra_flutter/providers/purchase_provider.dart';
import 'package:umra_flutter/screens/donation_screen.dart';

import '../helpers/fake_purchase_service.dart';
import '../helpers/screen_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  for (final locale in AppLocalizations.supportedLocales) {
    testWidgets('экран поддержки: заголовок и зелёная кнопка, $locale', (
      tester,
    ) async {
      usePhoneViewport(tester);
      final l10n = lookupAppLocalizations(locale);
      final service = FakePurchaseService()
        ..products = [
          for (final product in DonationProduct.allProducts)
            ProductDetails(
              id: product.id,
              title: product.id,
              description: '',
              price: '0,99 €',
              rawPrice: 0.99,
              currencyCode: 'EUR',
            ),
        ];

      for (final scale in const [1.0, 2.0]) {
        await pumpScreen(
          tester,
          ChangeNotifierProvider(
            create: (_) => PurchaseProvider(purchaseService: service),
            child: const DonationScreen(),
          ),
          locale: locale,
          textScale: scale,
        );

        expect(
          find.widgetWithText(AppBar, l10n.supportTheDeveloperString),
          findsOneWidget,
        );
        final button = tester.widget<Material>(
          find
              .ancestor(
                of: find.text(l10n.donateButton),
                matching: find.byType(Material),
              )
              .first,
        );
        expect(button.color, AppTheme.nur.primaryColor);
        expect(tester.takeException(), isNull, reason: '×$scale');
        await unmountScreen(tester);
      }

      service.buyCalls = 0;
      await pumpScreen(
        tester,
        ChangeNotifierProvider(
          create: (_) => PurchaseProvider(purchaseService: service),
          child: const DonationScreen(),
        ),
        locale: locale,
      );
      await tester.tap(find.text(l10n.donateButton));
      await tester.pump();
      expect(service.buyCalls, 1);
      await unmountScreen(tester);
    });
  }
}
