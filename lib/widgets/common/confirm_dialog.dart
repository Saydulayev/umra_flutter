import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:umra_flutter/l10n/app_localizations.dart';

/// Подтверждение необратимого действия: системный вид на iOS и Android.
/// Возвращает true, только если нажата кнопка [actionLabel].
Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  String? message,
  required String actionLabel,
}) async {
  final cancelLabel = AppLocalizations.of(context)!.feedbackDialogCancel;
  final errorColor = Theme.of(context).colorScheme.error;
  final confirmed = await showAdaptiveDialog<bool>(
    context: context,
    barrierDismissible: true,
    builder: (context) {
      void close(bool value) => Navigator.of(context).pop(value);
      final isIOS = Theme.of(context).platform == TargetPlatform.iOS;
      return AlertDialog.adaptive(
        title: Text(title),
        content: message == null ? null : Text(message),
        // С крупным шрифтом кнопки не должны уходить за край экрана.
        scrollable: message != null,
        actions: isIOS
            ? [
                CupertinoDialogAction(
                  onPressed: () => close(false),
                  child: Text(cancelLabel),
                ),
                CupertinoDialogAction(
                  isDestructiveAction: true,
                  onPressed: () => close(true),
                  child: Text(actionLabel),
                ),
              ]
            : [
                TextButton(
                  onPressed: () => close(false),
                  child: Text(cancelLabel),
                ),
                TextButton(
                  onPressed: () => close(true),
                  style: TextButton.styleFrom(foregroundColor: errorColor),
                  child: Text(actionLabel),
                ),
              ],
      );
    },
  );
  return confirmed ?? false;
}
