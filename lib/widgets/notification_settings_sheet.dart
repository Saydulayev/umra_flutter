import 'package:app_settings/app_settings.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../models/app_theme.dart';
import '../utils/platform_icons.dart';
import '../providers/notification_preferences_provider.dart';
import '../providers/user_preferences_provider.dart';
import '../services/prayer_time_service.dart';
import '../services/notification_service.dart';
import '../widgets/app_card.dart';
import '../theme/app_type.dart';
import 'package:umra_flutter/l10n/app_localizations.dart';

class NotificationSettingsSheet extends StatefulWidget {
  const NotificationSettingsSheet({super.key});

  @override
  State<NotificationSettingsSheet> createState() =>
      _NotificationSettingsSheetState();
}

class _NotificationSettingsSheetState extends State<NotificationSettingsSheet> {
  @override
  void initState() {
    super.initState();
    context.read<NotificationPreferencesProvider>().updatePermission();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Provider.of<ThemeProvider>(context).selectedTheme;
    final notifs = Provider.of<NotificationPreferencesProvider>(context);
    final prefs = Provider.of<UserPreferencesProvider>(context);
    final city = prayerCityFromString(prefs.prayerCity);
    final l10n = AppLocalizations.of(context)!;
    final isTablet = MediaQuery.of(context).size.shortestSide >= 600;
    final type = AppType.of(context);
    final bottomPadding = MediaQuery.of(context).viewPadding.bottom;
    final hPad = isTablet ? 28.0 : 20.0;

    return Container(
      decoration: BoxDecoration(
        color: theme.backgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      // Прокрутка нужна, чтобы лист не переполнялся по высоте, когда
      // места мало (например, в landscape).
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Drag indicator
            Container(
              margin: const EdgeInsets.only(top: 10),
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: theme.textColor.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(2),
              ),
            ),

            // Title
            Padding(
              padding: EdgeInsets.fromLTRB(
                hPad,
                isTablet ? 28 : 22,
                hPad,
                isTablet ? 28 : 24,
              ),
              child: Text(
                l10n.notificationSheetTitle,
                style: TextStyle(
                  fontSize: type.title,
                  fontWeight: FontWeight.bold,
                  color: theme.textColor,
                ),
                textAlign: TextAlign.center,
              ),
            ),

            // Toggle block
            Padding(
              padding: EdgeInsets.symmetric(horizontal: hPad),
              child: AppCard(
                theme: theme,
                cornerRadius: 18,
                shadows: [
                  BoxShadow(
                    color: theme.isDark
                        ? Colors.black.withValues(alpha: 0.2)
                        : Colors.black.withValues(alpha: 0.06),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _SwitchRow(
                      label: l10n.thirtyMinuteNotifications,
                      value: notifs.beforeEnabled && notifs.isAllowed,
                      theme: theme,
                      isTablet: isTablet,
                      onChanged: (v) async {
                        if (v) await _askPermission(notifs);
                        await notifs.setBefore(
                          v,
                          city,
                          PrayerNotificationTexts.of(l10n),
                        );
                      },
                    ),
                    Divider(
                      height: 1,
                      thickness: 0.5,
                      indent: 16,
                      endIndent: 16,
                      color: theme.borderColor,
                    ),
                    _SwitchRow(
                      label: l10n.prayerTimeNotifications,
                      value: notifs.atTimeEnabled && notifs.isAllowed,
                      theme: theme,
                      isTablet: isTablet,
                      onChanged: (v) async {
                        if (v) await _askPermission(notifs);
                        await notifs.setAtTime(
                          v,
                          city,
                          PrayerNotificationTexts.of(l10n),
                        );
                      },
                    ),
                    Divider(
                      height: 1,
                      thickness: 0.5,
                      indent: 16,
                      endIndent: 16,
                      color: theme.borderColor,
                    ),
                    _SwitchRow(
                      label: l10n.sunriseNotifications,
                      value: notifs.sunriseEnabled,
                      theme: theme,
                      isTablet: isTablet,
                      onChanged: (v) => notifs.setSunrise(
                        v,
                        city,
                        PrayerNotificationTexts.of(l10n),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Settings link
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: hPad,
                vertical: isTablet ? 28 : 22,
              ),
              child: notifs.isBlocked
                  ? _blockedNotice(l10n, theme, type)
                  : GestureDetector(
                      onTap: _openSystemSettings,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: Text(
                              l10n.notificationSettingsLink,
                              style: TextStyle(
                                fontSize: type.callout,
                                fontWeight: FontWeight.w500,
                                color: theme.primaryColor,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(
                            PlatformIcons.settings,
                            color: theme.primaryColor,
                            size: isTablet ? 22 : 19,
                          ),
                        ],
                      ),
                    ),
            ),

            // Divider + Close button
            Divider(height: 1, thickness: 0.5, color: theme.borderColor),
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.only(top: 18, bottom: 18 + bottomPadding),
                child: Text(
                  l10n.close,
                  style: TextStyle(
                    fontSize: type.callout,
                    fontWeight: FontWeight.w500,
                    color: theme.primaryColor,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Напоминания включены, но телефон их не показывает.
  Widget _blockedNotice(AppLocalizations l10n, AppTheme theme, AppType type) =>
      Column(
        children: [
          Text(
            l10n.notificationsBlocked,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: type.callout, color: theme.textColor),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _openSystemSettings,
              child: Text(l10n.qiblaOpenSettings, textAlign: TextAlign.center),
            ),
          ),
        ],
      );

  /// При отказе выбор всё равно сохраняется: если уведомления потом разрешат
  /// в настройках телефона, напоминания включатся сами.
  Future<void> _askPermission(NotificationPreferencesProvider notifs) async {
    if (await NotificationService.hasPermission()) return;
    if (await NotificationService.requestPermission()) return;
    await notifs.markPermissionOffered();
  }

  Future<void> _openSystemSettings() async {
    await AppSettings.openAppSettings(type: AppSettingsType.notification);
  }
}

class _SwitchRow extends StatelessWidget {
  final String label;
  final bool value;
  final AppTheme theme;
  final bool isTablet;
  final ValueChanged<bool> onChanged;

  const _SwitchRow({
    required this.label,
    required this.value,
    required this.theme,
    required this.isTablet,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: isTablet ? 20 : 16,
        vertical: isTablet ? 14 : 12,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: AppType.of(context).callout,
                fontWeight: FontWeight.w400,
                color: theme.textColor,
              ),
            ),
          ),
          CupertinoSwitch(
            value: value,
            onChanged: onChanged,
            activeTrackColor: theme.primaryColor,
          ),
        ],
      ),
    );
  }
}
