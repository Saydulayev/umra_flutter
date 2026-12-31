import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/cupertino.dart' show CupertinoSlidingSegmentedControl;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/app_theme.dart';
import '../models/invite_tree.dart';
import '../providers/theme_provider.dart';
import '../theme/app_type.dart';
import '../utils/platform_icons.dart';
import '../utils/responsive_metrics.dart';
import '../utils/short_count.dart';
import '../widgets/app_card.dart';
import '../widgets/invite_tree/tree_layout_store.dart';
import '../widgets/invite_tree_view.dart';

/// МАКЕТ: дерево людей, которые узнали о приложении от пользователя.
///
/// Данные демонстрационные, ссылок и сервера пока нет. Тексты только на
/// русском — в l10n попадут, когда вид будет одобрен. В release-сборке
/// входа на этот экран нет (см. HomeScreen).
class InviteTreeScreen extends StatefulWidget {
  const InviteTreeScreen({super.key});

  @override
  State<InviteTreeScreen> createState() => _InviteTreeScreenState();
}

class _InviteTreeScreenState extends State<InviteTreeScreen> {
  static final Map<int, InviteTree> _demo = {
    0: InviteTree.empty,
    3: InviteTree.demo(direct: 2, further: 1, buds: 2),
    30: InviteTree.demo(direct: 8, further: 22, buds: 1, furtherBuds: 3),
    300: InviteTree.demo(direct: 18, further: 282, buds: 9, furtherBuds: 26),
    100000: InviteTree.demo(
      direct: 40,
      further: 99960,
      buds: 10,
      furtherBuds: 6190,
    ),
  };

  final _store = InviteTreeLayoutStore();
  final _random = math.Random();

  int _demoSize = 30;
  late InviteTree _tree = _demo[_demoSize]!;
  int? _selectedBranch;

  /// Что только что произошло на дереве. Держится несколько секунд.
  ({InviteStage stage, String text})? _news;
  Timer? _newsTimer;

  @override
  void dispose() {
    _newsTimer?.cancel();
    super.dispose();
  }

  /// Показывает новое дерево и одной строкой говорит, что изменилось.
  void _update(InviteTree next) {
    final grown = next.installed - _tree.installed;
    // После предела рисунок не меняется: «дерево выросло» было бы неправдой.
    final isDrawn = _drawnLeaves(next) - _drawnLeaves(_tree) == grown;
    final link = next.nodes.last;
    setState(() {
      _news = grown > 0
          ? (
              stage: InviteStage.leaf,
              text: isDrawn
                  ? 'Ваше дерево выросло: +${shortCount(grown)}'
                  : 'Приложение установили ещё: +${shortCount(grown)}',
            )
          : (
              stage: InviteStage.bud,
              text: link.parentId == null
                  ? 'Кто-то открыл вашу ссылку'
                  : _friendNews,
            );
      _tree = next;
      _selectedBranch = null;
    });
    _newsTimer?.cancel();
    _newsTimer = Timer(const Duration(seconds: 5), () {
      setState(() => _news = null);
    });
  }

  /// Сколько установивших помещается на рисунке.
  int _drawnLeaves(InviteTree tree) =>
      tree.firstPeople(InviteTreeView.maxPeople).installed;

  // ─── События макета ───────────────────────────────────────────────────────

  /// Чаще приглашают те, кто уже поделился.
  int? _randomHost(InviteTree tree) {
    final stages = tree.stages;
    final sharers = [
      for (final n in tree.nodes)
        if (stages[n.id] == InviteStage.fruit) n.id,
    ];
    final people = [
      for (final n in tree.nodes)
        if (n.installed) n.id,
    ];
    if (people.isEmpty || _random.nextDouble() < 0.2) return null;
    final hosts = sharers.isNotEmpty && _random.nextDouble() < 0.6
        ? sharers
        : people;
    return hosts[_random.nextInt(hosts.length)];
  }

  void _demoOpenLink() =>
      _update(_tree.adding(parentId: _randomHost(_tree), installed: false));

  void _demoInstall() {
    final waiting = _tree.nodes.where((n) => !n.installed);
    _update(
      waiting.isEmpty
          ? _tree.adding(parentId: _randomHost(_tree), installed: true)
          : _tree.installing(waiting.last.id),
    );
  }

  void _demoMany() {
    InviteTree tree = _tree;
    for (int i = 0; i < 15; i++) {
      tree = tree.adding(parentId: _randomHost(tree), installed: true);
    }
    _update(tree);
  }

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
          'Моё дерево',
          style: TextStyle(fontWeight: FontWeight.w600, color: theme.textColor),
        ),
        backgroundColor: theme.backgroundColor,
        elevation: 0,
        iconTheme: IconThemeData(color: theme.primaryColor),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          metrics.listScreenHPad,
          8,
          metrics.listScreenHPad,
          MediaQuery.of(context).viewPadding.bottom + 24,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: metrics.contentMaxWidth),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _demoSwitch(theme, type),
                const SizedBox(height: 20),
                _titleBlock(theme, type),
                const SizedBox(height: 8),
                _caption(theme, type),
                const SizedBox(height: 4),
                InviteTreeView(
                  key: ValueKey(_demoSize),
                  store: _store,
                  tree: tree,
                  theme: theme,
                  selectedBranch: _selectedBranch,
                  onBranchSelected: (branch) =>
                      setState(() => _selectedBranch = branch),
                  semanticsLabel:
                      'Дерево приглашений. Установили: ${tree.installed}, '
                      'ещё не установили: ${tree.waiting}, '
                      'поделились дальше: ${tree.shared}',
                ),
                if (tree.nodes.length > InviteTreeView.maxPeople) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Дерево стало таким большим, что\u00A0на\u00A0рисунке '
                    'видны не\u00A0все',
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
                const SizedBox(height: 20),
                _shareButton(theme, type),
                const SizedBox(height: 12),
                Text(
                  'Дерево видите только вы. В нём нет имён и контактов.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: type.caption,
                    height: 1.35,
                    color: theme.secondaryTextColor,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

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
        variants: [
          title('Приложение дошло\nне менее чем до 99,9 тыс. человек'),
        ],
        child: title(_title(_tree)),
      );
    }
    return _reserved(
      variants: [title('\n')],
      child: FittedBox(fit: BoxFit.scaleDown, child: title(_title(_tree))),
    );
  }

  String _title(InviteTree tree) {
    if (tree.nodes.isEmpty) return 'Ваше дерево\nждёт первой ветви';
    if (tree.installed == 0) {
      return tree.waiting == 1
          ? 'На вашем дереве\nпервая почка'
          : 'На вашем дереве\nпервые почки';
    }
    if (tree.installed == 1) return 'На вашем дереве\nпервый лист';
    return 'Приложение дошло\nне менее чем до ${_people(tree.installed)}';
  }

  /// Строка над деревом: новость, рассказ о выбранной ветви или подсказка.
  Widget _caption(AppTheme theme, AppType type) {
    final news = _news;
    final showsNews = _selectedBranch == null && news != null;
    final text = _subtitle();
    return Semantics(
      liveRegion: true,
      child: _reserved(
        variants: [
          _captionText(_inviteHint, theme, type),
          _captionText(_waitingHint, theme, type, isStrong: true),
          _newsChip((stage: InviteStage.bud, text: _friendNews), theme, type),
          _newsChip(
            (stage: InviteStage.leaf, text: 'Приложение установили ещё: +888'),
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

  static const _inviteHint =
      'Отправьте ссылку тому, кто собирается в\u00A0умру или\u00A0хадж';
  static const _waitingHint =
      'Здесь открыли ссылку, но ещё не установили приложение';
  static const _friendNews = 'Кто-то открыл ссылку друга';

  String _subtitle() {
    if (_tree.nodes.isEmpty) {
      return _inviteHint;
    }
    final branch = _selectedBranch;
    if (branch == null) return 'Нажмите на ветвь, чтобы узнать о ней';
    final person = _tree.nodes.firstWhere((n) => n.id == branch);
    if (!person.installed) {
      return _waitingHint;
    }
    final further = _tree.furtherInBranch(branch);
    return further == 0
        ? 'Эта ветвь только начинается'
        : 'Эта ветвь дошла ещё до ${_people(further)}';
  }

  /// Родительный падеж: «до 1 человека», «до 3 человек», «до 21 человека»,
  /// «до 10 тыс. человек».
  String _people(int count) {
    final single = count < 10000 && count % 10 == 1 && count % 100 != 11;
    return '${shortCount(count)} ${single ? 'человека' : 'человек'}';
  }

  Widget _shareButton(AppTheme theme, AppType type) => ElevatedButton(
    onPressed: () => ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Это макет: личной ссылки пока нет'),
          duration: Duration(seconds: 2),
        ),
      ),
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
            'Поделиться приложением',
            style: TextStyle(
              fontSize: type.callout,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    ),
  );

  Widget _demoSwitch(AppTheme theme, AppType type) => Column(
    children: [
      Text(
        'Только для макета: сколько человек',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: type.caption,
          color: theme.secondaryTextColor,
        ),
      ),
      const SizedBox(height: 8),
      SizedBox(
        width: double.infinity,
        child: CupertinoSlidingSegmentedControl<int>(
          groupValue: _demoSize,
          backgroundColor: theme.textColor.withValues(alpha: 0.08),
          thumbColor: theme.isDark
              ? const Color(0xFF3A3A3C)
              : theme.lightBackgroundColor,
          onValueChanged: (value) {
            if (value == null) return;
            setState(() {
              _demoSize = value;
              _tree = _demo[value]!;
              _selectedBranch = null;
              _news = null;
            });
          },
          children: {
            for (final size in _demo.keys)
              size: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    shortCount(size),
                    style: TextStyle(
                      fontSize: type.caption,
                      fontWeight: FontWeight.w600,
                      color: theme.textColor,
                    ),
                  ),
                ),
              ),
          },
        ),
      ),
      const SizedBox(height: 4),
      Wrap(
        alignment: WrapAlignment.center,
        children: [
          for (final (label, action) in [
            ('Открыли ссылку', _demoOpenLink),
            ('Установили', _demoInstall),
            ('Сразу 15', _demoMany),
          ])
            TextButton(
              onPressed: action,
              style: TextButton.styleFrom(
                foregroundColor: theme.primaryColor,
                minimumSize: const Size(44, 44),
                padding: const EdgeInsets.symmetric(horizontal: 10),
              ),
              child: Text(label, style: TextStyle(fontSize: type.caption)),
            ),
        ],
      ),
    ],
  );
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
    final items = [
      (tree.waiting, 'посмотрели', InviteStage.bud),
      (tree.installed, 'установили', InviteStage.leaf),
      (tree.shared, 'поделились', InviteStage.fruit),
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
        shortCount(value),
        style: TextStyle(
          fontSize: AppType.of(context).scaled(_hasLongNumbers ? 18 : 24),
          fontWeight: FontWeight.w700,
          color: theme.textColor,
        ),
      ),
    ],
  );

  /// На слух значка не видно, поэтому VoiceOver читает подпись целиком.
  static const _spoken = {
    InviteStage.bud: 'открыли ссылку, но ещё не установили',
    InviteStage.leaf: 'установили приложение',
    InviteStage.fruit: 'поделились дальше',
  };

  Widget _label(BuildContext context, String label, InviteStage stage) => Text(
    label,
    semanticsLabel: _spoken[stage],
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
