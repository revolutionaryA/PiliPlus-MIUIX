// Miuix Flutter 移植版 - 按压反馈
// 源自 compose-miuix-ui/miuix 的 utils/Pressable.kt、MiuixIndication.kt 与 PressFeedback.kt。
// 用 Flutter 手势、键盘 Action、Semantics 与 spring 动画复刻按压交互。
// SPDX-License-Identifier: Apache-2.0

import 'package:material_ui/material_ui.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';

import '../theme/miuix_motion.dart';
import '../theme/miuix_theme.dart';

/// 按压视觉反馈类型。对应 Kotlin `PressFeedbackType`。
enum MiuixPressFeedbackType {
  /// 无反馈（仅按压遮罩）。
  none,

  /// 按下时轻微下沉缩放。
  sink,

  /// 按下时根据触点位置倾斜（3D）。
  tilt,
}

const double _kHoverAlphaDelta = 0.04;
const double _kFocusAlphaDelta = 0.06;
const double _kPressAlphaDelta = 0.055;

/// 复刻 Kotlin 端的 spring 规格，并调校为更轻盈跟手的极简阻尼曲线。
SpringDescription _pressEnterSpring() => folmeSpring(damping: 0.96, response: 0.18);
SpringDescription _pressExitSpring() =>
    folmeSpring(damping: 0.96, response: 0.24);
SpringDescription _hoverEnterSpring() => folmeSpring(damping: 1.0, response: 0.45);
SpringDescription _hoverExitSpring() =>
    folmeSpring(damping: 0.96, response: 0.20);

/// Miuix 风格的可按压容器。在子节点之上叠加一层半透明遮罩，按下/悬停/聚焦时
/// 通过 spring 驱动 alpha 变化，可选叠加 sink（下沉缩放）或 tilt（3D 倾斜）反馈。
///
/// 这是对 Kotlin 端 `MiuixIndication` + `SinkFeedback`/`TiltFeedback` 的合并实现。
class MiuixPressable extends StatefulWidget {
  const MiuixPressable({
    super.key,
    required this.onPressed,
    required this.child,
    this.enabled = true,
    this.feedbackType = MiuixPressFeedbackType.none,
    this.sinkAmount = 0.975,
    this.tiltAmount = 6.0,
    this.overlayColor,
    this.borderRadius,
    this.shape,
    this.heldDown = false,
    this.autofocus = false,
    this.focusNode,
    this.semanticLabel,
    this.button = true,
    this.behavior = HitTestBehavior.opaque,
    this.onLongPress,
  });

  /// 点击回调。为 null 时 [enabled] 视为 false。
  final VoidCallback? onPressed;

  /// 子节点。
  final Widget child;

  /// 是否启用。
  final bool enabled;

  /// 额外的按压反馈类型。
  final MiuixPressFeedbackType feedbackType;

  /// sink 反馈的缩放目标（默认 0.94）。
  final double sinkAmount;

  /// tilt 反馈的最大倾角（度，默认 8）。
  final double tiltAmount;

  /// 遮罩颜色。默认取自 [MiuixTheme] 的 `onBackground`。
  final Color? overlayColor;

  /// 用于裁剪遮罩与反馈的圆角。null 表示不裁剪。
  ///
  /// 与 [shape] 二选一：若同时提供，[shape] 优先。
  final BorderRadius? borderRadius;

  /// 用于裁剪遮罩与反馈的任意形状（如 squircle/stadium）。
  ///
  /// 提供时优先于 [borderRadius]，遮罩与反馈将按该形状裁剪。
  final ShapeBorder? shape;

  /// 外部强制的“按下保持”状态。对应 Kotlin `HoldDownInteraction`：
  /// 当父组件（如 Preference、弹出菜单项）需要在指针释放后仍保持按压外观时置为 true。
  final bool heldDown;

  /// 是否自动获取焦点。
  final bool autofocus;

  /// 外部焦点节点。
  final FocusNode? focusNode;

  /// 无障碍标签。为 null 时由子节点自身语义提供。
  final String? semanticLabel;

  /// 是否将该容器标记为按钮语义。对多数可点击容器为 true；
  /// 对 Checkbox/Switch 等有专用语义的控件可置为 false，由外层补充语义。
  final bool button;

  /// 点击测试行为。
  final HitTestBehavior behavior;

  /// 长按回调。
  final VoidCallback? onLongPress;

  @override
  State<MiuixPressable> createState() => _MiuixPressableState();
}

class _MiuixPressableState extends State<MiuixPressable>
    with TickerProviderStateMixin {
  bool _isPressed = false;
  bool _isHovered = false;
  bool _isFocused = false;

  // 惰性分配动画控制器：未触发按压/悬停的列表项零 Ticker 分配，显著提升 120Hz 滚动性能。
  AnimationController? _overlayController;
  AnimationController? _sinkController;
  AnimationController? _tiltXController;
  AnimationController? _tiltYController;
  double _tiltXTarget = 0.0;
  double _tiltYTarget = 0.0;
  Alignment _tiltOrigin = Alignment.center;

  AnimationController _ensureOverlay() {
    return _overlayController ??= AnimationController.unbounded(vsync: this);
  }

  AnimationController _ensureSink() {
    return _sinkController ??=
        AnimationController.unbounded(vsync: this)..value = 1.0;
  }

  AnimationController _ensureTiltX() {
    return _tiltXController ??= AnimationController.unbounded(vsync: this);
  }

  AnimationController _ensureTiltY() {
    return _tiltYController ??= AnimationController.unbounded(vsync: this);
  }

  @override
  void initState() {
    super.initState();
    if (widget.heldDown) {
      _ensureOverlay().value = _kPressAlphaDelta;
      if (widget.feedbackType == MiuixPressFeedbackType.sink) {
        _ensureSink().value = widget.sinkAmount;
      }
    }
  }

  @override
  void dispose() {
    _overlayController?.dispose();
    _sinkController?.dispose();
    _tiltXController?.dispose();
    _tiltYController?.dispose();
    super.dispose();
  }

  bool get _effectiveEnabled => widget.enabled && widget.onPressed != null;

  double _targetOverlayAlpha() {
    var target = 0.0;
    if (_isHovered) target += _kHoverAlphaDelta;
    if (_isFocused) target += _kFocusAlphaDelta;
    if (_isPressed || widget.heldDown) target += _kPressAlphaDelta;
    return target;
  }

  @override
  void didUpdateWidget(MiuixPressable oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.heldDown != widget.heldDown) {
      // heldDown 变化时按对应方向重放遮罩与反馈动画。
      _animateOverlay(
        widget.heldDown ? _pressEnterSpring() : _pressExitSpring(),
      );
      switch (widget.feedbackType) {
        case MiuixPressFeedbackType.sink:
          _animateSink();
          break;
        case MiuixPressFeedbackType.tilt:
        case MiuixPressFeedbackType.none:
          break;
      }
    }
  }

  void _animateOverlay(SpringDescription spring) {
    final target = _targetOverlayAlpha();
    final created = _overlayController == null;
    if (created && target == 0.0) return;
    final ctrl = _ensureOverlay();
    if (created && mounted) setState(() {});
    ctrl.animateWith(
      SpringSimulation(spring, ctrl.value, target, ctrl.velocity),
    );
  }

  void _animateSink() {
    final pressed = _isPressed || widget.heldDown;
    if (MediaQuery.maybeDisableAnimationsOf(context) == true) {
      _sinkController?.value = 1;
      return;
    }
    final target = pressed ? widget.sinkAmount : 1.0;
    final created = _sinkController == null;
    if (created && target == 1.0) return;
    final ctrl = _ensureSink();
    if (created && mounted) setState(() {});
    // 按下利落、松手带轻盈弹性回弹，消除生硬卡顿感。
    final spring = pressed
        ? folmeSpring(damping: 0.90, response: 0.16)
        : controlSpring(damping: 0.64, response: 0.28);
    ctrl.animateWith(
      SpringSimulation(spring, ctrl.value, target, ctrl.velocity),
    );
  }

  void _animateTilt() {
    final tx = _isPressed ? _tiltXTarget : 0.0;
    final ty = _isPressed ? _tiltYTarget : 0.0;
    final created = _tiltXController == null || _tiltYController == null;
    if (created && tx == 0.0 && ty == 0.0) return;
    final cx = _ensureTiltX();
    final cy = _ensureTiltY();
    if (created && mounted) setState(() {});
    final spring = folmeSpring(damping: 0.65, response: 0.36);
    cx.animateWith(SpringSimulation(spring, cx.value, tx, cx.velocity));
    cy.animateWith(SpringSimulation(spring, cy.value, ty, cy.velocity));
  }

  void _setPressed(bool value, {Offset? position}) {
    if (_isPressed == value) return;
    _isPressed = value;
    if (value && position != null && widget.feedbackType == MiuixPressFeedbackType.tilt) {
      // 根据触点位置计算倾斜方向与原点。
      _tiltOrigin = Alignment(
        position.dx < 0.5 ? 1.0 : -1.0,
        position.dy < 0.5 ? 1.0 : -1.0,
      );
      _tiltXTarget = (position.dy < 0.5 ? 1.0 : -1.0) * widget.tiltAmount;
      _tiltYTarget = (position.dx < 0.5 ? -1.0 : 1.0) * widget.tiltAmount;
    }
    _animateOverlay(value ? _pressEnterSpring() : _pressExitSpring());
    switch (widget.feedbackType) {
      case MiuixPressFeedbackType.sink:
        _animateSink();
        break;
      case MiuixPressFeedbackType.tilt:
        _animateTilt();
        break;
      case MiuixPressFeedbackType.none:
        break;
    }
  }

  void _setHovered(bool value) {
    if (_isHovered == value) return;
    _isHovered = value;
    _animateOverlay(value ? _hoverEnterSpring() : _hoverExitSpring());
  }

  void _setFocused(bool value) {
    if (_isFocused == value) return;
    _isFocused = value;
    _animateOverlay(value ? _hoverEnterSpring() : _hoverExitSpring());
  }

  @override
  Widget build(BuildContext context) {
    final enabled = _effectiveEnabled;
    final theme = MiuixTheme.maybeOf(context);
    final overlayColor =
        widget.overlayColor ?? theme?.colors.onBackground ?? const Color(0xFF000000);
    final radius = widget.borderRadius;
    final shape = widget.shape;

    Widget content = widget.child;

    // 倾斜/下沉反馈：仅在对应控制器已激活时包裹 Transform。
    if (widget.feedbackType == MiuixPressFeedbackType.sink &&
        _sinkController != null) {
      final sinkCtrl = _sinkController!;
      content = AnimatedBuilder(
        animation: sinkCtrl,
        builder: (context, child) {
          final s = sinkCtrl.value;
          if ((s - 1.0).abs() < 0.0005) return child!;
          return Transform.scale(scale: s, child: child);
        },
        child: content,
      );
    } else if (widget.feedbackType == MiuixPressFeedbackType.tilt &&
        _tiltXController != null &&
        _tiltYController != null) {
      final cx = _tiltXController!;
      final cy = _tiltYController!;
      content = AnimatedBuilder(
        animation: Listenable.merge([cx, cy]),
        builder: (context, child) => Transform(
          alignment: _tiltOrigin,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.001)
            ..rotateX(cx.value * 0.0174533)
            ..rotateY(cy.value * 0.0174533),
          child: child,
        ),
        child: content,
      );
    }

    // 遮罩层（仅在激活按压/悬停动画后挂载，节省静态树节点开销）。
    if (_overlayController != null) {
      final overlayCtrl = _overlayController!;
      content = Stack(
        fit: StackFit.passthrough,
        children: [
          content,
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: overlayCtrl,
                builder: (context, _) {
                  final alpha = overlayCtrl.value;
                  if (alpha <= 0.001) return const SizedBox.shrink();
                  final resolved =
                      overlayColor.withValues(alpha: alpha.clamp(0.0, 1.0));
                  if (shape != null) {
                    return DecoratedBox(
                      decoration: ShapeDecoration(
                        color: resolved,
                        shape: shape,
                      ),
                    );
                  }
                  return DecoratedBox(
                    decoration: BoxDecoration(
                      color: resolved,
                      borderRadius: radius,
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      );
    }

    if (shape != null) {
      content = ClipPath(
        clipper: ShapeBorderClipper(
          shape: shape,
          textDirection: Directionality.maybeOf(context),
        ),
        child: content,
      );
    } else if (radius != null) {
      content = ClipRRect(borderRadius: radius, child: content);
    }

    void handleActivate() {
      if (!enabled) return;
      _setPressed(false);
      widget.onPressed!();
    }

    content = GestureDetector(
      behavior: widget.behavior,
      onTapDown: enabled
          ? (d) {
              final box = context.findRenderObject() as RenderBox?;
              final size = box?.size ?? Size.zero;
              final pos = size.isEmpty
                  ? const Offset(0.5, 0.5)
                  : Offset(
                      (d.localPosition.dx / size.width).clamp(0.0, 1.0),
                      (d.localPosition.dy / size.height).clamp(0.0, 1.0),
                    );
              _setPressed(true, position: pos);
            }
          : null,
      onTapUp: enabled
          ? (_) {
              _setPressed(false);
              widget.onPressed!();
            }
          : null,
      onTapCancel: enabled ? () => _setPressed(false) : null,
      onLongPress: enabled ? widget.onLongPress : null,
      child: MouseRegion(
        cursor: enabled ? SystemMouseCursors.click : MouseCursor.defer,
        onEnter: enabled ? (_) => _setHovered(true) : null,
        onExit: enabled ? (_) => _setHovered(false) : null,
        child: FocusableActionDetector(
          enabled: enabled,
          autofocus: widget.autofocus,
          focusNode: widget.focusNode,
          onShowFocusHighlight: enabled ? _setFocused : null,
          shortcuts: const <ShortcutActivator, Intent>{
            SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
            SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
            SingleActivator(LogicalKeyboardKey.numpadEnter): ActivateIntent(),
          },
          actions: <Type, Action<Intent>>{
            ActivateIntent: CallbackAction<ActivateIntent>(
              onInvoke: (_) {
                handleActivate();
                return null;
              },
            ),
          },
          child: content,
        ),
      ),
    );

    return Semantics(
      button: widget.button,
      enabled: enabled,
      label: widget.semanticLabel,
      onTap: enabled ? handleActivate : null,
      child: content,
    );
  }
}
