import 'package:PiliPlus/common/widgets/view_sliver_safe_area.dart';
import 'package:PiliPlus/models/common/setting_type.dart';
import 'package:PiliPlus/pages/setting/models/model.dart';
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
  late List<SettingsModel> settings;
  late final MiuixExitUntilCollapsedScrollBehavior _scrollBehavior =
      miuixScrollBehavior();

  void _initSettings() {
    settings = widget.settingType.settings;
  }

  @override
  void initState() {
    super.initState();
    _initSettings();
  }

  @override
  void didUpdateWidget(CommonSetting oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.settingType != oldWidget.settingType) {
      _initSettings();
    }
  }

  @override
  void dispose() {
    _scrollBehavior.state.dispose();
    super.dispose();
  }

  Widget _buildBody(bool showAppBar) {
    final miuix = MiuixTheme.of(context).colors;
    return Material(
      type: MaterialType.transparency,
      child: CustomScrollView(
        key: ValueKey(widget.settingType),
        slivers: [
          ViewSliverSafeArea.bottom(
            left: showAppBar,
            right: showAppBar,
            sliver: SliverPadding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
              sliver: SliverList.builder(
                itemCount: settings.length,
                itemBuilder: (context, index) {
                  final isFirst = index == 0;
                  final isLast = index == settings.length - 1;
                  final radius = BorderRadius.vertical(
                    top: isFirst ? const Radius.circular(16) : Radius.zero,
                    bottom: isLast ? const Radius.circular(16) : Radius.zero,
                  );
                  return DecoratedBox(
                    decoration: BoxDecoration(
                      color: miuix.surfaceContainer,
                      borderRadius: radius,
                    ),
                    child: ClipRRect(
                      borderRadius: radius,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          settings[index].widget,
                          if (!isLast)
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                              ),
                              child: MiuixHorizontalDivider(
                                thickness: 0.6,
                                color: miuix.dividerLine.withValues(
                                  alpha: 0.65,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final showAppBar = widget.showAppBar;
    if (!showAppBar) {
      return ColoredBox(
        color: MiuixTheme.of(context).colors.surface,
        child: _buildBody(false),
      );
    }

    final miuix = MiuixTheme.of(context).colors;
    return MiuixScaffold(
      topBar: MiuixTopAppBar(
        title: widget.settingType.title,
        scrollBehavior: _scrollBehavior,
        navigationIcon: MiuixIconButton(
          onPressed: Get.back,
          child: Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 20,
            color: miuix.onSurface,
          ),
        ),
      ),
      content: (padding) => MiuixScrollBehaviorListener(
        behavior: _scrollBehavior,
        child: Padding(
          padding: EdgeInsets.only(top: padding.top),
          child: _buildBody(true),
        ),
      ),
    );
  }
}
