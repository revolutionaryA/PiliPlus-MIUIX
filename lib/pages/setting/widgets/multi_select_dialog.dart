import 'package:PiliPlus/common/widgets/rev/rev_dialog.dart';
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
    final scheme = ColorScheme.of(context);
    final entries = widget.values.entries.toList();
    return RevDialogShell(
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
                  RevChoiceRow(
                    title: entry.value,
                    selected: isChecked,
                    multiple: true,
                    onTap: () {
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
                    Divider(height: 1, thickness: 0.5, color: scheme.outlineVariant),
                ],
              );
            }),
          ),
        ),
      ),
      actions: [
        RevDialogSecondaryButton(
          text: '取消',
          onPressed: Get.back,
        ),
        RevDialogPrimaryButton(
          text: '确定',
          onPressed: () => Get.back(result: _tempValues),
        ),
      ],
    );
  }
}
