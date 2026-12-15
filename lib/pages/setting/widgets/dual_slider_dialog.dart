import 'package:PiliPlus/common/widgets/miuix/miuix_widgets.dart';
import 'package:PiliPlus/utils/extension/num_ext.dart';
import 'package:flutter_miuix/miuix.dart';
import 'package:material_ui/material_ui.dart';

class DualSliderDialog extends StatefulWidget {
  final double value1;
  final double value2;
  final Widget title;
  final Widget description1;
  final Widget description2;
  final double min;
  final double max;
  final int? divisions;
  final String suffix;
  final int precise;

  const DualSliderDialog({
    super.key,
    required this.value1,
    required this.value2,
    required this.description1,
    required this.description2,
    required this.title,
    required this.min,
    required this.max,
    this.divisions,
    this.suffix = '',
    this.precise = 1,
  });

  @override
  State<DualSliderDialog> createState() => _DualSliderDialogState();
}

class _DualSliderDialogState extends State<DualSliderDialog> {
  late double _tempValue1;
  late double _tempValue2;

  @override
  void initState() {
    super.initState();
    _tempValue1 = widget.value1.clamp(widget.min, widget.max);
    _tempValue2 = widget.value2.clamp(widget.min, widget.max);
  }

  @override
  Widget build(BuildContext context) {
    final miuix = MiuixTheme.of(context).colors;
    return MiuixDialogShell(
      titleWidget: widget.title,
      contentPadding: const EdgeInsets.only(top: 16, bottom: 4),
      content: Column(
        mainAxisSize: .min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              widget.description1,
              Text(
                '${_tempValue1.toStringAsFixed(widget.precise)}${widget.suffix}',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: miuix.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Slider(
            value: _tempValue1,
            min: widget.min,
            max: widget.max,
            divisions: widget.divisions != null && widget.divisions! > 1 ? widget.divisions : null,
            onChanged: (double value) {
              setState(() {
                _tempValue1 = value
                    .toPrecision(widget.precise)
                    .clamp(widget.min, widget.max);
              });
            },
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              widget.description2,
              Text(
                '${_tempValue2.toStringAsFixed(widget.precise)}${widget.suffix}',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: miuix.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Slider(
            value: _tempValue2,
            min: widget.min,
            max: widget.max,
            divisions: widget.divisions != null && widget.divisions! > 1 ? widget.divisions : null,
            onChanged: (double value) {
              setState(() {
                _tempValue2 = value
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
          onPressed: () => Navigator.pop(context, (_tempValue1, _tempValue2)),
        ),
      ],
    );
  }
}
