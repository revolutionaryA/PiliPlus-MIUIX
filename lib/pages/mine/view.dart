import 'dart:async' show Timer;

import 'package:PiliPlus/common/assets.dart';
import 'package:PiliPlus/common/widgets/flutter/refresh_indicator.dart';
import 'package:PiliPlus/common/widgets/image/network_img_layer.dart';
import 'package:PiliPlus/common/widgets/miuix/miuix_widgets.dart';
import 'package:PiliPlus/common/widgets/player_bar.dart';
import 'package:PiliPlus/common/widgets/view_safe_area.dart';
import 'package:PiliPlus/http/loading_state.dart';
import 'package:PiliPlus/models/common/mine_tab_type.dart';
import 'package:PiliPlus/models/common/nav_bar_config.dart';
import 'package:PiliPlus/pages/common/common_page.dart';
import 'package:PiliPlus/pages/home/view.dart';
import 'package:PiliPlus/pages/login/controller.dart';
import 'package:PiliPlus/pages/main/controller.dart';
import 'package:PiliPlus/pages/mine/controller.dart';
import 'package:PiliPlus/pages/mine/widgets/fav_item.dart';
import 'package:PiliPlus/pages/mine/widgets/history_item.dart';
import 'package:PiliPlus/pages/mine/widgets/item_layout.dart';
import 'package:PiliPlus/pages/mine/widgets/later_item.dart';
import 'package:PiliPlus/pages/mine/widgets/sub_item.dart';
import 'package:PiliPlus/utils/bili_utils.dart';
import 'package:PiliPlus/utils/extension/get_ext.dart';
import 'package:PiliPlus/utils/extension/num_ext.dart';
import 'package:PiliPlus/utils/extension/theme_ext.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:flutter/services.dart';
import 'package:flutter_miuix/miuix.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:material_ui/material_ui.dart' hide ListTile;

class MinePage extends StatefulWidget {
  const MinePage({
    super.key,
    this.showBackBtn = false,
  });

  final bool showBackBtn;

  @override
  State<MinePage> createState() => _MediaPageState();
}

class _MediaPageState extends CommonPageState<MinePage>
    with AutomaticKeepAliveClientMixin {
  final MineController controller = Get.putOrFind(MineController.new);
  late final MainController _mainController = Get.find<MainController>();
  late ThemeData theme;
  late Color secondary;
  ColorScheme get colorScheme => theme.colorScheme;

  @override
  bool get wantKeepAlive => true;

  bool get checkPage =>
      _mainController.navigationBars[0] != NavigationBarType.mine &&
      _mainController.selectedIndex.value == 0;

  @override
  bool onNotificationType1(UserScrollNotification notification) {
    if (checkPage) {
      return false;
    }
    return super.onNotificationType1(notification);
  }

  @override
  bool onNotificationType2(ScrollNotification notification) {
    if (checkPage) {
      return false;
    }
    return super.onNotificationType2(notification);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    theme = Theme.of(context);
    secondary = colorScheme.secondary;
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Column(
      children: [
        Padding(
          padding: const .symmetric(vertical: 4),
          child: _buildHeaderActions,
        ),
        Expanded(
          child: Material(
            type: .transparency,
            child: refreshIndicator(
              onRefresh: controller.onRefresh,
              child: onBuild(
                ListView(
                  padding: .zero,
                  physics: const BouncingScrollPhysics(
                    parent: AlwaysScrollableScrollPhysics(),
                  ),
                  children: [
                    _buildUserInfo(),
                    const SizedBox(height: 10),
                    _buildActions(),
                    for (final tab in controller.mineTabs)
                      switch (tab) {
                        .favorite => Obx(_buildFav),
                        .history => Obx(_buildHistory),
                        .later => Obx(_buildLater),
                        .sub => Obx(_buildSub),
                      },
                    const ViewSafeArea.bottom(minBottom: 100),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActions() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: MiuixCard(
        cornerRadius: 20,
        insideMargin: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        child: MineItemLayout(
          children: controller.list.map(_buildAction).toList(),
        ),
      ),
    );
  }

  Widget _buildAction(MineAction action) {
    final miuix = MiuixTheme.of(context).colors;
    return MiuixPressable(
      onPressed: action.onTap,
      feedbackType: MiuixPressFeedbackType.sink,
      sinkAmount: 0.96,
      shape: const RoundedSuperellipseBorder(
        borderRadius: BorderRadius.all(Radius.circular(10)),
      ),
      child: Column(
        spacing: 5,
        mainAxisSize: .min,
        mainAxisAlignment: .center,
        children: [
          MiuixIconBadge(
            icon: Icon(action.icon),
            size: 32,
            iconSize: 17,
            cornerRadius: 9,
            color: miuix.primaryVariant,
          ),
          Text(
            action.title,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w500,
              color: miuix.onSurfaceContainer,
            ),
          ),
        ],
      ),
    );
  }

  void _showAccountModeSheet() {
    HapticFeedback.mediumImpact();
    final anonymity = MineController.anonymity.value;
    showMiuixActionSheet(
      context: context,
      actions: [
        MiuixActionSheetItem(
          title: anonymity ? '退出无痕浏览' : '无痕浏览',
          icon: anonymity ? MdiIcons.incognitoOff : MdiIcons.incognito,
          selected: anonymity,
          onTap: MineController.onChangeAnonymity,
        ),
        MiuixActionSheetItem(
          title: '外观：${controller.themeType.value.label}',
          icon: Icons.brightness_6_outlined,
          onTap: controller.onChangeTheme,
        ),
        MiuixActionSheetItem(
          title: '切换账号',
          icon: Icons.switch_account_outlined,
          onTap: () => LoginPageController.switchAccountDialog(context),
        ),
        if (GStorage.reply != null)
          MiuixActionSheetItem(
            title: '我的评论',
            icon: Icons.chat_bubble_outline_rounded,
            onTap: () => Get.toNamed('/myReply'),
          ),
      ],
      secondaryActions: [
        MiuixActionSheetItem(
          title: '登录管理',
          icon: Icons.manage_accounts_outlined,
          onTap: () => controller.onLogin(true),
        ),
      ],
    );
  }

  Widget get _buildHeaderActions {
    const iconSize = 21.0;
    final miuix = MiuixTheme.of(context);
    return PlayerBar(
      left: widget.showBackBtn
          ? const Padding(
              padding: EdgeInsets.only(left: 8),
              child: BackButton(),
            )
          : Padding(
              padding: const EdgeInsets.only(left: 18),
              child: Text(
                '我的',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: miuix.colors.onSurface,
                ),
              ),
            ),
      right: Row(
        spacing: 2,
        mainAxisSize: .min,
        children: [
          if (!_mainController.hasHome) ...[
            MiuixIconButton(
              onPressed: () => Get.toNamed('/search'),
              child: const Icon(Icons.search, size: iconSize),
            ),
            msgBadge(_mainController),
          ],
          GestureDetector(
            onLongPress: _showAccountModeSheet,
            child: MiuixIconButton(
              onPressed: () =>
                  Get.toNamed('/setting', preventDuplicates: false),
              child: Icon(
                Icons.settings_outlined,
                size: iconSize,
                color: miuix.colors.onSurface,
              ),
            ),
          ),
          const SizedBox(width: 10),
        ],
      ),
    );
  }

  Widget _buildUserInfo() {
    final miuix = MiuixTheme.of(context).colors;
    final style = TextStyle(
      fontSize: theme.textTheme.titleMedium!.fontSize,
      fontWeight: FontWeight.w700,
      color: miuix.onSurfaceContainer,
    );
    final labelStyle = theme.textTheme.labelMedium!.copyWith(
      color: miuix.onSurfaceVariantSummary,
    );
    final coinLabelStyle = TextStyle(
      fontSize: theme.textTheme.labelMedium!.fontSize,
      color: miuix.onSurfaceVariantSummary,
    );
    final coinValStyle = TextStyle(
      fontSize: theme.textTheme.labelMedium!.fontSize,
      fontWeight: FontWeight.w600,
      color: miuix.primaryVariant,
    );
    return Obx(() {
      final userInfo = controller.userInfo.value;
      final levelInfo = userInfo.levelInfo;
      final hasLevel = levelInfo != null;
      final isVip = userInfo.vipStatus != null && userInfo.vipStatus! > 0;
      final userStat = controller.userStat.value;
      final expProgress = hasLevel && (levelInfo.nextExp ?? 0) > 0
          ? (levelInfo.currentExp! / levelInfo.nextExp!).clamp(0.0, 1.0)
          : 0.0;
      return RepaintBoundary(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: MiuixCard(
            cornerRadius: 20,
            child: ColoredBox(
              color: miuix.surfaceContainer,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 11),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    GestureDetector(
                      behavior: .opaque,
                      onTap: controller.onLogin,
                      onLongPress: _showAccountModeSheet,
                      child: Row(
                        children: [
                          userInfo.face != null
                              ? Stack(
                                  clipBehavior: .none,
                                  children: [
                                    NetworkImgLayer(
                                      src: userInfo.face,
                                      type: .avatar,
                                      width: 52,
                                      height: 52,
                                    ),
                                    if (isVip)
                                      Positioned(
                                        right: -1,
                                        bottom: -2,
                                        child: SvgPicture.asset(
                                          Assets.vipIcon,
                                          height: 17,
                                          semanticsLabel: "大会员",
                                        ),
                                      ),
                                  ],
                                )
                              : ClipOval(
                                  child: Image.asset(
                                    width: 52,
                                    height: 52,
                                    cacheHeight: 52.cacheSize(context),
                                    Assets.avatarPlaceHolder,
                                    semanticLabel: "默认头像",
                                  ),
                                ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              mainAxisSize: .min,
                              mainAxisAlignment: .center,
                              crossAxisAlignment: .start,
                              children: [
                                Row(
                                  spacing: 6,
                                  children: [
                                    Flexible(
                                      child: Text(
                                        userInfo.uname ?? '点击登录',
                                        style: theme.textTheme.titleMedium!
                                            .copyWith(
                                              height: 1.1,
                                              fontWeight: FontWeight.w600,
                                              color:
                                                  isVip && userInfo.vipType == 2
                                                  ? theme.colorScheme.vipColor
                                                  : miuix.onSurfaceContainer,
                                            ),
                                        maxLines: 1,
                                        overflow: .ellipsis,
                                      ),
                                    ),
                                    BiliUtils.levelPicture(
                                      levelInfo?.currentLevel ?? 0,
                                      isSeniorMember:
                                          userInfo.isSeniorMember == 1,
                                      height: 10,
                                    ),
                                    if (MineController.anonymity.value)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 1.5,
                                        ),
                                        decoration: ShapeDecoration(
                                          color: miuix.tertiaryContainer,
                                          shape: const StadiumBorder(),
                                        ),
                                        child: Text(
                                          '无痕',
                                          style: TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.w600,
                                            color: miuix.primaryVariant,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text.rich(
                                  TextSpan(
                                    children: [
                                      TextSpan(
                                        text: '硬币 ',
                                        style: coinLabelStyle,
                                      ),
                                      TextSpan(
                                        text: userInfo.money?.toString() ?? '-',
                                        style: coinValStyle,
                                      ),
                                      TextSpan(
                                        text: "   经验 ",
                                        style: coinLabelStyle,
                                      ),
                                      TextSpan(
                                        text:
                                            levelInfo?.currentExp?.toString() ??
                                            '-',
                                        style: coinValStyle,
                                      ),
                                      TextSpan(
                                        text: "/${levelInfo?.nextExp ?? '-'}",
                                        style: coinLabelStyle,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 5),
                                ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    maxWidth: 210,
                                  ),
                                  child: MiuixLinearProgressIndicator(
                                    progress: expProgress,
                                    height: 3.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          MiuixIcon(
                            vector: MiuixIcons.basic.arrowRight,
                            size: 15,
                            tint: miuix.onSurfaceVariantActions,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    MiuixHorizontalDivider(
                      thickness: 0.5,
                      color: miuix.dividerLine.withValues(alpha: 0.6),
                    ),
                    const SizedBox(height: 9),
                    Row(
                      mainAxisAlignment: .spaceEvenly,
                      children: [
                        Expanded(
                          child: _btn(
                            count: userStat.dynamicCount,
                            countStyle: style,
                            name: '动态',
                            labelStyle: labelStyle,
                            onTap: () => controller.push('memberDynamics'),
                          ),
                        ),
                        SizedBox(
                          height: 24,
                          child: MiuixVerticalDivider(
                            thickness: 0.6,
                            color: miuix.dividerLine.withValues(alpha: 0.65),
                          ),
                        ),
                        Expanded(
                          child: _btn(
                            count: userStat.following,
                            countStyle: style,
                            name: '关注',
                            labelStyle: labelStyle,
                            onTap: () => controller.push('follow'),
                          ),
                        ),
                        SizedBox(
                          height: 24,
                          child: MiuixVerticalDivider(
                            thickness: 0.6,
                            color: miuix.dividerLine.withValues(alpha: 0.65),
                          ),
                        ),
                        Expanded(
                          child: _btn(
                            count: userStat.follower,
                            countStyle: style,
                            name: '粉丝',
                            labelStyle: labelStyle,
                            onTap: () => controller.push('fan'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    });
  }

  Widget _btn({
    required int? count,
    required TextStyle countStyle,
    required String name,
    required TextStyle? labelStyle,
    required VoidCallback onTap,
  }) {
    return MiuixPressable(
      onPressed: onTap,
      shape: const MiuixSquircleBorder(cornerRadius: 12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          spacing: 3,
          mainAxisSize: .min,
          mainAxisAlignment: .center,
          children: [
            Text(count?.toString() ?? '-', style: countStyle),
            Text(name, style: labelStyle),
          ],
        ),
      ),
    );
  }

  void _autoRefresh(MineRefreshMixin tabCtr) => Timer(
    const Duration(milliseconds: 150),
    () => tabCtr.onRefresh(isManual: false),
  );

  Widget _buildFav() {
    return _buildTab(
      .favorite,
      controller.favCtr!,
      itemBuilder: (element) => FavFolderItem(
        item: element,
        onPop: () => _autoRefresh(controller.favCtr!),
      ),
      onPushDetail: () => Get.toNamed(
        '/fav',
      )?.whenComplete(() => _autoRefresh(controller.favCtr!)),
    );
  }

  Widget _buildHistory() {
    return _buildTab(
      .history,
      controller.historyCtr!,
      itemBuilder: (element) => MineHistoryItem(
        item: element,
        onPop: () => _autoRefresh(controller.historyCtr!),
      ),
      onPushDetail: () => Get.toNamed(
        '/history',
      )?.whenComplete(() => _autoRefresh(controller.historyCtr!)),
    );
  }

  Widget _buildLater() {
    return _buildTab(
      .later,
      controller.laterCtr!,
      itemBuilder: (element) => MineLaterItem(
        item: element,
        onPop: () => _autoRefresh(controller.laterCtr!),
      ),
      onPushDetail: () => Get.toNamed(
        '/later',
      )?.whenComplete(() => _autoRefresh(controller.laterCtr!)),
    );
  }

  Widget _buildSub() {
    return _buildTab(
      .sub,
      controller.subCtr!,
      itemBuilder: (element) => MineSubItem(
        item: element,
        onPop: () => _autoRefresh(controller.subCtr!),
      ),
      onPushDetail: () => Get.toNamed(
        '/subscription',
      )?.whenComplete(() => _autoRefresh(controller.subCtr!)),
    );
  }

  Widget _buildTab<R, T>(
    MineTabType tab,
    MineRefreshMixin<R, T> tabCtr, {
    required Widget Function(T element) itemBuilder,
    required VoidCallback onPushDetail,
  }) {
    final miuix = MiuixTheme.of(context).colors;
    final Widget child;
    switch (tabCtr.loadingState.value) {
      case Loading _:
        return const SizedBox.shrink();
      case Success(:final response):
        if (response == null || response.isEmpty) {
          return const SizedBox.shrink();
        }
        child = SizedBox(
          height: 176,
          child: ListView.separated(
            itemCount: response.length,
            controller: tabCtr.scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const .fromLTRB(14, 6, 14, 10),
            itemBuilder: (context, index) {
              if (index == response.length - 1) {
                tabCtr.onLoadMore();
              }
              return SizedBox(width: 180, child: itemBuilder(response[index]));
            },
            scrollDirection: .horizontal,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
          ),
        );
      case Error(:final errMsg):
        if (errMsg == null) return const SizedBox.shrink();
        child = SizedBox(
          height: 150,
          child: Center(child: Text(errMsg, textAlign: .center)),
        );
    }
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: MiuixCard(
          cornerRadius: 20,
          child: Column(
            children: [
              MiuixPressable(
                onPressed: onPushDetail,
                shape: const MiuixSquircleBorder(cornerRadius: 20),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 8, 4),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: '${tab.label}  ',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: miuix.onSurfaceContainer,
                                ),
                              ),
                              if (tabCtr.count != null)
                                TextSpan(
                                  text: '${tabCtr.count}  ',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    color: miuix.primaryVariant,
                                  ),
                                ),
                              WidgetSpan(
                                alignment: PlaceholderAlignment.middle,
                                child: MiuixIcon(
                                  vector: MiuixIcons.basic.arrowRight,
                                  size: 14,
                                  tint: miuix.onSurfaceVariantActions,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      MiuixIconButton(
                        minWidth: 34,
                        minHeight: 34,
                        onPressed: tabCtr.onRefresh,
                        child: Icon(
                          Icons.refresh_rounded,
                          size: 19,
                          color: miuix.onSurfaceVariantSummary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              child,
            ],
          ),
        ),
      ),
    );
  }
}
