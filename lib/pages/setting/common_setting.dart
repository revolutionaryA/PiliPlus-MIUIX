import 'package:PiliPlus/common/widgets/miuix/miuix_widgets.dart';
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

  List<Widget> _buildSections(
    List<SettingSection> sections, {
    bool hasTopHero = false,
  }) {
    return [
      for (int i = 0; i < sections.length; i++) ...[
        MiuixSectionHeader(
          sections[i].title,
          padding: EdgeInsets.fromLTRB(
            28,
            (i == 0 && !hasTopHero) ? 10 : 20,
            20,
            7,
          ),
        ),
        MiuixGroupedCard(
          dividerIndent: 16,
          children: [
            for (final item in sections[i].items) item.widget,
          ],
        ),
        if (sections[i].footer case final footer?) MiuixSectionFooter(footer),
      ],
    ];
  }

  Widget _buildSubPagesCard(
    BuildContext context,
    List<SettingSubPageGroup> subPages,
  ) {
    final miuix = MiuixTheme.of(context).colors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const MiuixSectionHeader(
          '进阶自定义',
          padding: EdgeInsets.fromLTRB(28, 22, 20, 7),
        ),
        MiuixGroupedCard(
          dividerIndent: 56,
          children: [
            for (final group in subPages)
              MiuixArrowPreference(
                title: group.title,
                summary: group.subtitle,
                startAction: MiuixIconBadge(
                  icon: Icon(group.icon),
                  color: group.accent,
                  size: 28,
                  iconSize: 16,
                  cornerRadius: 8,
                ),
                endActions: [
                  Text(
                    '${group.itemCount}',
                    style: TextStyle(
                      fontSize: 13,
                      color: miuix.onSurfaceVariantSummary,
                    ),
                  ),
                ],
                insideMargin: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                onClick: () => Get.to(
                  () => SettingSubPage(group: group),
                ),
              ),
          ],
        ),
      ],
    );
  }

  List<Widget> _buildSlivers(BuildContext context, bool showAppBar) {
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
              _buildSubPagesCard(context, _bundle.subPages),
            const SizedBox(height: 28),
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
            slivers: _buildSlivers(context, false),
          ),
        ),
      );
    }

    return MinimalistSettingScope(
      hideLeadingIcons: true,
      child: MiuixSliverPage(
        title: widget.settingType.title,
        onBack: Get.back,
        slivers: _buildSlivers(context, true),
      ),
    );
  }
}

/// Dedicated secondary settings page used for deeper customization groups,
/// keeping top-level module pages clean and scannable while preserving full
/// configurability.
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
      child: MiuixSliverPage(
        title: group.title,
        onBack: Get.back,
        slivers: [
          ViewSliverSafeArea.bottom(
            sliver: SliverList.list(
              children: [
                if (group.headerNote case final note?)
                  MiuixSectionFooter(
                    note,
                    padding: const EdgeInsets.fromLTRB(26, 8, 26, 4),
                  ),
                for (int i = 0; i < group.sections.length; i++) ...[
                  MiuixSectionHeader(
                    group.sections[i].title,
                    padding: EdgeInsets.fromLTRB(
                      28,
                      i == 0 ? 10 : 20,
                      20,
                      7,
                    ),
                  ),
                  MiuixGroupedCard(
                    dividerIndent: 16,
                    children: [
                      for (final item in group.sections[i].items) item.widget,
                    ],
                  ),
                  if (group.sections[i].footer case final footer?)
                    MiuixSectionFooter(footer),
                ],
                const SizedBox(height: 28),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
