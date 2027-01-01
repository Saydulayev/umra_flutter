import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../models/app_theme.dart';
import '../models/invite_tree.dart';
import '../providers/theme_provider.dart';
import '../services/invite_service.dart';
import '../services/play_invitation.dart';
import '../theme/app_type.dart';
import '../utils/app_logger.dart';
import '../utils/platform_icons.dart';
import '../utils/responsive_metrics.dart';
import '../utils/short_count.dart';
import '../widgets/app_card.dart';
import '../widgets/common/confirm_dialog.dart';
import '../widgets/invite_consent_sheet.dart';
import '../widgets/invite_question_sheet.dart';
import '../widgets/invite_share_sheet.dart';
import '../widgets/invite_tree/tree_layout_store.dart';
import '../widgets/invite_tree_view.dart';

/// Дерево людей, которые узнали о приложении от пользователя.
///
/// Функция ещё не выпущена: в release-сборке входа на этот экран нет, см.
/// HomeScreen.
class InviteTreeScreen extends StatefulWidget {
  /// Связь с сервером; в тестах подменяется.
  final InviteService Function()? createService;

  const InviteTreeScreen({super.key, this.createService});

  @override
  State<InviteTreeScreen> createState() => _InviteTreeScreenState();
}

class _InviteTreeScreenState extends State<InviteTreeScreen>
    with WidgetsBindingObserver {
  /// Новых людей не ждут каждую секунду, а каждый запрос расходует дневной
  /// лимит базы.
  static const _refreshEvery = Duration(seconds: 30);

  final _store = InviteTreeLayoutStore();
  late final InviteService _service =
      widget.createService?.call() ??
      InviteService(server: InviteServer.current);

  InviteTree _tree = InviteTree.empty;

  /// Запись на устройстве прочитана. До этого дерева не видно: иначе на
  /// мгновение показалось бы пустое.
  bool _isLoaded = false;
  int? _selectedBranch;

  /// Что только что произошло на дереве. Держится несколько секунд.
  ({InviteStage stage, String text})? _news;
  Timer? _newsTimer;

  /// Дерево, каким его видели в прошлый раз, пока на экране новость о тех, кто
  /// пришёл с тех пор: следующие люди добавляются к этому же числу.
  InviteTree? _seen;

  Timer? _refreshTimer;
  bool _isRefreshing = false;
  bool _isOffline = false;
  bool _isErasing = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_load());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _refreshTimer?.cancel();
    _newsTimer?.cancel();
    super.dispose();
  }

  AppLocalizations get _l10n => AppLocalizations.of(context)!;

  // ─── Люди с сервера ───────────────────────────────────────────────────────

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!_isLoaded || _isErasing) return;
    if (state == AppLifecycleState.resumed) {
      _keepFresh();
    } else {
      _refreshTimer?.cancel();
    }
  }

  void _keepFresh() {
    _refreshTimer?.cancel();
    _refreshTimer = Timer.periodic(_refreshEvery, (_) => unawaited(_refresh()));
    unawaited(_refresh());
  }

  /// Показывает дерево, каким оно было в прошлый раз, и спрашивает новых людей.
  Future<void> _load() async {
    final saved = await _service.saved();
    if (!mounted) return;
    _newsTimer?.cancel();
    setState(() {
      _tree = saved ?? InviteTree.empty;
      _isLoaded = true;
      _selectedBranch = null;
      _news = null;
      _seen = null;
      _isOffline = false;
    });
    _keepFresh();
  }

  Future<void> _refresh() async {
    if (_isRefreshing) return;
    _isRefreshing = true;
    try {
      final next = await _service.refresh();
      if (!mounted || _isErasing) return;
      if (_isOffline) setState(() => _isOffline = false);
      final stayed = _tree.keeping(next);
      if (!identical(stayed, _tree)) {
        // Чьей-то почке вышел срок или дерева на сервере больше нет.
        setState(() {
          _tree = stayed;
          _seen = _seen?.keeping(next);
          if (stayed.nodes.every((n) => n.id != _selectedBranch)) {
            _selectedBranch = null;
          }
        });
      }
      if (next.installed != _tree.installed ||
          next.nodes.length != _tree.nodes.length) {
        _update(next);
      }
    } on Exception catch (error) {
      AppLogger.e('Сервер приглашений не ответил', error);
      if (mounted && !_isOffline) setState(() => _isOffline = true);
    } finally {
      _isRefreshing = false;
    }
  }

  /// Личная ссылка. Появляется, когда человек первый раз решил поделиться и
  /// согласился на это; без согласия ссылка обычная. `null` — передумал или
  /// нет связи.
  Future<Uri?> _linkToShare() async {
    final service = _service;
    if (service.link == null) {
      final theme = Provider.of<ThemeProvider>(
        context,
        listen: false,
      ).selectedTheme;
      final consent = await askInviteConsent(context, theme: theme);
      if (consent == InviteConsent.plainLink) return service.plainLink;
      if (consent == null || !mounted) return null;
      if (defaultTargetPlatform == TargetPlatform.iOS) {
        await askWhoInvited(context, service: service, theme: theme);
        if (mounted) setState(() {});
      } else {
        try {
          // Google Play сам передаёт приглашение. Если его нет или по нему уже
          // делится другой человек, дерево начинается с самого начала.
          final code = await PlayInvitation().code();
          final isJoined =
              code != null &&
              await service.joinByCode(code) == InviteJoin.joined;
          if (!isJoined) await service.start();
          // Теперь дерево есть, и внизу появляется кнопка удаления.
          if (mounted) setState(() {});
        } on Exception catch (error) {
          AppLogger.e('Личная ссылка не создана', error);
          if (mounted) _say(_l10n.inviteNoConnection);
        }
      }
    }
    return service.link;
  }

  Future<void> _share() async {
    final link = await _linkToShare();
    if (link == null || !mounted) return;
    final theme = Provider.of<ThemeProvider>(
      context,
      listen: false,
    ).selectedTheme;
    await showInviteShareSheet(context, link: link, theme: theme);
  }

  /// Удаляет дерево с сервера и с телефона.
  Future<void> _erase() async {
    final isSure = await showConfirmDialog(
      context,
      title: _l10n.inviteEraseTitle,
      message: _l10n.inviteEraseBody,
      actionLabel: _l10n.inviteEraseConfirm,
    );
    if (!isSure || !mounted) return;
    _refreshTimer?.cancel();
    setState(() => _isErasing = true);
    try {
      await _service.erase();
      await _store.clear();
      if (!mounted) return;
      await _load();
      if (mounted) _say(_l10n.inviteErased);
    } on Exception catch (error) {
      AppLogger.e('Дерево не удалено', error);
      if (!mounted) return;
      _say(_l10n.inviteEraseFailed);
      _keepFresh();
    } finally {
      if (mounted) setState(() => _isErasing = false);
    }
  }

  void _say(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(text), duration: const Duration(seconds: 3)),
      );
  }

  /// Показывает новое дерево и одной строкой говорит, что изменилось.
  void _update(InviteTree next) => _tell(since: _seen ?? _tree, next: next);

  /// Пока экран был закрыт, на дереве появились новые люди.
  void _tellGrownSince(InviteTree seen) {
    _seen = seen;
    _tell(since: seen, next: _tree);
  }

  void _tell({required InviteTree since, required InviteTree next}) {
    final grown = next.installed - since.installed;
    final opened = next.nodes.length - since.nodes.length;
    // После предела рисунок не меняется: «дерево выросло» было бы неправдой.
    final isDrawn = _drawnLeaves(next) - _drawnLeaves(since) == grown;
    final link = next.nodes.last;
    setState(() {
      _news = grown > 0
          ? (
              stage: InviteStage.leaf,
              text: isDrawn
                  ? _l10n.inviteTreeGrown(_added(grown))
                  : _l10n.inviteTreeMoreDownloads(_added(grown)),
            )
          : (
              stage: InviteStage.bud,
              text: opened > 1
                  ? _l10n.inviteTreeLinkOpenings(_added(opened))
                  : link.parentId == null
                  ? _l10n.inviteTreeLinkOpened
                  : _l10n.inviteTreeFriendLinkOpened,
            );
      _tree = next;
      _selectedBranch = null;
    });
    _newsTimer?.cancel();
    _newsTimer = Timer(const Duration(seconds: 5), () {
      setState(() => _news = null);
      _seen = null;
    });
  }

  /// Сколько листьев помещается на рисунке.
  int _drawnLeaves(InviteTree tree) =>
      tree.firstPeople(InviteTreeView.maxPeople).installed;

  @override
  Widget build(BuildContext context) {
    final theme = Provider.of<ThemeProvider>(context).selectedTheme;
    final metrics = ResponsiveMetrics.of(context);
    final type = AppType.of(context);
    final tree = _tree;

    return Scaffold(
      backgroundColor: theme.backgroundColor,
      appBar: AppBar(
        title: Text(
          _l10n.inviteTreeTitle,
          style: TextStyle(fontWeight: FontWeight.w600, color: theme.textColor),
        ),
        backgroundColor: theme.backgroundColor,
        elevation: 0,
        iconTheme: IconThemeData(color: theme.primaryColor),
      ),
      body: !_isLoaded
          ? null
          : SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                metrics.listScreenHPad,
                8,
                metrics.listScreenHPad,
                MediaQuery.of(context).viewPadding.bottom + 24,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: metrics.contentMaxWidth,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 4),
                      _titleBlock(theme, type),
                      const SizedBox(height: 8),
                      _caption(theme, type),
                      const SizedBox(height: 4),
                      InviteTreeView(
                        store: _store,
                        tree: tree,
                        theme: theme,
                        selectedBranch: _selectedBranch,
                        onBranchSelected: (branch) =>
                            setState(() => _selectedBranch = branch),
                        semanticsLabel: _l10n.inviteTreeDescription(
                          tree.installed,
                          tree.waiting,
                          tree.shared,
                        ),
                        describeBranch: _aboutBranch,
                        onGrownSince: _tellGrownSince,
                      ),
                      if (tree.nodes.length > InviteTreeView.maxPeople) ...[
                        const SizedBox(height: 8),
                        Text(
                          _l10n.inviteTreeTooBig,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: type.caption,
                            height: 1.35,
                            color: theme.secondaryTextColor,
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),
                      _Stats(tree: tree, theme: theme),
                      if (_isOffline) _offlineButton(theme, type),
                      const SizedBox(height: 20),
                      _shareButton(theme, type),
                      const SizedBox(height: 20),
                      _Intention(theme: theme),
                      if (_service.link != null) ...[
                        const SizedBox(height: 8),
                        _eraseButton(theme, type),
                      ],
                    ],
                  ),
                ),
              ),
            ),
    );
  }

  /// Самые длинные числа: «99,9 тыс.» и «999 тыс.» переносятся по-разному.
  static const _widest = [99999, 999999];

  /// Занимает место самого большого из [variants], чтобы дерево не прыгало,
  /// когда текст над ним меняется.
  Widget _reserved({required List<Widget> variants, required Widget child}) =>
      Stack(
        alignment: Alignment.center,
        children: [
          for (final variant in variants)
            Visibility(
              visible: false,
              maintainSize: true,
              maintainState: true,
              maintainAnimation: true,
              child: ExcludeSemantics(child: variant),
            ),
          child,
        ],
      );

  Widget _titleBlock(AppTheme theme, AppType type) {
    Widget title(String text) => Text(
      text,
      textAlign: TextAlign.center,
      style: TextStyle(
        fontSize: type.scaled(22),
        fontWeight: FontWeight.w700,
        height: 1.25,
        color: theme.textColor,
      ),
    );
    // С крупным системным шрифтом заголовок переносится, а не сжимается:
    // иначе он стал бы мельче, чем просил человек.
    if (MediaQuery.textScalerOf(context).scale(10) >= 12) {
      return _reserved(
        variants: [for (final count in _widest) title(_came(count))],
        child: title(_title(_tree)),
      );
    }
    return _reserved(
      variants: [title('\n')],
      child: FittedBox(fit: BoxFit.scaleDown, child: title(_title(_tree))),
    );
  }

  String _title(InviteTree tree) {
    if (tree.nodes.isEmpty) return _l10n.inviteTreeEmpty;
    if (tree.installed == 0) {
      return _l10n.inviteTreeFirstBuds(tree.waiting);
    }
    if (tree.installed == 1) return _l10n.inviteTreeFirstLeaf;
    // Точного числа мы не знаем: считаем нажатия кнопки магазина, и один
    // человек может открыть ссылку в двух браузерах.
    return _came(tree.installed);
  }

  String _came(int count) => _l10n.inviteTreeCame(_forms(count), _short(count));

  /// Число, по которому выбирается склонение. Сокращённое склоняется как
  /// круглое: «12,5 тыс. человек», даже если на самом деле их 12 542.
  int _forms(int count) => math.min(count, 10000);

  String _short(int count) => shortCount(count, locale: _l10n.localeName);

  String _added(int count) => addedCount(count, locale: _l10n.localeName);

  /// Строка над деревом: новость, рассказ о выбранной ветви или подсказка.
  Widget _caption(AppTheme theme, AppType type) {
    final news = _news;
    final showsNews = _selectedBranch == null && news != null;
    final text = _subtitle();
    return Semantics(
      // О выбранной ветви VoiceOver уже рассказал у самого дерева.
      liveRegion: showsNews,
      child: _reserved(
        variants: [
          for (final text in [
            _l10n.inviteTreeSendHint,
            _l10n.inviteTreeTapHint,
            _l10n.inviteTreeBranchWaiting,
            _l10n.inviteTreeBranchStarting,
            for (final count in _widest)
              _l10n.inviteTreeBranchReached(_forms(count), _short(count)),
          ])
            _captionText(text, theme, type, isStrong: true),
          _newsChip(
            (stage: InviteStage.bud, text: _l10n.inviteTreeFriendLinkOpened),
            theme,
            type,
          ),
          _newsChip(
            (
              stage: InviteStage.leaf,
              text: _l10n.inviteTreeMoreDownloads(_added(888)),
            ),
            theme,
            type,
          ),
        ],
        child: AnimatedSwitcher(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 250),
          child: KeyedSubtree(
            key: ValueKey(showsNews ? news : text),
            child: showsNews
                ? _newsChip(news, theme, type)
                : _captionText(
                    text,
                    theme,
                    type,
                    isStrong: _selectedBranch != null,
                  ),
          ),
        ),
      ),
    );
  }

  Widget _captionText(
    String text,
    AppTheme theme,
    AppType type, {
    bool isStrong = false,
  }) => Text(
    text,
    textAlign: TextAlign.center,
    style: TextStyle(
      fontSize: type.callout,
      height: 1.25,
      fontWeight: isStrong ? FontWeight.w700 : FontWeight.w400,
      color: isStrong ? theme.textColor : theme.secondaryTextColor,
    ),
  );

  Widget _newsChip(
    ({InviteStage stage, String text}) news,
    AppTheme theme,
    AppType type,
  ) => Container(
    padding: const EdgeInsets.fromLTRB(12, 7, 16, 7),
    decoration: BoxDecoration(
      color: theme.lightBackgroundColor,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: theme.textColor.withValues(alpha: 0.10)),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        InviteStageIcon(stage: news.stage, theme: theme, size: 22),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            news.text,
            style: TextStyle(
              fontSize: type.callout,
              fontWeight: FontWeight.w700,
              height: 1.25,
              color: theme.textColor,
            ),
          ),
        ),
      ],
    ),
  );

  String _subtitle() {
    if (_tree.nodes.isEmpty) {
      return _l10n.inviteTreeSendHint;
    }
    final branch = _selectedBranch;
    if (branch == null) return _l10n.inviteTreeTapHint;
    final person = _tree.nodes.firstWhere((n) => n.id == branch);
    return _aboutBranch((
      id: branch,
      installed: person.installed,
      further: _tree.furtherInBranch(branch),
    ));
  }

  String _aboutBranch(InviteBranch branch) {
    if (!branch.installed) return _l10n.inviteTreeBranchWaiting;
    final further = branch.further;
    return further == 0
        ? _l10n.inviteTreeBranchStarting
        : _l10n.inviteTreeBranchReached(_forms(further), _short(further));
  }

  Widget _shareButton(AppTheme theme, AppType type) => ElevatedButton(
    onPressed: _share,
    style: ElevatedButton.styleFrom(
      backgroundColor: theme.primaryColor,
      foregroundColor: theme.onPrimaryColor,
      elevation: 0,
      padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(PlatformIcons.share, size: 20),
        const SizedBox(width: 10),
        Flexible(
          child: Text(
            _l10n.inviteTreeShareApp,
            style: TextStyle(
              fontSize: type.callout,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    ),
  );

  Widget _eraseButton(AppTheme theme, AppType type) => TextButton(
    onPressed: _isErasing ? null : _erase,
    style: TextButton.styleFrom(
      foregroundColor: theme.errorColor,
      minimumSize: const Size.fromHeight(48),
    ),
    child: _isErasing
        ? SizedBox.square(
            dimension: 20,
            child: CircularProgressIndicator.adaptive(
              strokeWidth: 2,
              semanticsLabel: _l10n.inviteEraseButton,
            ),
          )
        : Text(
            _l10n.inviteEraseButton,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: type.callout),
          ),
  );

  /// Сервер не ответил: на экране дерево, каким оно было в прошлый раз.
  Widget _offlineButton(AppTheme theme, AppType type) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: TextButton(
      onPressed: _refresh,
      style: TextButton.styleFrom(
        foregroundColor: theme.secondaryTextColor,
        minimumSize: const Size.fromHeight(44),
      ),
      child: Text(
        _l10n.inviteNoConnection,
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: type.caption),
      ),
    ),
  );
}

/// Ради чего делиться. Награду приложение не считает и от себя не обещает:
/// о ней говорит только хадис.
///
/// Переводы хадиса, кроме русского, взяты дословно из HadeethEnc (№ 5354).
/// Перед выпуском хадис, переводы и слова о намерении должен проверить
/// знающий человек.
class _Intention extends StatelessWidget {
  final AppTheme theme;

  const _Intention({required this.theme});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final type = AppType.of(context);
    Widget line(String text) => Text(
      text,
      textAlign: TextAlign.center,
      style: TextStyle(
        fontSize: type.caption,
        height: 1.4,
        color: theme.secondaryTextColor,
      ),
    );
    return AppCard(
      theme: theme,
      cornerRadius: ResponsiveMetrics.of(context).primaryCardRadius,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            MergeSemantics(
              child: Column(
                children: [
                  Text(
                    l10n.inviteTreeHadith,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: type.callout,
                      fontWeight: FontWeight.w600,
                      height: 1.35,
                      color: theme.textColor,
                    ),
                  ),
                  const SizedBox(height: 6),
                  line(l10n.inviteTreeHadithSource),
                ],
              ),
            ),
            const SizedBox(height: 14),
            line(l10n.inviteTreeIntention),
            const SizedBox(height: 10),
            line(l10n.inviteTreePrivacy),
          ],
        ),
      ),
    );
  }
}

/// Три числа под деревом. Значок — та же почка, лист или плод, что и на
/// рисунке, поэтому отдельная легенда не нужна.
class _Stats extends StatelessWidget {
  final InviteTree tree;
  final AppTheme theme;

  const _Stats({required this.tree, required this.theme});

  /// «22,9 тыс.» не помещается в столбец крупно. Мельче становятся все три
  /// числа сразу, чтобы они оставались одного размера.
  bool get _hasLongNumbers => math.max(tree.installed, tree.waiting) >= 10000;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final items = [
      (tree.waiting, l10n.inviteTreeViewed, InviteStage.bud),
      (tree.installed, l10n.inviteTreeDownloaded, InviteStage.leaf),
      (tree.shared, l10n.inviteTreeShared, InviteStage.fruit),
    ];
    // С крупным системным шрифтом три столбца не помещаются: ставим строками.
    final isLarge = MediaQuery.textScalerOf(context).scale(10) >= 12;
    return AppCard(
      theme: theme,
      cornerRadius: ResponsiveMetrics.of(context).primaryCardRadius,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        child: isLarge
            ? Column(
                children: [
                  for (final (value, label, stage) in items)
                    _line(context, value, label, stage),
                ],
              )
            : Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final (value, label, stage) in items)
                    Expanded(child: _column(context, value, label, stage)),
                ],
              ),
      ),
    );
  }

  Widget _number(BuildContext context, int value, InviteStage stage) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      InviteStageIcon(stage: stage, theme: theme),
      const SizedBox(width: 6),
      Text(
        shortCount(value, locale: AppLocalizations.of(context)!.localeName),
        style: TextStyle(
          fontSize: AppType.of(context).scaled(_hasLongNumbers ? 18 : 24),
          fontWeight: FontWeight.w700,
          color: theme.textColor,
        ),
      ),
    ],
  );

  /// На слух значка не видно, поэтому VoiceOver читает подпись целиком.
  static String _spoken(AppLocalizations l10n, InviteStage stage) =>
      switch (stage) {
        InviteStage.bud => l10n.inviteTreeViewedFull,
        InviteStage.leaf => l10n.inviteTreeDownloadedFull,
        InviteStage.fruit => l10n.inviteTreeSharedFull,
      };

  Widget _label(BuildContext context, String label, InviteStage stage) => Text(
    label,
    semanticsLabel: _spoken(AppLocalizations.of(context)!, stage),
    style: TextStyle(
      fontSize: AppType.of(context).caption,
      height: 1.2,
      color: theme.secondaryTextColor,
    ),
  );

  Widget _column(
    BuildContext context,
    int value,
    String label,
    InviteStage stage,
  ) => MergeSemantics(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 3),
      child: Column(
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: _number(context, value, stage),
          ),
          const SizedBox(height: 3),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: _label(context, label, stage),
          ),
        ],
      ),
    ),
  );

  Widget _line(
    BuildContext context,
    int value,
    String label,
    InviteStage stage,
  ) => MergeSemantics(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      child: LayoutBuilder(
        builder: (context, constraints) => Row(
          children: [
            // Длинное число не должно вытеснить подпись.
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: constraints.maxWidth * 0.5),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: _number(context, value, stage),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(child: _label(context, label, stage)),
          ],
        ),
      ),
    ),
  );
}
