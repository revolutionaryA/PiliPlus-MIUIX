import 'package:PiliPlus/common/widgets/rev/rev_settings.dart';
import 'package:PiliPlus/common/widgets/rev/rev_tokens.dart';
import 'package:PiliPlus/pages/setting/setting_labels.dart';
import 'package:PiliPlus/pages/setting/setting_registry.dart';
import 'package:PiliPlus/router/motion_route.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:material_ui/material_ui.dart';

List<String> _ids() => QuickPreferences.decode(
    GStorage.setting.get(QuickPreferences.key));

class QuickSettings extends StatelessWidget {
  const QuickSettings({super.key, required this.compact});
  final bool compact;

  @override
  Widget build(BuildContext context) {
    // Refresh values edited through a subpage or search when this route resumes.
    ModalRoute.isCurrentOf(context);
    final palette = RevPalette.of(context);
    return StreamBuilder(
      stream: GStorage.setting.watch(key: QuickPreferences.key),
      builder: (context, _) {
        final ids = _ids();
        final items = {
          if (ids.isNotEmpty) for (final entry in SettingRegistry.index)
            entry.item.effectiveTitle: entry.item,
        };
        final pinned = [for (final id in ids) if (items[id] case final item?) item];
        void edit() => Navigator.of(context).push(
            MotionRoute<void>(page: () => const _QuickEditor()));
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(children: [
                Expanded(child: InkWell(
                  onTap: edit,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(pinned.isEmpty ? '添加常用设置' : '常用',
                        style: TextStyle(fontSize: 14, color: palette.muted)),
                  ),
                )),
                IconButton(
                  tooltip: '编辑常用设置',
                  icon: Icon(pinned.isEmpty ? Icons.add : Icons.tune_rounded, size: 20),
                  onPressed: edit,
                ),
              ]),
            ),
            if (pinned.isNotEmpty)
              if (compact)
                RevSettingsGroup(children: [
                  RevSettingsRow(title: '常用设置', disclosure: true,
                    onClick: () => Navigator.of(context).push(MotionRoute<void>(
                      page: () => const RevSettingsPage(
                        title: '常用设置',
                        slivers: [SliverToBoxAdapter(child: QuickSettings(compact: false))],
                      ),
                    ))),
                ])
              else
                MinimalistSettingScope(
                  hideLeadingIcons: true,
                  child: RevSettingsGroup(children: [
                    for (final item in pinned) item.widget,
                  ]),
                ),
          ],
        );
      },
    );
  }
}

class _QuickEditor extends StatefulWidget {
  const _QuickEditor();
  @override
  State<_QuickEditor> createState() => _QuickEditorState();
}

class _QuickEditorState extends State<_QuickEditor> {
  final entries = SettingRegistry.index;
  String query = '';

  @override
  Widget build(BuildContext context) {
    final palette = RevPalette.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('编辑常用设置')),
      body: SafeArea(child: Column(children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: TextField(
            onChanged: (value) => setState(() => query = SettingLabels.normalize(value)),
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search), hintText: '查找设置',
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(12),
          child: Text('点按添加或移除，长按设置可查看说明',
              style: TextStyle(fontSize: 13, color: palette.muted)),
        ),
        Expanded(child: StreamBuilder(
          stream: GStorage.setting.watch(key: QuickPreferences.key),
          builder: (context, _) {
            final ids = _ids();
            final matches = entries.where((entry) => SettingLabels.normalize(
                '${entry.item.displayTitle} ${entry.item.effectiveTitle} ${entry.path} '
                '${entry.item.aliases} ${SettingLabels.keywords(entry.item.effectiveTitle)}')
                .contains(query)).toList();
            final byId = {for (final e in matches) e.item.effectiveTitle: e};
            final visible = [
              for (final id in ids) if (byId[id] case final e?) e,
              for (final e in matches) if (!ids.contains(e.item.effectiveTitle)) e,
            ];
            if (visible.isEmpty) return const Center(child: Text('没有匹配的设置'));
            return ListView.builder(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              itemCount: visible.length,
              itemBuilder: (context, i) {
                final entry = visible[i];
                final item = entry.item;
                final id = item.effectiveTitle;
                final selected = ids.contains(id);
                return ListTile(
                  key: ValueKey(id),
                  leading: Icon(selected ? Icons.check_circle : Icons.add_circle_outline,
                      color: selected ? palette.text : palette.muted),
                  title: Text(item.displayTitle),
                  subtitle: Text(entry.path),
                  selected: selected,
                  selectedColor: palette.text,
                  onLongPress: () => item.showOptions(context),
                  onTap: () => GStorage.setting.put(
                      QuickPreferences.key, QuickPreferences.toggle(_ids(), id)),
                  trailing: selected && query.isEmpty && i > 0 ? IconButton(
                    tooltip: '上移',
                    icon: const Icon(Icons.arrow_upward_rounded),
                    onPressed: () {
                      final list = _ids();
                      final previous = list.indexOf(visible[i - 1].item.effectiveTitle);
                      if (previous < 0 || !list.remove(id)) return;
                      list.insert(previous, id);
                      GStorage.setting.put(QuickPreferences.key, list);
                    },
                  ) : null,
                );
              },
            );
          },
        )),
      ])),
    );
  }
}
