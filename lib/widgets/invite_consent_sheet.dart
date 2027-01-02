import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../models/app_theme.dart';
import '../models/invite_tree.dart';
import '../theme/app_type.dart';
import '../utils/privacy_policy.dart';
import 'invite_tree_view.dart';

/// Что человек выбрал, прежде чем приложение отправит о нём хоть что-то.
enum InviteConsent {
  /// Согласен на личную ссылку и своё дерево.
  agreed,

  /// Хочет поделиться обычной ссылкой, без дерева.
  plainLink,
}

/// Рассказывает, что будет храниться на сервере, и спрашивает согласие.
/// `null` — окно закрыли: ничего не создаём и не отправляем.
Future<InviteConsent?> askInviteConsent(
  BuildContext context, {
  required AppTheme theme,
}) => showModalBottomSheet<InviteConsent>(
  context: context,
  isScrollControlled: true,
  // С крупным шрифтом окно высокое: не заезжать под строку состояния.
  useSafeArea: true,
  showDragHandle: true,
  builder: (_) => InviteConsentSheet(theme: theme),
);

class InviteConsentSheet extends StatelessWidget {
  final AppTheme theme;

  const InviteConsentSheet({super.key, required this.theme});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final type = AppType.of(context);
    void close(InviteConsent answer) => Navigator.of(context).pop(answer);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: InviteStageIcon(
                stage: InviteStage.leaf,
                theme: theme,
                size: 44,
              ),
            ),
            const SizedBox(height: 12),
            Semantics(
              header: true,
              child: Text(
                l10n.inviteConsentTitle,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: type.scaled(22),
                  fontWeight: FontWeight.w700,
                  height: 1.25,
                  color: theme.textColor,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              l10n.inviteConsentIntro,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: type.callout,
                height: 1.4,
                color: theme.secondaryTextColor,
              ),
            ),
            const SizedBox(height: 18),
            for (final (title, text) in [
              (l10n.inviteConsentStoredLabel, l10n.inviteConsentStored),
              (l10n.inviteConsentNotStoredLabel, l10n.inviteConsentNotStored),
              (l10n.inviteConsentSeenLabel, l10n.inviteConsentSeen),
              (l10n.inviteConsentEraseLabel, l10n.inviteConsentErase),
            ])
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: MergeSemantics(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: type.callout,
                          fontWeight: FontWeight.w600,
                          height: 1.35,
                          color: theme.textColor,
                        ),
                      ),
                      Text(
                        text,
                        style: TextStyle(
                          fontSize: type.callout,
                          height: 1.4,
                          color: theme.secondaryTextColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Semantics(
                link: true,
                child: TextButton(
                  onPressed: openPrivacyPolicy,
                  style: TextButton.styleFrom(
                    foregroundColor: theme.primaryColor,
                    // Текст стоит вровень с абзацами, а нажимать удобно.
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(48, 48),
                  ),
                  child: Text(
                    l10n.settingsPrivacyPolicy,
                    style: TextStyle(
                      fontSize: type.callout,
                      decoration: TextDecoration.underline,
                      decorationColor: theme.primaryColor,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 4),
            FilledButton(
              onPressed: () => close(InviteConsent.agreed),
              style: FilledButton.styleFrom(
                backgroundColor: theme.primaryColor,
                foregroundColor: theme.onPrimaryColor,
                minimumSize: const Size.fromHeight(50),
              ),
              child: Text(
                l10n.inviteConsentAgree,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: type.callout,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 4),
            TextButton(
              onPressed: () => close(InviteConsent.plainLink),
              style: TextButton.styleFrom(
                foregroundColor: theme.primaryColor,
                minimumSize: const Size.fromHeight(48),
              ),
              child: Text(
                l10n.inviteConsentPlain,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: type.callout),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
