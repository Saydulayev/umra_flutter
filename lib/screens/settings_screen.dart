import 'dart:io';
import 'package:flutter/cupertino.dart' show CupertinoSwitch;
import 'package:flutter/foundation.dart' show kReleaseMode;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../utils/platform_icons.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/app_review_service.dart';
import 'package:provider/provider.dart';
import 'package:umra_flutter/l10n/app_localizations.dart';
import '../providers/theme_provider.dart';
import '../providers/localization_provider.dart';
import '../providers/user_preferences_provider.dart';
import '../providers/notification_preferences_provider.dart';
import '../services/notification_service.dart';
import '../services/prayer_time_service.dart';
import '../models/app_theme.dart';
import '../widgets/theme_selection_sheet.dart';
import '../widgets/app_card.dart';
import '../widgets/notification_settings_sheet.dart';
import '../constants/app_constants.dart';
import '../constants/review_config.dart';
import '../utils/responsive_metrics.dart';
import '../theme/app_type.dart';
import 'donation_screen.dart';
import 'invite_tree_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  static const double _cardRadius = 18;
  static const double _spacingBetweenBlocks = 16;

  Future<void> _launchEmail(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    const String email = AppStrings.contactEmail;

    // Получаем локализованные тему и тело письма
    final String subject = Uri.encodeComponent(l10n.feedbackEmailSubject);
    final String body = Uri.encodeComponent(l10n.feedbackEmailBody);

    // Создаем URI с предзаполненной темой и телом письма
    final Uri emailUri = Uri.parse('mailto:$email?subject=$subject&body=$body');

    try {
      // Пробуем открыть почтовое приложение
      // На Android externalApplication обычно работает лучше
      bool launched = false;

      try {
        await launchUrl(emailUri, mode: LaunchMode.externalApplication);
        launched = true;
      } catch (e) {
        // Если не получилось, пробуем platformDefault
        try {
          await launchUrl(emailUri, mode: LaunchMode.platformDefault);
          launched = true;
        } catch (e2) {
          // Не удалось открыть почтовое приложение
          launched = false;
        }
      }

      // Если не получилось открыть, показываем диалог с email
      if (!launched && context.mounted) {
        _showEmailDialog(context, email);
      }
    } catch (e) {
      // Обработка исключений при открытии почтового приложения
      if (context.mounted) {
        _showEmailDialog(context, email);
      }
    }
  }

  void _showEmailDialog(BuildContext context, String email) {
    final l10n = AppLocalizations.of(context)!;
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    final theme = themeProvider.selectedTheme;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: Text(l10n.feedbackDialogTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.feedbackDialogMessage, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: theme.lightBackgroundColor,
                borderRadius: BorderRadius.circular(8),
              ),
              child: SelectableText(
                email,
                style: TextStyle(
                  fontSize: AppType.of(context).callout,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.feedbackDialogCancel),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: email));
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(l10n.feedbackEmailCopied),
                  duration: const Duration(seconds: 2),
                ),
              );
            },
            icon: Icon(PlatformIcons.copy),
            label: Text(l10n.feedbackDialogCopy),
          ),
        ],
      ),
    );
  }

  Future<void> _launchAppStore() async {
    // Кнопка «Оценить приложение» ведёт пользователя сразу к оценке:
    // - iOS: deep link с ?action=write-review открывает форму отзыва в App Store;
    // - Android: страница приложения в Google Play (Play Store не поддерживает
    //   прямой deep link на форму отзыва, оценка ставится прямо на странице).
    final Uri primaryUri = Platform.isIOS
        ? Uri.parse(AppStrings.appStoreReviewUrl)
        : Uri.parse(AppStrings.playStoreUrl);

    try {
      if (await canLaunchUrl(primaryUri)) {
        await launchUrl(primaryUri, mode: LaunchMode.externalApplication);
        return;
      }
    } catch (_) {
      // ниже — запасной вариант
    }

    // Запасной вариант: нативное открытие страницы магазина через in_app_review.
    await AppReviewService().openStoreListing();
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final localizationProvider = Provider.of<LocalizationProvider>(context);
    final theme = themeProvider.selectedTheme;
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: theme.backgroundColor,
      appBar: AppBar(
        title: Text(
          l10n.settingsString,
          style: TextStyle(color: theme.textColor),
        ),
        backgroundColor: theme.backgroundColor,
        elevation: 0,
        iconTheme: IconThemeData(color: theme.primaryColor),
      ),
      body: Builder(
        builder: (context) {
          final bottomPadding = MediaQuery.of(context).viewPadding.bottom;
          final metrics = ResponsiveMetrics.of(context);
          return SingleChildScrollView(
            padding: EdgeInsets.only(top: 16, bottom: bottomPadding + 16),
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: metrics.contentMaxWidth),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: metrics.listScreenHPad,
                  ),
                  child: Column(
                    children: [
                      // Блок 1: Обратная связь, Оценить приложение
                      _buildSettingsBlock(
                        context,
                        theme: theme,
                        children: [
                          _buildSettingsRow(
                            context,
                            icon: PlatformIcons.feedback,
                            title: l10n.feedbackString,
                            onTap: () => _launchEmail(context),
                            theme: theme,
                          ),
                          _buildDivider(theme),
                          _buildSettingsRow(
                            context,
                            icon: PlatformIcons.starOutline,
                            title: l10n.rateTheAppString,
                            onTap: _launchAppStore,
                            theme: theme,
                          ),
                        ],
                      ),
                      const SizedBox(height: _spacingBetweenBlocks),
                      // Блок 2: Уведомления, Выбрать язык, Тема приложения,
                      // Иллюстрации
                      _buildSettingsBlock(
                        context,
                        theme: theme,
                        children: [
                          _buildSettingsRow(
                            context,
                            icon: PlatformIcons.notifications,
                            title: l10n.notificationsString,
                            onTap: () => showModalBottomSheet(
                              context: context,
                              isScrollControlled: true,
                              backgroundColor: Colors.transparent,
                              builder: (_) => const NotificationSettingsSheet(),
                            ),
                            theme: theme,
                          ),
                          _buildDivider(theme),
                          _buildSettingsRow(
                            context,
                            icon: PlatformIcons.language,
                            title: l10n.selectLanguageSettingsString,
                            onTap: () {
                              _showLanguageDialog(
                                context,
                                localizationProvider,
                              );
                            },
                            theme: theme,
                            trailing: _buildLanguageValue(
                              context,
                              localizationProvider,
                            ),
                          ),
                          _buildDivider(theme),
                          _buildSettingsRow(
                            context,
                            icon: PlatformIcons.palette,
                            title: l10n.appThemeString,
                            onTap: () {
                              showModalBottomSheet(
                                context: context,
                                builder: (context) =>
                                    const ThemeSelectionSheet(),
                              );
                            },
                            theme: theme,
                            trailing: _buildThemeValue(theme, l10n, context),
                          ),
                          _buildDivider(theme),
                          _buildIllustrationsRow(
                            context,
                            themeProvider: themeProvider,
                            l10n: l10n,
                          ),
                        ],
                      ),
                      const SizedBox(height: _spacingBetweenBlocks),
                      // Блок 3: Поддержать разработчика
                      _buildSettingsBlock(
                        context,
                        theme: theme,
                        children: [
                          _buildSettingsRow(
                            context,
                            icon: PlatformIcons.donation,
                            title: l10n.supportTheDeveloperString,
                            onTap: () => showDonationBottomSheet(context),
                            theme: theme,
                          ),
                        ],
                      ),
                      // Макет дерева приглашений: в release-сборку не попадает
                      if (!kReleaseMode) ...[
                        const SizedBox(height: _spacingBetweenBlocks),
                        _buildSettingsBlock(
                          context,
                          theme: theme,
                          children: [
                            _buildSettingsRow(
                              context,
                              icon: PlatformIcons.tree,
                              title: 'Моё дерево (макет)',
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => const InviteTreeScreen(),
                                ),
                              ),
                              theme: theme,
                            ),
                          ],
                        ),
                      ],
                      // Reset Review State (только в тестовом режиме)
                      if (ReviewConfig.isTestMode) ...[
                        const SizedBox(height: _spacingBetweenBlocks),
                        _buildSettingsBlock(
                          context,
                          theme: theme,
                          children: [
                            _buildSettingsRow(
                              context,
                              icon: PlatformIcons.refresh,
                              title: 'Сбросить состояние оценки (тест)',
                              onTap: () async {
                                final prefsProvider =
                                    Provider.of<UserPreferencesProvider>(
                                      context,
                                      listen: false,
                                    );
                                await prefsProvider.resetReviewState();
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Состояние оценки сброшено',
                                      ),
                                      duration: Duration(seconds: 2),
                                    ),
                                  );
                                }
                              },
                              theme: theme,
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSettingsBlock(
    BuildContext context, {
    required AppTheme theme,
    required List<Widget> children,
  }) {
    return AppCard(
      theme: theme,
      cornerRadius: _cardRadius,
      shadows: [
        BoxShadow(
          color: theme.isDark
              ? Colors.black.withValues(alpha: 0.2)
              : Colors.black.withValues(alpha: 0.06),
          blurRadius: 8,
          offset: const Offset(0, 2),
        ),
      ],
      child: Column(mainAxisSize: MainAxisSize.min, children: children),
    );
  }

  Widget _buildDivider(AppTheme theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Divider(height: 1, thickness: 0.5, color: theme.borderColor),
    );
  }

  Widget _buildSettingsRow(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    required AppTheme theme,
    Widget? trailing,
  }) {
    final metrics = ResponsiveMetrics.of(context);

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            _buildRowIcon(context, icon: icon, theme: theme),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: metrics.listFontSize,
                  color: theme.textColor,
                ),
              ),
            ),
            if (trailing != null) ...[
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: metrics.settingsTrailingMaxWidth,
                ),
                child: trailing,
              ),
              const SizedBox(width: 6),
            ],
            Icon(
              PlatformIcons.chevronRight,
              color: theme.textColor.withValues(alpha: 0.45),
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRowIcon(
    BuildContext context, {
    required IconData icon,
    required AppTheme theme,
  }) {
    final isTablet = ResponsiveMetrics.of(context).isTablet;
    final containerSize = isTablet ? 46.0 : 38.0;
    return Container(
      width: containerSize,
      height: containerSize,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: theme.primaryColor.withValues(alpha: theme.isDark ? 0.25 : 0.15),
      ),
      child: Icon(icon, color: theme.primaryColor, size: isTablet ? 22 : 18),
    );
  }

  /// Переключатель картинок на карточках и в шапках. Нажимается вся строка.
  Widget _buildIllustrationsRow(
    BuildContext context, {
    required ThemeProvider themeProvider,
    required AppLocalizations l10n,
  }) {
    final theme = themeProvider.selectedTheme;
    final metrics = ResponsiveMetrics.of(context);
    final value = themeProvider.showsIllustrations;

    return MergeSemantics(
      child: InkWell(
        onTap: () => themeProvider.setShowsIllustrations(!value),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              _buildRowIcon(
                context,
                icon: PlatformIcons.illustrations,
                theme: theme,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  l10n.settingsIllustrations,
                  style: TextStyle(
                    fontSize: metrics.listFontSize,
                    color: theme.textColor,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              CupertinoSwitch(
                value: value,
                onChanged: themeProvider.setShowsIllustrations,
                activeTrackColor: theme.primaryColor,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLanguageValue(
    BuildContext context,
    LocalizationProvider localizationProvider,
  ) {
    final theme = Provider.of<ThemeProvider>(
      context,
      listen: false,
    ).selectedTheme;
    final metrics = ResponsiveMetrics.of(context);
    final locale = localizationProvider.currentLocale;
    final languageName = AppLanguages.nameFor(locale.languageCode);
    return Text(
      languageName,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontSize: metrics.captionFontSize,
        color: theme.secondaryTextColor,
      ),
    );
  }

  Widget _buildThemeValue(
    AppTheme theme,
    AppLocalizations l10n,
    BuildContext context,
  ) {
    final themeName = _getThemeName(
      context.watch<ThemeProvider>().themePreference,
      l10n,
    );
    final metrics = ResponsiveMetrics.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: theme.primaryColor,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            themeName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: metrics.captionFontSize,
              color: theme.secondaryTextColor,
            ),
          ),
        ),
      ],
    );
  }

  String _getThemeName(ThemePreference preference, AppLocalizations l10n) {
    switch (preference) {
      case ThemePreference.auto:
        return l10n.themeAuto;
      case ThemePreference.nur:
        return l10n.themeHeavenly;
      case ThemePreference.layl:
        return l10n.themeOasis;
    }
  }

  void _showLanguageDialog(
    BuildContext context,
    LocalizationProvider localizationProvider,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final theme = context.read<ThemeProvider>().selectedTheme;
    // Захватываем провайдеры из стабильного контекста экрана (внутри showDialog
    // context перекрывается), чтобы перепланировать уведомления при смене языка.
    final notifPrefs = context.read<NotificationPreferencesProvider>();
    final userPrefs = context.read<UserPreferencesProvider>();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        // scrollable делает заголовок+контент прокручиваемыми, чтобы список
        // языков не переполнялся по высоте (например, в landscape).
        scrollable: true,
        title: Text(l10n.selectLanguageString),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: AppLanguages.all.map((lang) {
            return ListTile(
              title: Text(lang.name),
              trailing:
                  localizationProvider.currentLocale.languageCode == lang.code
                  ? Icon(
                      PlatformIcons.check,
                      color: theme.primaryAccentTextColor,
                    )
                  : null,
              onTap: () {
                final code = lang.code;
                localizationProvider.setLanguage(code);
                // Мгновенно перепланируем уведомления на выбранном языке
                // (lookupAppLocalizations даёт строки нужной локали без контекста).
                notifPrefs.rescheduleForCity(
                  prayerCityFromString(userPrefs.prayerCity),
                  PrayerNotificationTexts.of(
                    lookupAppLocalizations(Locale(code)),
                  ),
                );
                Navigator.pop(context);
              },
            );
          }).toList(),
        ),
      ),
    );
  }
}
