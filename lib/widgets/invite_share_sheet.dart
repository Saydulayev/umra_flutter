import 'dart:async';

import 'package:barcode/barcode.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../l10n/app_localizations.dart';
import '../models/app_theme.dart';
import '../theme/app_type.dart';
import '../utils/app_logger.dart';
import '../utils/system_share.dart';

/// Текст, который получит друг. Ссылка всегда последняя: так мессенджеры
/// показывают под ней карточку сайта.
String inviteText(String message, Uri link) => '$message\n$link';

/// Адреса открывают само приложение, а если его нет — страницу мессенджера.
/// Пробелы кодируются как %20: «+» мессенджеры показывают в тексте.
Uri whatsAppInvite(String message, Uri link) => Uri.parse(
  'https://wa.me/?text=${Uri.encodeComponent(inviteText(message, link))}',
);

Uri telegramInvite(String message, Uri link) => Uri.parse(
  'https://t.me/share/url?url=${Uri.encodeComponent('$link')}'
  '&text=${Uri.encodeComponent(message)}',
);

Future<void> showInviteShareSheet(
  BuildContext context, {
  required Uri link,
  required AppTheme theme,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  // С крупным шрифтом окно высокое: не заезжать под строку состояния.
  useSafeArea: true,
  showDragHandle: true,
  builder: (_) => InviteShareSheet(link: link, theme: theme),
);

class InviteShareSheet extends StatefulWidget {
  final Uri link;
  final AppTheme theme;

  /// Открывает мессенджер; в тестах подменяется.
  final Future<bool> Function(Uri url) open;

  const InviteShareSheet({
    super.key,
    required this.link,
    required this.theme,
    this.open = _openOutside,
  });

  static Future<bool> _openOutside(Uri url) =>
      launchUrl(url, mode: LaunchMode.externalApplication);

  @override
  State<InviteShareSheet> createState() => _InviteShareSheetState();
}

class _InviteShareSheetState extends State<InviteShareSheet> {
  bool _isCopied = false;
  Timer? _copiedTimer;

  @override
  void dispose() {
    _copiedTimer?.cancel();
    super.dispose();
  }

  AppLocalizations get _l10n => AppLocalizations.of(context)!;

  Future<void> _openMessenger(Uri Function(String, Uri) invite) async {
    final url = invite(_l10n.inviteMessage, widget.link);
    try {
      if (await widget.open(url)) return;
    } on PlatformException catch (error) {
      AppLogger.e('Мессенджер не открылся', error);
    }
    if (mounted) await _shareElsewhere();
  }

  Future<void> _shareElsewhere() =>
      shareText(inviteText(_l10n.inviteMessage, widget.link));

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: '${widget.link}'));
    if (!mounted) return;
    unawaited(HapticFeedback.selectionClick());
    setState(() => _isCopied = true);
    _copiedTimer?.cancel();
    _copiedTimer = Timer(const Duration(seconds: 2), () {
      if (mounted) setState(() => _isCopied = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = _l10n;
    final theme = widget.theme;
    final type = AppType.of(context);
    final buttons = [
      _button('WhatsApp', () => _openMessenger(whatsAppInvite)),
      _button('Telegram', () => _openMessenger(telegramInvite)),
      _button(l10n.inviteShareOther, _shareElsewhere),
      _button(_isCopied ? l10n.inviteShareCopied : l10n.inviteShareCopy, _copy),
    ];
    // С крупным шрифтом две кнопки в ряд не помещаются.
    final isNarrow = MediaQuery.textScalerOf(context).scale(1) > 1.3;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(
                l10n.inviteShareTitle,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: type.scaled(22),
                  fontWeight: FontWeight.w700,
                  height: 1.25,
                  color: theme.textColor,
                ),
              ),
            ),
            const SizedBox(height: 18),
            if (isNarrow)
              for (final button in buttons)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: button,
                )
            else
              for (final row in [buttons.take(2), buttons.skip(2)])
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    spacing: 10,
                    children: [
                      for (final button in row) Expanded(child: button),
                    ],
                  ),
                ),
            const SizedBox(height: 14),
            Text(
              l10n.inviteShareQrHint,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: type.callout,
                height: 1.4,
                color: theme.secondaryTextColor,
              ),
            ),
            const SizedBox(height: 14),
            Center(child: _QrCode(data: '${widget.link}')),
          ],
        ),
      ),
    );
  }

  Widget _button(String label, VoidCallback onPressed) {
    final theme = widget.theme;
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        backgroundColor: theme.primaryColor.withValues(alpha: 0.12),
        foregroundColor: theme.primaryColor,
        padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: AppType.of(context).callout,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

/// Всегда чёрный на белом, и в тёмной теме: иначе не всякая камера его прочтёт.
class _QrCode extends StatelessWidget {
  static const _size = 184.0;

  final String data;

  const _QrCode({required this.data});

  @override
  Widget build(BuildContext context) => Semantics(
    image: true,
    label: AppLocalizations.of(context)!.inviteShareQrLabel,
    child: Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0x1F000000)),
      ),
      child: CustomPaint(
        size: const Size.square(_size),
        painter: _QrPainter(data),
      ),
    ),
  );
}

class _QrPainter extends CustomPainter {
  final String data;

  const _QrPainter(this.data);

  @override
  void paint(Canvas canvas, Size size) {
    final code = Barcode.qrCode(
      errorCorrectLevel: BarcodeQRCorrectionLevel.medium,
    );
    final paint = Paint()
      ..color = Colors.black
      // Со сглаживанием между соседними квадратами видны щели.
      ..isAntiAlias = false;
    for (final part in code.make(
      data,
      width: size.width,
      height: size.height,
    )) {
      if (part is BarcodeBar && part.black) {
        canvas.drawRect(
          Rect.fromLTWH(part.left, part.top, part.width, part.height),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_QrPainter oldDelegate) => oldDelegate.data != data;
}
