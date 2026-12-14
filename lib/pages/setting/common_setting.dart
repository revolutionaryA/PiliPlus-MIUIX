import 'package:PiliPlus/common/widgets/miuix/miuix_widgets.dart';
import 'package:PiliPlus/common/widgets/view_sliver_safe_area.dart';
import 'package:PiliPlus/models/common/setting_type.dart';
import 'package:PiliPlus/pages/setting/setting_registry.dart';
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

  List<Widget> _buildSections(List<SettingSection> sections) {
    return [
      for (int i = 0; i < sections.length; i++) ...[
        MiuixSectionHeader(
          sections[i].title,
          padding: EdgeInsets.fromLTRB(28, i == 0 ? 10 : 20, 20, 7),
        ),
        MiuixGroupedCard(
          dividerIndent: 16,
          children: [
            for (final item in sections[i].items) item.widget,
          ],
        ),
      ],
    ];
  }

  List<Widget> _buildSlivers(bool showAppBar) {
    final advancedCount = _bundle.advancedCount;
    return [
      ViewSliverSafeArea.bottom(
        left: showAppBar,
        right: showAppBar,
        sliver: SliverList.list(
          children: [
            ..._buildSections(_bundle.primarySections),
            if (advancedCount > 0) ...[
              const SizedBox(height: 22),
              MiuixCollapsibleSection(
                title: '高级自定义',
                subtitle: _bundle.advancedSubtitle,
                badgeText: '$advancedCount 项',
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: _buildSections(_bundle.advancedSections),
                ),
              ),
            ],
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
            slivers: _buildSlivers(false),
          ),
        ),
      );
    }

    return MinimalistSettingScope(
      hideLeadingIcons: true,
      child: MiuixSliverPage(
        title: widget.settingType.title,
        onBack: Get.back,
        slivers: _buildSlivers(true),
      ),
    );
  }
}
