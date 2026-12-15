import 'package:PiliPlus/common/widgets/miuix/miuix_motion_system.dart';
import 'package:PiliPlus/common/widgets/miuix/miuix_widgets.dart';
import 'package:PiliPlus/utils/extension/num_ext.dart';
import 'package:flutter_miuix/miuix.dart';
import 'package:flutter/services.dart' show HapticFeedback;
import 'package:material_ui/material_ui.dart';

class SliderDialog extends StatefulWidget {
  const SliderDialog({
    super.key,
    required this.value,
    required this.title,
    required this.min,
    required this.max,
    this.divisions,
    this.suffix = '',
    this.precise = 1,
    this.qualityPresets = false,
  });

  final double value;
  final Widget title;
  final double min;
  final double max;
  final int? divisions;
  final String suffix;
  final int precise;
  final bool qualityPresets;

  @override
  State<SliderDialog> createState() => _SliderDialogState();
}

class _SliderDialogState extends State<SliderDialog> {
  late double _tempValue;

  @override
  void initState() {
    super.initState();
    _tempValue = widget.value.clamp(widget.min, widget.max);
  }

  void _change(double value) {
    final next = value
        .toPrecision(widget.precise)
        .clamp(widget.min, widget.max);
    if (next == _tempValue) return;
    if (widget.qualityPresets && miuixHapticsEnabled()) {
      HapticFeedback.selectionClick();
    }
    setState(() => _tempValue = next);
  }

  @override
  Widget build(BuildContext context) {
    final miuix = MiuixTheme.of(context).colors;
    return MiuixDialogShell(
      titleWidget: widget.title,
      contentPadding: const EdgeInsets.only(top: 16, bottom: 4),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedSwitcher(
              duration: AppMotion.duration(160),
              transitionBuilder: (child, animation) => FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, .25),
                    end: Offset.zero,
                  ).animate(animation),
                  child: child,
                ),
              ),
              child: Text(
                '${_tempValue.toStringAsFixed(widget.precise)}${widget.suffix}',
                key: ValueKey(_tempValue),
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: miuix.primaryVariant,
                ),
              ),
            ),
            const SizedBox(height: 16),
            MiuixSlider(
              value: _tempValue,
              hapticEffect: widget.qualityPresets
                  ? MiuixSliderHapticEffect.none
                  : MiuixSliderDefaults.defaultHapticEffect,
              min: widget.min,
              max: widget.max,
              steps: widget.divisions != null && widget.divisions! > 1
                  ? widget.divisions! - 1
                  : 0,
              onValueChanged: _change,
            ),
            if (widget.qualityPresets) ...[
              const SizedBox(height: 12),
              Wrap(
                alignment: WrapAlignment.center,
                children: [
                  for (final entry in const {
                    30: '省流',
                    60: '均衡',
                    100: '高清',
                  }.entries)
                    TextButton(
                      onPressed: () => _change(entry.key.toDouble()),
                      style: TextButton.styleFrom(
                        foregroundColor: _tempValue == entry.key
                            ? miuix.primaryVariant
                            : miuix.onSurface,
                      ),
                      child: Text(entry.value),
                    ),
                ],
              ),
              Text(
                '10% – 100%',
                style: TextStyle(
                  color: miuix.onSurfaceVariantSummary,
                  fontSize: 12,
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        MiuixDialogSecondaryButton(
          text: '取消',
          onPressed: () => Navigator.of(context).pop(),
        ),
        MiuixDialogPrimaryButton(
          text: '确定',
          onPressed: () => Navigator.pop(context, _tempValue),
        ),
      ],
    );
  }
}
