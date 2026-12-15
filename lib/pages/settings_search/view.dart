import 'package:PiliPlus/common/widgets/rev/rev_widgets.dart';
import 'package:PiliPlus/common/widgets/rev/rev_settings.dart';
import 'package:PiliPlus/common/widgets/miuix/miuix_widgets.dart';
import 'package:PiliPlus/common/widgets/view_insets_safe_area.dart';
import 'package:PiliPlus/common/widgets/view_sliver_safe_area.dart';
import 'package:PiliPlus/pages/search/controller.dart' show DebounceStreamState;
import 'package:PiliPlus/pages/setting/models/model.dart';
import 'package:PiliPlus/pages/setting/setting_registry.dart';
import 'package:PiliPlus/pages/setting/setting_labels.dart';
import 'package:flutter_miuix/miuix.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

class SettingsSearchPage extends StatefulWidget {
  const SettingsSearchPage({super.key});

  @override
  State<SettingsSearchPage> createState() => _SettingsSearchPageState();
}

class _SettingsSearchPageState
    extends DebounceStreamState<SettingsSearchPage, String> {
  final _textEditingController = TextEditingController();
  final _focusNode = FocusNode();
  final RxList<SettingsModel> _list = <SettingsModel>[].obs;
  final RxString _query = ''.obs;
  late final _entries = SettingRegistry.index;
  late final _paths = {for (final entry in _entries) entry.item: entry.path};

  @override
  void onValueChanged(String value) {
    // Ignore a queued debounce event after the input has changed.
    if (value != _textEditingController.text) return;
    final trimmed = value.trim().toLowerCase();
    _query.value = trimmed;
    if (trimmed.isEmpty) {
      _list.clear();
    } else {
      _list.value = _entries.where((entry) {
        final item = entry.item;
        final needle = SettingLabels.normalize(trimmed);
        final source = SettingLabels.normalize(
            '${item.displayTitle} ${item.effectiveTitle} ${item.aliases} '
            '${SettingLabels.keywords(item.effectiveTitle)} ${entry.path} '
            '${item.effectiveSubtitle ?? ''}');
        return needle.isNotEmpty && source.contains(needle);
      }).map((entry) => entry.item).toList();
    }
  }

  @override
  void dispose() {
    _focusNode.dispose();
    _textEditingController.dispose();
    _query.close();
    _list.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final miuix = MiuixTheme.of(context).colors;
    return Scaffold(
      backgroundColor: miuix.surface,
      appBar: AppBar(
        backgroundColor: miuix.surface,
        surfaceTintColor: Colors.transparent,
        leading: const RevBackButton(),
        titleSpacing: 4,
        title: Padding(
          padding: const EdgeInsets.only(right: 12),
          child: RevSearchField(
            controller: _textEditingController,
            focusNode: _focusNode,
            hint: '搜索设置',
            onChanged: ctr!.add,
            onSubmit: () => onValueChanged(_textEditingController.text),
            onClear: () {
              _textEditingController.clear();
              onValueChanged('');
            },
          ),
        ),
      ),
      body: MinimalistSettingScope(
        hideLeadingIcons: true,
        child: ViewInsetsSafeArea(
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            ),
            slivers: [
              ViewSliverSafeArea.bottom(
                sliver: Obx(() {
                  if (_query.value.isEmpty) {
                    return SliverToBoxAdapter(child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Wrap(spacing: 8, runSpacing: 6, children: [
                        for (final term in ['画质', '小窗', '手势', '字幕', '动画', '震动'])
                          ActionChip(label: Text(term), onPressed: () {
                            _textEditingController.text = term;
                            _focusNode.unfocus();
                            onValueChanged(term);
                          }),
                      ]),
                    ));
                  }
                  if (_list.isEmpty) {
                    return SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(
                        child: Text(
                          '未找到与「${_query.value}」相关的设置',
                          style: TextStyle(
                            fontSize: 13.5,
                            color: miuix.onSurfaceVariantSummary,
                          ),
                        ),
                      ),
                    );
                  }
                  return SliverPadding(
                    padding: const EdgeInsets.only(top: 12, bottom: 24),
                    sliver: SliverToBoxAdapter(
                      child: RevSettingsGroup(
                        dividerIndent: 16,
                        children: [
                          for (final item in _list)
                            Column(
                              key: ValueKey(item.effectiveTitle),
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                RevSettingsHeading(_paths[item] ?? '',
                                  padding: const EdgeInsets.fromLTRB(15, 10, 15, 0)),
                                item.widget,
                              ],
                            ),
                        ],
                      ),
                    ),
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
