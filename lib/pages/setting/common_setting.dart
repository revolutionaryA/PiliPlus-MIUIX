import 'package:PiliPlus/common/widgets/rev/rev_settings.dart';
import 'package:PiliPlus/common/widgets/miuix/miuix_widgets.dart';
import 'package:PiliPlus/router/motion_route.dart';
import 'package:PiliPlus/common/widgets/miuix/miuix_motion_system.dart';
import 'package:PiliPlus/pages/setting/models/model.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:PiliPlus/utils/storage_key.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:PiliPlus/common/widgets/view_sliver_safe_area.dart';
import 'package:PiliPlus/models/common/setting_type.dart';
import 'package:PiliPlus/pages/setting/setting_registry.dart';
import 'package:PiliPlus/pages/setting/widgets/appearance_hero_card.dart';
import 'package:flutter_miuix/miuix.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

class CommonSetting extends StatefulWidget {
  const CommonSetting({
    super.key,
    required this.settingType,
    this.showAppBar = true,
  });

  final bool showAppBar;
  final SettingType settingType;

  @override
  State<CommonSetting> createState() => _CommonSettingState();
}

class _CommonSettingState extends State<CommonSetting> {
  late SettingCategoryBundle _bundle;

  void _initBundle() {
    _bundle = widget.settingType.bundle;
  }

  @override
  void initState() {
    super.initState();
    _initBundle();
  }

  @override
  void didUpdateWidget(CommonSetting oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.settingType != oldWidget.settingType) {
      _initBundle();
    }
  }

  Widget _group(SettingSection section) {
    Widget card(List<SettingsModel> items) => RevSettingsGroup(
      dividerIndent: 15,
      children: [for (final item in items) item.widget],
    );
    if (section.title != '导航与布局') return card(section.items);
    return StreamBuilder(
      stream: GStorage.setting.watch(key: SettingBoxKey.useSideBar),
      builder: (context, _) {
        final side = Pref.useSideBar;
        return AnimatedSize(
          alignment: Alignment.topCenter,
          duration: AppMotion.duration(340),
          curve: Curves.easeOutCubic,
          child: card(
            section.items
                .where(
                  (item) => switch (item.title) {
                    '隐藏侧边栏文字' => side,
                    '底部导航栏' ||
                    '悬浮底栏' ||
                    '显示底栏文字' ||
                    '底栏始终显示文字' ||
                    '滚动隐藏顶部栏' ||
                    '滚动隐藏底部栏' => !side,
                    _ => true,
                  },
                )
                .toList(),
          ),
        );
      },
    );
  }

  List<Widget> _buildSections(
    List<SettingSection> sections, {
    bool hasTopHero = false,
  }) {
    return [
      for (int i = 0; i < sections.length; i++) ...[
        if (sections[i].title case final title?)
          MiuixSectionHeader(
            title,
            padding: EdgeInsets.fromLTRB(
              22,
              (i == 0 && !hasTopHero) ? 10 : 14,
              18,
              5,
            ),
          )
        else
          SizedBox(height: (i == 0 && !hasTopHero) ? 10 : 14),
        _group(sections[i]),
      ],
    ];
  }

  Widget _buildSubPagesCard(List<SettingSubPageGroup> subPages) {
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: RevSettingsGroup(
        dividerIndent: 15,
        children: [
          for (final group in subPages)
            RevSettingsRow(
              disclosure: true,
              title: group.title,
              insideMargin: const EdgeInsets.symmetric(
                horizontal: 15,
                vertical: 10,
              ),
              onClick: () => Navigator.of(context).push(
                MotionRoute<void>(page: () => SettingSubPage(group: group)),
              ),
            ),
        ],
      ),
    );
  }

  List<Widget> _buildSlivers(bool showAppBar) {
    final hasHero = widget.settingType == .appearance;
    return [
      ViewSliverSafeArea.bottom(
        left: showAppBar,
        right: showAppBar,
        sliver: SliverList.list(
          children: [
            if (hasHero) const AppearanceHeroCard(),
            ..._buildSections(_bundle.primarySections, hasTopHero: hasHero),
            if (_bundle.subPages.isNotEmpty)
              _buildSubPagesCard(_bundle.subPages),
            const SizedBox(height: 22),
          ],
        ),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final showAppBar = widget.showAppBar;
    if (!showAppBar) {
      return MinimalistSettingScope(
        hideLeadingIcons: true,
        child: ColoredBox(
          color: MiuixTheme.of(context).colors.surface,
          child: CustomScrollView(
            key: ValueKey(widget.settingType),
            physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            ),
            slivers: _buildSlivers(false),
          ),
        ),
      );
    }

    return MinimalistSettingScope(
      hideLeadingIcons: true,
      child: RevSettingsPage(
        title: widget.settingType.title,
        largeTitle: false,
        onBack: Get.back,
        slivers: _buildSlivers(true),
      ),
    );
  }
}

/// Compact iOS secondary settings page (44dp centered nav bar, zero dead air).
class SettingSubPage extends StatelessWidget {
  const SettingSubPage({
    super.key,
    required this.group,
  });

  final SettingSubPageGroup group;

  @override
  Widget build(BuildContext context) {
    return MinimalistSettingScope(
      hideLeadingIcons: true,
      child: RevSettingsPage(
        title: group.title,
        largeTitle: false,
        onBack: Get.back,
        slivers: [
          ViewSliverSafeArea.bottom(
            sliver: SliverList.list(
              children: [
                for (int i = 0; i < group.sections.length; i++) ...[
                  if (group.sections[i].title case final title?)
                    MiuixSectionHeader(
                      title,
                      padding: EdgeInsets.fromLTRB(
                        22,
                        i == 0 ? 10 : 14,
                        18,
                        5,
                      ),
                    )
                  else
                    SizedBox(height: i == 0 ? 10 : 14),
                  RevSettingsGroup(
                    dividerIndent: 15,
                    children: [
                      for (final item in group.sections[i].items) item.widget,
                    ],
                  ),
                ],
                const SizedBox(height: 22),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
