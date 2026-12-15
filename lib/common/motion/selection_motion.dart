import 'package:PiliPlus/common/motion/motion_policy.dart';
import 'package:PiliPlus/common/motion/motion_tokens.dart';
import 'package:PiliPlus/common/motion/spring_controller.dart';
import 'package:material_ui/material_ui.dart';

/// One physical position for an indicator, icon emphasis and content reveal.
/// Selection semantics remain immediate; the reveal tracks the same spring
/// without another timer. A retarget inherits both velocity and reveal state.
class RevSelectionMotion extends ChangeNotifier {
  RevSelectionMotion({required TickerProvider vsync, required int index})
    : _target = index,
      _spring = RevSpringController(vsync: vsync, value: index.toDouble()) {
    _spring.listenable.addListener(notifyListeners);
  }

  final RevSpringController _spring;
  int _target;
  double _startReveal = 1;
  double _startDistance = 0;

  int get target => _target;
  double get position => _spring.value;
  bool get isAnimating => _spring.isAnimating;

  double get reveal {
    if (_startDistance <= .001) return 1;
    final remaining = (position - _target).abs();
    final t = (1 - remaining / _startDistance).clamp(0.0, 1.0).toDouble();
    return _startReveal + (1 - _startReveal) * t;
  }

  void select(int index, {required bool reduceMotion}) {
    if (reduceMotion) {
      follow(index.toDouble(), index);
      return;
    }
    if (index == _target) return;
    final startingReveal = isAnimating ? reveal : 0.0;
    _target = index;
    _startReveal = startingReveal;
    _startDistance = (position - index).abs();
    _spring.settleTo(index.toDouble(), spec: RevMotionTokens.navigation);
    notifyListeners();
  }

  /// Direct manipulation (horizontal channel swipe) owns the position.
  /// A live swipe needs no independent content fade.
  void follow(double value, int index) {
    if (_target == index && position == value &&
        _startDistance == 0 && !isAnimating) {
      return;
    }
    _target = index;
    _startDistance = 0;
    _startReveal = 1;
    _spring.jumpTo(value);
  }

  @override
  void dispose() {
    _spring.listenable.removeListener(notifyListeners);
    _spring.dispose();
    super.dispose();
  }
}

class RevSelectionHost extends StatefulWidget {
  const RevSelectionHost({
    super.key,
    required this.selectedIndex,
    required this.builder,
  });

  final int selectedIndex;
  final Widget Function(BuildContext, RevSelectionMotion) builder;

  @override
  State<RevSelectionHost> createState() => _RevSelectionHostState();
}

class _RevSelectionHostState extends State<RevSelectionHost>
    with SingleTickerProviderStateMixin {
  late final RevSelectionMotion _motion;
  late RevMotionPolicy _policy;

  @override
  void initState() {
    super.initState();
    _motion = RevSelectionMotion(vsync: this, index: widget.selectedIndex);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _policy = RevMotionPolicy.of(context);
    if (_policy.reduceMotion) {
      _motion.follow(widget.selectedIndex.toDouble(), widget.selectedIndex);
    }
  }

  @override
  void didUpdateWidget(covariant RevSelectionHost oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selectedIndex != oldWidget.selectedIndex) {
      _motion.select(widget.selectedIndex, reduceMotion: _policy.reduceMotion);
    }
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _motion);

  @override
  void dispose() {
    _motion.dispose();
    super.dispose();
  }
}

/// Channel taps use the physical indicator/reveal; existing TabBarView drag
/// recognizers still own actual horizontal swipes. No new competing gesture.
class RevChannelMotionHost extends StatefulWidget {
  const RevChannelMotionHost({
    super.key,
    required this.controller,
    required this.builder,
  });

  final TabController controller;
  final Widget Function(
    BuildContext, RevSelectionMotion, ValueChanged<int>,
  ) builder;

  @override
  State<RevChannelMotionHost> createState() => _RevChannelMotionHostState();
}

class _RevChannelMotionHostState extends State<RevChannelMotionHost>
    with SingleTickerProviderStateMixin {
  late final RevSelectionMotion _motion;
  late RevMotionPolicy _policy;
  bool _selecting = false;

  @override
  void initState() {
    super.initState();
    _motion = RevSelectionMotion(vsync: this, index: widget.controller.index);
    _attach(widget.controller);
  }

  void _attach(TabController controller) {
    controller.addListener(_sync);
    controller.animation?.addListener(_sync);
  }

  void _detach(TabController controller) {
    controller.removeListener(_sync);
    controller.animation?.removeListener(_sync);
  }

  void _sync() {
    if (_selecting) return;
    final controller = widget.controller;
    final value = controller.animation?.value ?? controller.index.toDouble();
    // TabBarView may report the final zero offset after a direct jump.
    // It must not cancel the independent visual spring for the tap.
    if (_motion.target == controller.index &&
        (value - controller.index).abs() < .001 &&
        _motion.isAnimating) {
      return;
    }
    _motion.follow(value, controller.index);
  }

  void _select(int index) {
    if (index == widget.controller.index) return;
    _selecting = true;
    try {
      _motion.select(index, reduceMotion: _policy.reduceMotion);
      widget.controller.animateTo(index, duration: Duration.zero);
    } finally {
      _selecting = false;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _policy = RevMotionPolicy.of(context);
    if (_policy.reduceMotion) {
      _motion.follow(widget.controller.index.toDouble(), widget.controller.index);
    }
  }

  @override
  void didUpdateWidget(covariant RevChannelMotionHost oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      _detach(oldWidget.controller);
      _motion.follow(widget.controller.index.toDouble(), widget.controller.index);
      _attach(widget.controller);
    }
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _motion, _select);

  @override
  void dispose() {
    _detach(widget.controller);
    _motion.dispose();
    super.dispose();
  }
}
