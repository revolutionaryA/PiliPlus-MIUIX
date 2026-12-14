import 'package:PiliPlus/common/widgets/miuix/miuix_widgets.dart';
import 'package:PiliPlus/utils/extension/num_ext.dart';
import 'package:flutter_miuix/miuix.dart';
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
  });

  final double value;
  final Widget title;
  final double min;
  final double max;
  final int? divisions;
  final String suffix;
  final int precise;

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

  @override
  Widget build(BuildContext context) {
    final miuix = MiuixTheme.of(context).colors;
    return MiuixDialogShell(
      titleWidget: widget.title,
      contentPadding: const EdgeInsets.only(top: 16, bottom: 4),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '${_tempValue.toStringAsFixed(widget.precise)}${widget.suffix}',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: miuix.primary,
            ),
          ),
          const SizedBox(height: 16),
          MiuixSlider(
            value: _tempValue,
            min: widget.min,
            max: widget.max,
            steps: widget.divisions != null && widget.divisions! > 1
                ? widget.divisions! - 1
                : 0,
            onValueChanged: (double value) {
              setState(() {
                _tempValue = value
                    .toPrecision(widget.precise)
                    .clamp(widget.min, widget.max);
              });
            },
          ),
        ],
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
