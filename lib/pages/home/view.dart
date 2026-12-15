import 'package:PiliPlus/common/motion/selection_motion.dart';
import 'package:PiliPlus/common/motion/tab_reveal.dart';
import 'package:PiliPlus/common/widgets/rev/rev_icons.dart';
import 'package:PiliPlus/common/style.dart';
import 'package:PiliPlus/common/widgets/custom_height_widget.dart';
import 'package:PiliPlus/common/widgets/image/network_img_layer.dart';
import 'package:PiliPlus/common/widgets/miuix/miuix_motion_system.dart' show SearchFieldFlight;
import 'package:PiliPlus/common/widgets/rev/rev_navigation.dart';
import 'package:PiliPlus/common/widgets/rev/rev_tokens.dart';
import 'package:PiliPlus/common/widgets/rev/rev_widgets.dart';
import 'package:PiliPlus/common/widgets/miuix/miuix_widgets.dart';
import 'package:PiliPlus/common/widgets/scroll_physics.dart' show tabBarView;
import 'package:PiliPlus/pages/common/common_page.dart';
import 'package:PiliPlus/pages/home/controller.dart';
import 'package:PiliPlus/pages/login/controller.dart';
import 'package:PiliPlus/pages/main/controller.dart';
import 'package:PiliPlus/pages/mine/controller.dart';
import 'package:PiliPlus/utils/extension/get_ext.dart';
import 'package:PiliPlus/utils/feed_back.dart';
import 'package:PiliPlus/utils/platform_utils.dart';
import 'package:flutter_miuix/miuix.dart';
import 'package:get/get.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:material_ui/material_ui.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends CommonPageState<HomePage>
    with AutomaticKeepAliveClientMixin {
  late ColorScheme _colorScheme;
  final _homeController = Get.putOrFind(HomeController.new);
  final _mainController = Get.find<MainController>();

  @override
  bool get needsCorrection => _homeController.hideTopBar;

  @override
  bool get wantKeepAlive => true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _colorScheme = ColorScheme.of(context);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return RevChannelMotionHost(
      controller: _homeController.tabController,
      builder: _buildChannels,
    );
  }

  Widget _buildChannels(BuildContext context, RevSelectionMotion motion,
      ValueChanged<int> select) {
    final palette = RevPalette.of(context);
    Widget tabBar;
    if (_homeController.tabs.length > 1) {
      tabBar = RevChannelBar(
        controller: _homeController.tabController,
        tabs: _homeController.tabs.map((e) => e.label).toList(),
        onTap: (_) => feedBack(),
        onReselect: (_) => _homeController.animateToTop(),
        motion: motion,
        onSelect: select,
      );
      if (_homeController.hideTopBar &&
          _mainController.barHideType == .instant) {
        tabBar = ColoredBox(
          color: palette.background,
          child: tabBar,
        );
      }
    } else {
      tabBar = const SizedBox(height: 4);
    }
    return Column(
      children: [
        if (!_mainController.useSideBar && MediaQuery.isPortraitOf(context))
          customAppBar(),
        tabBar,
        Expanded(
          child: onBuild(
            RevTabReveal(
              selectedIndex: _homeController.tabController.index,
              motion: motion,
              child: tabBarView(
                controller: _homeController.tabController,
                children: _homeController.tabs.map((e) => e.page).toList(),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget customAppBar() {
    const padding = EdgeInsets.fromLTRB(12, 3, 12, 3);
    final child = Row(
      children: [
        userAvatar(colorScheme: _colorScheme, mainController: _mainController),
        const SizedBox(width: 10),
        searchBar(),
        Obx(() => _mainController.accountService.isLogin.value
            ? Row(
                children: [
                  const SizedBox(width: 10),
                  msgBadge(_mainController),
                ],
              )
            : const SizedBox.shrink()),
      ],
    );
    if (_homeController.hideTopBar) {
      if (_mainController.barOffset case final barOffset?) {
        return Obx(
          () {
            final offset = barOffset.value;
            return CustomHeightWidget(
              offset: Offset(0, -offset),
              height: (Style.topBarHeight - offset).clamp(0.0, Style.topBarHeight).toDouble(),
              child: Padding(
                padding: padding,
                child: child,
              ),
            );
          },
        );
      }
      if (_homeController.showTopBar case final showTopBar?) {
        return Obx(() {
          final showSearchBar = showTopBar.value;
          return AnimatedContainer(
            curve: Curves.easeOutCubic,
            duration: RevTokens.pageMotion,
            height: showSearchBar ? Style.topBarHeight : 0,
            child: ClipRect(
              child: OverflowBox(
                alignment: Alignment.topCenter,
                minHeight: Style.topBarHeight,
                maxHeight: Style.topBarHeight,
                child: Padding(padding: padding, child: child),
              ),
            ),
          );
        });
      }
    }
    return Container(
      height: Style.topBarHeight,
      padding: padding,
      child: child,
    );
  }

  Widget searchBar() {
    return Expanded(
      child: Obx(() => SearchFieldFlight(
        label: _homeController.defaultSearch.value.isEmpty
            ? '搜索视频' : _homeController.defaultSearch.value,
        child: RevSearchTrigger(
          label: _homeController.defaultSearch.value.isEmpty
              ? '搜索视频'
              : _homeController.defaultSearch.value,
          onTap: () => Get.toNamed(
            '/search',
            parameters: _homeController.enableSearchWord
                ? {'hintText': _homeController.defaultSearch.value}
                : null,
          ),
        )),
      ),
    );
  }
}

void _showHomeQuickSheet(BuildContext context, MainController mainController) {
  feedBack();
  final isAnonymity = MineController.anonymity.value;
  MineController? mineCtr;
  try {
    mineCtr = Get.find<MineController>();
  } catch (_) {}

  showMiuixActionSheet(
    context: context,
    title: '快捷操作',
    actions: [
      MiuixActionSheetItem(
        title: isAnonymity ? '退出无痕浏览' : '开启无痕浏览',
        subtitle: isAnonymity ? '当前不会记录观看历史' : '观看视频不计入历史记录',
        icon: isAnonymity ? MdiIcons.incognitoOff : MdiIcons.incognito,
        selected: isAnonymity,
        onTap: MineController.onChangeAnonymity,
      ),
      if (mineCtr != null)
        MiuixActionSheetItem(
          title: '切换深浅外观',
          subtitle: '当前：${mineCtr.themeType.value.label}',
          icon: Icons.brightness_6_outlined,
          onTap: mineCtr.onChangeTheme,
        ),
      MiuixActionSheetItem(
        title: '切换账号',
        icon: Icons.switch_account_outlined,
        onTap: () => LoginPageController.switchAccountDialog(context),
      ),
      if (mainController.accountService.isLogin.value)
        MiuixActionSheetItem(
          title: '消息中心',
          icon: RevIcons.notifications,
          onTap: () {
            mainController
              ..clearUnreadMsg()
              ..lastCheckUnreadAt = DateTime.now().millisecondsSinceEpoch;
            Get.toNamed('/whisper');
          },
        ),
      MiuixActionSheetItem(
        title: '设置',
        icon: Icons.settings_outlined,
        onTap: () => Get.toNamed('/setting', preventDuplicates: false),
      ),
    ],
  );
}

Widget userAvatar({
  required ColorScheme colorScheme,
  required MainController mainController,
}) {
  return Builder(
    builder: (context) => Semantics(
      label: "我的（长按快捷菜单）",
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onLongPress: () => _showHomeQuickSheet(context, mainController),
        onSecondaryTap: PlatformUtils.isMobile
            ? null
            : () => _showHomeQuickSheet(context, mainController),
        child: Obx(
          () {
            if (mainController.accountService.isLogin.value) {
              return SizedBox.square(
                dimension: RevTokens.controlSize,
                child: Stack(
                alignment: Alignment.center,
                clipBehavior: .none,
                children: [
                  NetworkImgLayer(
                    type: .avatar,
                    width: 40,
                    height: 40,
                    src: mainController.accountService.face.value,
                  ),
                  Positioned.fill(
                    child: Material(
                      type: .transparency,
                      child: InkWell(
                        onTap: mainController.toMinePage,
                        splashColor: colorScheme.primaryContainer.withValues(
                          alpha: 0.3,
                        ),
                        customBorder: const CircleBorder(),
                      ),
                    ),
                  ),
                  Positioned(
                    right: -2,
                    top: -2,
                    child: Obx(() {
                      final showDot =
                          mainController.msgBadgeMode != .hidden &&
                          mainController.msgUnReadCount.value != null;
                      if (!showDot) return const SizedBox.shrink();
                      return IgnorePointer(
                        child: Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: colorScheme.error,
                          ),
                        ),
                      );
                    }),
                  ),
                  Positioned(
                    right: -4,
                    bottom: -4,
                    child: Obx(
                      () => MineController.anonymity.value
                          ? IgnorePointer(
                              child: Container(
                                padding: const .all(2),
                                decoration: BoxDecoration(
                                  shape: .circle,
                                  color: colorScheme.secondaryContainer,
                                ),
                                child: Icon(
                                  size: 13,
                                  MdiIcons.incognito,
                                  color: colorScheme.onSecondaryContainer,
                                ),
                              ),
                            )
                          : const SizedBox.shrink(),
                    ),
                  ),
                ],
                ),
              );
            }
            return RevIconButton(
              icon: RevIcons.person,
              label: '我的',
              onPressed: mainController.toMinePage,
            );
          },
        ),
      ),
    ),
  );
}

Widget msgBadge(MainController mainController) {
  return Obx(
    () {
      if (mainController.accountService.isLogin.value) {
        final count = mainController.msgUnReadCount.value;
        final isNumBadge = mainController.msgBadgeMode == .number;
        final showBadge =
            mainController.msgBadgeMode != .hidden && count != null;
        return Stack(
          clipBehavior: Clip.none,
          children: [
            RevIconButton(
              icon: RevIcons.notifications,
              label: '消息中心',
              onPressed: () {
                mainController
                  ..clearUnreadMsg()
                  ..lastCheckUnreadAt = DateTime.now().millisecondsSinceEpoch;
                Get.toNamed('/whisper');
              },
            ),
            if (showBadge)
              Positioned(
                right: 0,
                top: 0,
                child: IgnorePointer(
                  child: MiuixBadge(
                    child: isNumBadge
                        ? Text(
                            count,
                            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600),
                          )
                        : null,
                  ),
                ),
              ),
          ],
        );
      }
      return const SizedBox.shrink();
    },
  );
}
