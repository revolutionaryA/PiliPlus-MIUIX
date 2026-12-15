import 'package:PiliPlus/common/widgets/view_safe_area.dart';
import 'package:material_ui/material_ui.dart';

class AppBarAni extends StatelessWidget {
  const AppBarAni({
    super.key,
    required this.child,
    required this.toolbarAnimCtr,
    required this.isTop,
    required this.isFullScreen,
    required this.removeSafeArea,
  });

  final Widget child;
  final AnimationController toolbarAnimCtr;
  final bool isTop;
  final bool isFullScreen;
  final bool removeSafeArea;

  static final _topPos = Tween<Offset>(
    begin: const Offset(0.0, -.12),
    end: Offset.zero,
  );

  static const _topDecoration = LinearGradient(
    begin: Alignment.bottomCenter,
    end: Alignment.topCenter,
    colors: <Color>[
      Color(0x26000000),
      Color(0xA6000000),
      Color(0xE6000000),
    ],
    stops: [0.0, 0.55, 1.0],
  );

  static final _bottomPos = Tween<Offset>(
    begin: const Offset(0, .12),
    end: Offset.zero,
  );

  static const _bottomDecoration = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: <Color>[
      Colors.transparent,
      Color(0xBF000000),
    ],
    tileMode: TileMode.mirror,
  );

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.disableAnimationsOf(context);
    final Animation<double> progress = reduced
        ? toolbarAnimCtr.drive(CurveTween(curve: const Threshold(.01)))
        : toolbarAnimCtr.drive(CurveTween(curve: Curves.easeOutCubic));
    return AnimatedBuilder(
      animation: progress,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: isTop ? _topDecoration : _bottomDecoration,
        ),
        child: removeSafeArea
            ? child
            : ViewSafeArea.only(
                left: isFullScreen,
                right: isFullScreen,
                child: child,
              ),
      ),
      builder: (context, child) => IgnorePointer(
        ignoring: progress.value <= .01,
        child: ExcludeSemantics(
          excluding: progress.value <= .01,
          child: FadeTransition(
            opacity: progress,
            child: SlideTransition(
              position: reduced
                  ? const AlwaysStoppedAnimation(Offset.zero)
                  : progress.drive(isTop ? _topPos : _bottomPos),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}
