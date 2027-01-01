import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../models/app_theme.dart';
import '../models/invite_tree.dart';
import 'invite_tree/tree_layout.dart';
import 'invite_tree/tree_layout_store.dart';
import 'invite_tree/tree_motion.dart';
import 'invite_tree/tree_painter.dart';
import 'invite_tree/tree_shapes.dart';

/// Значок стадии для чисел под деревом: та же почка, лист или плод.
class InviteStageIcon extends StatelessWidget {
  final InviteStage stage;
  final AppTheme theme;
  final double size;

  const InviteStageIcon({
    super.key,
    required this.stage,
    required this.theme,
    this.size = 26,
  });

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: _StageIconPainter(stage, InviteTreePalette.of(theme)),
  );
}

class _StageIconPainter extends CustomPainter {
  final InviteStage stage;
  final InviteTreePalette palette;

  const _StageIconPainter(this.stage, this.palette);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 28);
    switch (stage) {
      case InviteStage.bud:
        _stalk(canvas, const Offset(12, 27), const Offset(12.8, 21));
        TreeShapes.budOrLeaf(
          canvas,
          palette,
          base: const Offset(12.6, 22),
          direction: const Offset(0.301, -0.954),
          leafLength: 20,
          budLength: 18,
          open: 0,
        );
      case InviteStage.leaf:
        _stalk(canvas, const Offset(9.4, 26.8), const Offset(10.6, 23.5));
        TreeShapes.budOrLeaf(
          canvas,
          palette,
          base: const Offset(10.2, 25),
          direction: const Offset(0.42, -0.907),
          leafLength: 25,
          budLength: 12,
          open: 1,
        );
      case InviteStage.fruit:
        TreeShapes.fruit(
          canvas,
          palette,
          base: const Offset(14, 1.5),
          radius: 8.2,
        );
    }
  }

  void _stalk(Canvas canvas, Offset from, Offset to) => TreeShapes.stroke(
    canvas,
    Path()
      ..moveTo(from.dx, from.dy)
      ..lineTo(to.dx, to.dy),
    palette.bark,
    1.8,
  );

  @override
  bool shouldRepaint(_StageIconPainter oldDelegate) =>
      oldDelegate.stage != stage || oldDelegate.palette != palette;
}

/// Дерево приглашений. Целиком вырастает один раз, дальше показывает только
/// новых людей — и тех, кто пришёл, пока экран был закрыт; прежние листья не
/// прыгают.
///
/// Для другого дерева дайте виджету другой `key`.
class InviteTreeView extends StatefulWidget {
  /// Рисуем не больше стольких людей: дальше листья слипаются. Остальные видны
  /// в числах под деревом.
  static const int maxPeople = 350;

  final InviteTree tree;
  final AppTheme theme;
  final int? selectedBranch;
  final ValueChanged<int?> onBranchSelected;
  final String semanticsLabel;

  /// Рассказ о ветви для VoiceOver и TalkBack.
  final String Function(InviteBranch branch) describeBranch;

  /// Где помнить, каким дерево видели в последний раз. Без него дерево при
  /// каждом открытии вырастает целиком.
  final InviteTreeLayoutStore? store;

  /// Пока экран был закрыт, пришли люди. Передаёт дерево, каким его видели.
  final ValueChanged<InviteTree>? onGrownSince;

  const InviteTreeView({
    super.key,
    required this.tree,
    required this.theme,
    required this.selectedBranch,
    required this.onBranchSelected,
    required this.semanticsLabel,
    required this.describeBranch,
    this.store,
    this.onGrownSince,
  });

  @override
  State<InviteTreeView> createState() => InviteTreeViewState();
}

@visibleForTesting
class InviteTreeViewState extends State<InviteTreeView>
    with TickerProviderStateMixin {
  late final _motionTime = AnimationController(vsync: this)
    ..addStatusListener((status) {
      if (status == AnimationStatus.completed) _settle();
    });
  late final _selectionTime = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 250),
    value: 1,
  );
  late final _windTime = AnimationController(vsync: this, duration: _windLasts);

  /// Ветер поднимается, когда дерево выросло, и сам затихает: иначе экран
  /// перерисовывался бы всё время, пока открыт.
  static const _windLasts = Duration(seconds: 10);

  final _pictures = TreePictures();
  TreeLayout? _layout;
  TreeMotion? _motion;

  /// Какими были ветви, когда выбор изменился.
  Map<int, double> _dimFrom = const {};
  Map<int, double> _highlightFrom = const {};
  int? _selected;

  List<InviteBranch>? _branches;
  int _request = 0;
  bool _calm = false;

  /// Раскладка, к которой пришло или идёт дерево.
  @visibleForTesting
  TreeLayout? get layout => _layout;

  /// Сколько прежнее дерево стоит перед тем, как показать новых людей: экран
  /// успевает открыться, а человек — узнать своё дерево.
  static const double _recognition = 700;
  double _delay = 0;

  /// Время анимации; до её начала — отрицательное.
  double get _ms {
    final motion = _motion;
    return motion == null
        ? 0
        : _motionTime.value * (motion.duration + _delay) - _delay;
  }

  @override
  void initState() {
    super.initState();
    _selected = widget.selectedBranch;
    unawaited(_load());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _calm = MediaQuery.disableAnimationsOf(context);
    if (_calm) {
      _motion = null;
      _motionTime.stop();
      _windTime.reset();
      _selectionTime.value = 1;
    }
  }

  @override
  void didUpdateWidget(InviteTreeView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.theme != widget.theme) _pictures.clear();
    if (oldWidget.selectedBranch != widget.selectedBranch) _select();
    if (!identical(oldWidget.tree, widget.tree)) {
      _branches = null;
      unawaited(_load());
    }
  }

  @override
  void dispose() {
    _motionTime.dispose();
    _selectionTime.dispose();
    _windTime.dispose();
    _pictures.clear();
    super.dispose();
  }

  Future<void> _load() async {
    final request = ++_request;
    final previous = _layout;
    final tree = widget.tree.firstPeople(InviteTreeView.maxPeople);
    final saved = previous == null ? await widget.store?.read() : null;
    final (:layout, :seen, :seenCount) = await layoutInviteTree(
      tree,
      previous: previous,
      saved: saved,
    );
    // Пока считали, экран могли закрыть или дерево снова изменилось.
    if (!mounted || request != _request) return;
    setState(() => _show(layout, seen: seen));
    if (_motion == null) _remember();
    // Сколько человек не поместилось на прежний рисунок, запись не знает.
    if (seen != null &&
        seenCount < InviteTreeView.maxPeople &&
        _hasNews(seen.tree, layout.tree)) {
      widget.onGrownSince?.call(seen.tree);
    }
  }

  /// Запоминает дерево, когда всё новое уже показано: если экран закрыли
  /// раньше, в следующий раз новых людей покажем снова.
  void _remember() {
    final layout = _layout;
    if (layout != null) unawaited(widget.store?.write(layout));
  }

  /// Кто-то пришёл или скачал приложение. Исчезнувшая почка — не новость.
  static bool _hasNews(InviteTree before, InviteTree after) =>
      before.keeping(after).nodes.length != after.nodes.length ||
      before.installed != after.installed;

  void _show(TreeLayout next, {TreeLayout? seen}) {
    final before = _layout ?? seen;
    // Новое событие начинается с того, что сейчас видно на экране.
    final visible =
        _motion?.layoutAt(_ms) ??
        (_windTime.isAnimating ? before?.swayed(_swayOf) : before);
    _layout = next;
    _pictures.clear();
    _windTime.reset();
    if (_calm) return;
    if (seen != null && !_hasNews(seen.tree, next.tree)) {
      _windTime.forward(from: 0);
      return;
    }

    final motion =
        before == null ||
            visible == null ||
            !before.keeping(next.tree).isStartOf(next.tree)
        ? TreeGrowth(next)
        : TreeChange(
            before: before,
            from: visible,
            to: next,
            running: _motion,
            runningMs: _ms,
          );
    _motion = motion;
    _delay = seen == null ? 0 : _recognition;
    _motionTime
      ..duration = Duration(milliseconds: (motion.duration + _delay).round())
      ..forward(from: 0);
  }

  void _settle() {
    setState(() => _motion = null);
    _windTime.forward(from: 0);
    _remember();
  }

  void _select() {
    final branches = {
      for (final twig in _layout?.people ?? const <TreeTwig>[]) twig.branch!,
    };
    _dimFrom = {for (final b in branches) b: _dimOf(b)};
    _highlightFrom = {for (final b in branches) b: _highlightOf(b)};
    _selected = widget.selectedBranch;
    _pictures.clear();
    if (_calm) return;
    _selectionTime.forward(from: 0);
  }

  double _dimOf(int branch) => _fade(
    _dimFrom[branch] ?? 0,
    _selected == null || _selected == branch ? 0 : 1,
  );

  double _highlightOf(int branch) =>
      _fade(_highlightFrom[branch] ?? 0, _selected == branch ? 1 : 0);

  double _fade(double from, double to) =>
      from +
      (to - from) * Curves.easeInOutCubic.transform(_selectionTime.value);

  /// Наклон части кроны [group]: у каждой ветви свой ритм.
  double _swayOf(int group) {
    final seconds = _windTime.value * _windLasts.inSeconds;
    final strength =
        Curves.easeInOutSine.transform((seconds / 1.5).clamp(0.0, 1.0)) *
        Curves.easeInOutSine.transform(
          ((_windLasts.inSeconds - seconds) / 3).clamp(0.0, 1.0),
        );
    final phase = group * 1.7;
    return strength *
        0.014 *
        (math.sin(seconds * 2 * math.pi / 5 + phase) +
            0.35 * math.sin(seconds * 2 * math.pi / 3.1 + phase * 2));
  }

  void _tap(Offset position, double width) {
    final layout = _layout;
    if (layout == null) return;
    // Ветвь определяем сразу, по тому, что сейчас под пальцем: во время
    // события дерево может быть приближено.
    final camera = _motion?.cameraAt(_ms) ?? TreeCamera.home;
    final visible = _motion?.layoutAt(_ms) ?? layout;
    final scale = width / TreeLayout.size.width;
    final point = camera.toTree(position / scale);
    int? branch;
    double nearest = 34 / camera.zoom;
    for (final twig in visible.people) {
      final distance = math.min(
        (twig.tip - point).distance,
        (twig.curve.d - point).distance,
      );
      if (distance < nearest) {
        nearest = distance;
        branch = twig.branch;
      }
    }
    widget.onBranchSelected(branch == widget.selectedBranch ? null : branch);
  }

  /// Ветви, которые есть на рисунке: остальные подсветить нельзя.
  List<InviteBranch> _drawnBranches() {
    final drawn = {
      for (final node in widget.tree.nodes.take(InviteTreeView.maxPeople))
        if (node.parentId == null) node.id,
    };
    return [
      for (final branch in widget.tree.branches)
        if (drawn.contains(branch.id)) branch,
    ];
  }

  /// Незрячий не может нажать на ветвь, поэтому для него дерево — один
  /// переключатель: смахивание вверх или вниз выбирает соседнюю ветвь.
  Widget _accessible({required Widget child}) {
    final l10n = AppLocalizations.of(context)!;
    final branches = _branches ??= _drawnBranches();
    final current = branches.indexWhere((b) => b.id == widget.selectedBranch);
    // Перед первой ветвью — дерево целиком, когда ни одна не выбрана.
    String describe(int index) => index < 0
        ? l10n.inviteTreeNoBranch
        : l10n.inviteTreeBranchPosition(
            index + 1,
            branches.length,
            widget.describeBranch(branches[index]),
          );
    final hasNext = current + 1 < branches.length;
    final hasPrevious = current >= 0;
    return Semantics(
      label: widget.semanticsLabel,
      image: true,
      hint: branches.isEmpty ? null : l10n.inviteTreeBranchHint,
      value: branches.isEmpty ? null : describe(current),
      increasedValue: hasNext ? describe(current + 1) : null,
      onIncrease: hasNext
          ? () => widget.onBranchSelected(branches[current + 1].id)
          : null,
      decreasedValue: hasPrevious ? describe(current - 1) : null,
      onDecrease: hasPrevious
          ? () => widget.onBranchSelected(
              current == 0 ? null : branches[current - 1].id,
            )
          : null,
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) => _accessible(
    child: AspectRatio(
      aspectRatio: TreeLayout.size.aspectRatio,
      child: LayoutBuilder(
        builder: (context, constraints) => GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onTapUp: (details) =>
              _tap(details.localPosition, constraints.maxWidth),
          child: RepaintBoundary(
            child: AnimatedBuilder(
              animation: Listenable.merge([
                _motionTime,
                _selectionTime,
                _windTime,
              ]),
              builder: (context, _) => _frame(),
            ),
          ),
        ),
      ),
    ),
  );

  Widget _frame() {
    final layout = _layout;
    if (layout == null) return const SizedBox.expand();
    final motion = _motion;
    final isStill = motion == null && !_selectionTime.isAnimating;
    return CustomPaint(
      size: Size.infinite,
      painter: InviteTreePainter(
        layout: motion?.layoutAt(_ms) ?? layout,
        palette: InviteTreePalette.of(widget.theme),
        motion: motion,
        ms: _ms,
        dimOf: _dimOf,
        highlightOf: _highlightOf,
        sway: _windTime.isAnimating ? _swayOf : null,
        pictures: isStill ? _pictures : null,
      ),
    );
  }
}
