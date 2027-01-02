import 'package:url_launcher/url_launcher.dart';

import '../constants/app_constants.dart';
import 'app_logger.dart';

/// Открывает политику конфиденциальности в браузере.
Future<void> openPrivacyPolicy() async {
  try {
    await launchUrl(
      Uri.parse(AppStrings.privacyPolicyUrl),
      mode: LaunchMode.externalApplication,
    );
  } catch (e) {
    AppLogger.e('Политика конфиденциальности не открылась', e);
  }
}
