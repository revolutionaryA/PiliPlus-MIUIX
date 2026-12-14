import 'package:PiliPlus/common/widgets/miuix/miuix_widgets.dart';
import 'package:flutter_miuix/miuix.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

class MultiSelectDialog<T> extends StatefulWidget {
  final Iterable<T> initValues;
  final String title;
  final Map<T, String> values;

  const MultiSelectDialog({
    super.key,
    required this.initValues,
    required this.values,
    required this.title,
  });

  @override
  State<MultiSelectDialog<T>> createState() => _MultiSelectDialogState<T>();
}

class _MultiSelectDialogState<T> extends State<MultiSelectDialog<T>> {
  late Set<T> _tempValues;

  @override
  void initState() {
    super.initState();
    _tempValues = widget.initValues.toSet();
  }

  @override
  Widget build(BuildContext context) {
    final miuix = MiuixTheme.of(context).colors;
    final entries = widget.values.entries.toList();
    return MiuixDialogShell(
      title: widget.title,
      contentPadding: const EdgeInsets.only(top: 10),
      content: Material(
        type: .transparency,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(entries.length, (index) {
              final entry = entries[index];
              final isChecked = _tempValues.contains(entry.key);
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  MiuixCheckboxPreference(
                    title: entry.value,
                    value: isChecked,
                    checkboxLocation: MiuixCheckboxLocation.end,
                    insideMargin: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 11,
                    ),
                    onChanged: (_) {
                      setState(() {
                        if (isChecked) {
                          _tempValues.remove(entry.key);
                        } else {
                          _tempValues.add(entry.key);
                        }
                      });
                    },
                  ),
                  if (index != entries.length - 1)
                    MiuixHorizontalDivider(
                      thickness: 0.5,
                      color: miuix.dividerLine.withValues(alpha: 0.5),
                    ),
                ],
              );
            }),
          ),
        ),
      ),
      actions: [
        MiuixDialogSecondaryButton(
          text: '取消',
          onPressed: Get.back,
        ),
        MiuixDialogPrimaryButton(
          text: '确定',
          onPressed: () => Get.back(result: _tempValues),
        ),
      ],
    );
  }
}
