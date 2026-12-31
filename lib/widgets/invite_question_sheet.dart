import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/app_theme.dart';
import '../models/invite_tree.dart';
import '../services/invite_service.dart';
import '../theme/app_type.dart';
import '../utils/app_logger.dart';
import 'invite_tree_view.dart';
import 'system_paste_button.dart';

/// Спрашивает, пришёл ли человек по приглашению, и заводит личную ссылку.
/// `false` — окно закрыли без ответа, ссылки нет.
///
/// Нужно только на iPhone: App Store не передаёт приложению, по какой ссылке
/// его скачали.
Future<bool> askWhoInvited(
  BuildContext context, {
  required InviteService service,
  required AppTheme theme,
}) async =>
    await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _InviteQuestionSheet(service: service, theme: theme),
    ) ??
    false;

class _InviteQuestionSheet extends StatefulWidget {
  final InviteService service;
  final AppTheme theme;

  const _InviteQuestionSheet({required this.service, required this.theme});

  @override
  State<_InviteQuestionSheet> createState() => _InviteQuestionSheetState();
}

class _InviteQuestionSheetState extends State<_InviteQuestionSheet>
    with WidgetsBindingObserver {
  static const _notFound =
      'Приглашение не нашлось. Откройте ссылку друга ещё раз, нажмите '
      'на\u00A0странице кнопку App\u00A0Store и\u00A0вернитесь сюда.';
  static const _taken =
      'По этому приглашению уже делится другой человек. Этот шаг можно '
      'пропустить.';
  static const _noConnection = 'Нет связи. Попробуйте ещё раз.';

  static const _nothingToPaste =
      'Чтобы кнопка «Вставить» заработала, откройте ссылку друга ещё раз '
      'и\u00A0нажмите на\u00A0странице кнопку App\u00A0Store.';

  bool _isBusy = false;
  bool _canPaste = true;
  String? _problem;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_checkClipboard());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Человек мог уйти за приглашением и вернуться.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) unawaited(_checkClipboard());
  }

  Future<void> _checkClipboard() async {
    final canPaste = await Clipboard.hasStrings();
    if (mounted && canPaste != _canPaste) setState(() => _canPaste = canPaste);
  }

  /// [action] заводит ссылку и возвращает, что помешало; `null` — всё готово.
  Future<void> _run(Future<String?> Function() action) async {
    setState(() {
      _isBusy = true;
      _problem = null;
    });
    String? problem;
    try {
      problem = await action();
    } on Exception catch (error) {
      AppLogger.e('Личная ссылка не создана', error);
      problem = _noConnection;
    }
    if (!mounted) return;
    if (problem == null) {
      Navigator.of(context).pop(true);
      return;
    }
    setState(() {
      _isBusy = false;
      _problem = problem;
    });
  }

  Future<String?> _join(String invitation) async =>
      switch (await widget.service.join(invitation)) {
        InviteJoin.joined => null,
        InviteJoin.notFound => _notFound,
        InviteJoin.taken => _taken,
      };

  Future<String?> _skip() async {
    await widget.service.start();
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = widget.theme;
    final type = AppType.of(context);
    final problem = _problem;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: InviteStageIcon(
                stage: InviteStage.fruit,
                theme: theme,
                size: 48,
              ),
            ),
            const SizedBox(height: 12),
            Semantics(
              header: true,
              child: Text(
                'Вас кто-то пригласил?',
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
              'Если вы пришли по\u00A0ссылке друга, нажмите «Вставить». '
              'Тогда ваши люди продолжат и\u00A0его ветвь. Имён никто '
              'не\u00A0увидит.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: type.callout,
                height: 1.4,
                color: theme.secondaryTextColor,
              ),
            ),
            if (problem != null) ...[
              const SizedBox(height: 14),
              Semantics(
                liveRegion: true,
                child: Text(
                  problem,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: type.callout,
                    height: 1.4,
                    fontWeight: FontWeight.w600,
                    color: theme.textColor,
                  ),
                ),
              ),
            ] else if (!_canPaste) ...[
              const SizedBox(height: 14),
              Text(
                _nothingToPaste,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: type.caption,
                  height: 1.4,
                  color: theme.secondaryTextColor,
                ),
              ),
            ],
            const SizedBox(height: 20),
            AbsorbPointer(
              absorbing: _isBusy,
              child: SizedBox(
                height: math.max(50, type.callout * 3),
                child: SystemPasteButton(
                  backgroundColor: theme.primaryColor,
                  foregroundColor: theme.onPrimaryColor,
                  onPaste: (text) {
                    if (!_isBusy) unawaited(_run(() => _join(text)));
                  },
                ),
              ),
            ),
            const SizedBox(height: 4),
            TextButton(
              onPressed: _isBusy ? null : () => _run(_skip),
              style: TextButton.styleFrom(
                foregroundColor: theme.primaryColor,
                minimumSize: const Size.fromHeight(48),
              ),
              child: Text(
                'Пропустить',
                style: TextStyle(fontSize: type.callout),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
