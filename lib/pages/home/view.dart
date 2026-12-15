import 'package:PiliPlus/common/style.dart';
import 'package:PiliPlus/common/widgets/custom_height_widget.dart';
import 'package:PiliPlus/common/widgets/image/network_img_layer.dart';
import 'package:PiliPlus/common/widgets/miuix/miuix_motion_system.dart';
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
import 'package:flutter/services.dart';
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
    final miuix = MiuixTheme.of(context).colors;
    Widget tabBar;
    if (_homeController.tabs.length > 1) {
      tabBar = Padding(
        padding: const EdgeInsets.only(top: 2, bottom: 2),
        child: MiuixTabBarBridge(
          controller: _homeController.tabController,
          tabs: _homeController.tabs.map((e) => e.label).toList(),
          height: 32,
          minWidth: 58,
          maxWidth: 88,
          cornerRadius: 10,
          itemSpacing: 6,
          onTap: (_) => feedBack(),
          onReselect: (_) => _homeController.animateToTop(),
        ),
      );
      if (_homeController.hideTopBar &&
          _mainController.barHideType == .instant) {
        tabBar = ColoredBox(
          color: miuix.surface,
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
            tabBarView(
              controller: _homeController.tabController,
              children: _homeController.tabs.map((e) => e.page).toList(),
            ),
          ),
        ),
      ],
    );
  }

  Widget customAppBar() {
    const padding = EdgeInsets.fromLTRB(14, 4, 14, 2);
    final child = Row(
      children: [
        searchBar(),
        const SizedBox(width: 10),
        userAvatar(colorScheme: _colorScheme, mainController: _mainController),
      ],
    );
    if (_homeController.hideTopBar) {
      if (_mainController.barOffset case final barOffset?) {
        return Obx(
          () {
            final offset = barOffset.value;
            return CustomHeightWidget(
              offset: Offset(0, -offset),
              height: Style.topBarHeight - offset,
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
            curve: MiuixSpringCurve.snappy,
            duration: const Duration(milliseconds: 300),
            height: showSearchBar ? Style.topBarHeight : 0,
            padding: padding,
            child: ClipRect(child: child),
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
    final miuix = MiuixTheme.of(context).colors;
    final isDark = MiuixTheme.of(context).brightness == Brightness.dark;
    return Expanded(
      child: SizedBox(
        height: 34,
        child: MiuixPressable(
          onPressed: () => Get.toNamed(
            '/search',
            parameters: _homeController.enableSearchWord
                ? {'hintText': _homeController.defaultSearch.value}
                : null,
          ),
          feedbackType: MiuixPressFeedbackType.sink,
          sinkAmount: 0.985,
          shape: const StadiumBorder(),
          child: DecoratedBox(
            decoration: ShapeDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: isDark
                    ? [
                        miuix.secondaryContainer.withValues(alpha: 0.94),
                        miuix.secondaryContainer.withValues(alpha: 0.78),
                      ]
                    : [
                        miuix.surfaceContainer.withValues(alpha: 0.96),
                        miuix.secondaryContainer.withValues(alpha: 0.72),
                      ],
              ),
              shape: StadiumBorder(
                side: BorderSide(
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.09)
                      : Colors.black.withValues(alpha: 0.05),
                  width: 0.55,
                ),
              ),
            ),
            child: Row(
              children: [
                const SizedBox(width: 12),
                MiuixIcon(
                  vector: MiuixIcons.basic.search,
                  size: 15,
                  tint: miuix.onSurfaceVariantSummary,
                ),
                const SizedBox(width: 7),
                Expanded(
                  child: Obx(
                    () => Text(
                      _homeController.defaultSearch.value.isEmpty
                          ? '搜索'
                          : _homeController.defaultSearch.value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14,
                        color: miuix.onSurfaceVariantSummary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

void _showHomeQuickSheet(BuildContext context, MainController mainController) {
  HapticFeedback.mediumImpact();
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
          icon: Icons.notifications_none_rounded,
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
        onLongPress: () => _showHomeQuickSheet(context, mainController),
        onSecondaryTap: PlatformUtils.isMobile
            ? null
            : () => _showHomeQuickSheet(context, mainController),
        child: Obx(
          () {
            if (mainController.accountService.isLogin.value) {
              return Stack(
                clipBehavior: .none,
                children: [
                  NetworkImgLayer(
                    type: .avatar,
                    width: 34,
                    height: 34,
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
              );
            }
            return SizedBox(
              width: 36,
              height: 36,
              child: MiuixIconButton(
                minWidth: 36,
                minHeight: 36,
                backgroundColor: colorScheme.surfaceContainer,
                onPressed: mainController.toMinePage,
                child: Icon(
                  Icons.person_rounded,
                  size: 20,
                  color: colorScheme.primary,
                ),
              ),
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
        return MiuixIconButton(
          onPressed: () {
            mainController
              ..clearUnreadMsg()
              ..lastCheckUnreadAt = DateTime.now().millisecondsSinceEpoch;
            Get.toNamed('/whisper');
          },
          child: showBadge
              ? MiuixBadgedBox(
                  badge: MiuixBadge(
                    child: isNumBadge
                        ? Text(
                            count,
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          )
                        : null,
                  ),
                  child: const Icon(Icons.notifications_none, size: 22),
                )
              : const Icon(Icons.notifications_none, size: 22),
        );
      }
      return const SizedBox.shrink();
    },
  );
}
