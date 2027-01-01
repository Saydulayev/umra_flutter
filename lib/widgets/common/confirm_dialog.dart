import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:umra_flutter/l10n/app_localizations.dart';

/// Подтверждение действия: системный вид на iOS и Android. Необратимое
/// действие ([isDestructive]) выделено красным.
/// Возвращает true, только если нажата кнопка [actionLabel].
Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String actionLabel,
  String? message,
  String? cancelLabel,
  bool isDestructive = true,
}) async {
  final cancel =
      cancelLabel ?? AppLocalizations.of(context)!.feedbackDialogCancel;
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
                  child: Text(cancel),
                ),
                CupertinoDialogAction(
                  isDestructiveAction: isDestructive,
                  onPressed: () => close(true),
                  child: Text(actionLabel),
                ),
              ]
            : [
                TextButton(onPressed: () => close(false), child: Text(cancel)),
                TextButton(
                  onPressed: () => close(true),
                  style: isDestructive
                      ? TextButton.styleFrom(foregroundColor: errorColor)
                      : null,
                  child: Text(actionLabel),
                ),
              ],
      );
    },
  );
  return confirmed ?? false;
}
