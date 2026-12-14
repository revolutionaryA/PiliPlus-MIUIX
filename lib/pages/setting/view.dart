import 'package:PiliPlus/common/widgets/icon/custom_icons.dart';
import 'package:PiliPlus/common/widgets/miuix/miuix_widgets.dart';
import 'package:PiliPlus/common/widgets/view_safe_area.dart';
import 'package:PiliPlus/common/widgets/view_sliver_safe_area.dart';
import 'package:PiliPlus/http/login.dart';
import 'package:PiliPlus/models/common/setting_type.dart';
import 'package:PiliPlus/pages/about/view.dart';
import 'package:PiliPlus/pages/login/controller.dart';
import 'package:PiliPlus/pages/setting/common_setting.dart';
import 'package:PiliPlus/pages/setting/setting_layout.dart';
import 'package:PiliPlus/pages/setting/widgets/multi_select_dialog.dart';
import 'package:PiliPlus/pages/webdav/view.dart';
import 'package:PiliPlus/utils/accounts.dart';
import 'package:PiliPlus/utils/accounts/account.dart';
import 'package:PiliPlus/utils/utils.dart';
import 'package:flutter_miuix/miuix.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:material_ui/material_ui.dart' hide ListTile;

class _SettingsModel {
  final SettingType type;
  final String? subtitle;
  final Icon icon;
  final Color accent;

  const _SettingsModel({
    required this.type,
    this.subtitle,
    required this.icon,
    required this.accent,
  });
}

class SettingPage extends StatefulWidget {
  const SettingPage({super.key});

  @override
  State<SettingPage> createState() => _SettingPageState();
}

class _SettingPageState extends State<SettingPage> {
  late SettingType _type = .privacySetting;
  final RxBool _noAccount = Accounts.account.isEmpty.obs;
  late final MiuixExitUntilCollapsedScrollBehavior _scrollBehavior =
      miuixScrollBehavior();
  late bool _isPortrait;
  late ThemeData theme;

  static const List<_SettingsModel> _coreItems = [
    _SettingsModel(
      type: .privacySetting,
      subtitle: '账号、黑名单',
      icon: Icon(Icons.privacy_tip_outlined),
      accent: Color(0xFF3482FF),
    ),
    _SettingsModel(
      type: .recommendSetting,
      subtitle: '推荐来源（web/app）、刷新保留内容、过滤器',
      icon: Icon(Icons.explore_outlined),
      accent: Color(0xFF28B463),
    ),
    _SettingsModel(
      type: .videoSetting,
      subtitle: '画质、音质、解码、缓冲、音频输出等',
      icon: Icon(Icons.video_settings_outlined),
      accent: Color(0xFFFF7A2F),
    ),
    _SettingsModel(
      type: .playSetting,
      subtitle: '双击/长按、全屏、后台播放、弹幕、字幕、底部进度条等',
      icon: Icon(Icons.touch_app_outlined),
      accent: Color(0xFF7B61FF),
    ),
    _SettingsModel(
      type: .dmSetting,
      subtitle: '点击弹幕、弹幕行高、彩色弹幕、合并弹幕',
      icon: Icon(CustomIcons.dm_settings),
      accent: Color(0xFF00ACC1),
    ),
    _SettingsModel(
      type: .replySetting,
      subtitle: '过滤、屏蔽、记录、默认展示等',
      icon: Icon(Icons.comment_outlined),
      accent: Color(0xFF5C6BC0),
    ),
    _SettingsModel(
      type: .dynSetting,
      subtitle: '过滤、屏蔽、默认展示等',
      icon: Icon(CustomIcons.motion_photos_on_outlined),
      accent: Color(0xFFEC407A),
    ),
  ];

  static const List<_SettingsModel> _appearanceItems = [
    _SettingsModel(
      type: .styleSetting,
      subtitle: '横屏适配（平板）、侧栏、列宽、首页、动态红点、主题、字号、图片、帧率等',
      icon: Icon(Icons.style_outlined),
      accent: Color(0xFF3482FF),
    ),
    _SettingsModel(
      type: .extraSetting,
      subtitle: '震动、搜索、收藏、ai、评论、动态、代理、更新检查等',
      icon: Icon(Icons.extension_outlined),
      accent: Color(0xFFFF9800),
    ),
    _SettingsModel(
      type: .webdavSetting,
      subtitle: '备份与同步应用设置',
      icon: Icon(MdiIcons.databaseCogOutline),
      accent: Color(0xFF26A69A),
    ),
  ];

  static const _SettingsModel _aboutItem = _SettingsModel(
    type: .about,
    icon: Icon(Icons.info_outline),
    accent: Color(0xFF3482FF),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    theme = Theme.of(context);
    _isPortrait = MediaQuery.isPortraitOf(context);
  }

  @override
  Widget build(BuildContext context) {
    final miuix = MiuixTheme.of(context).colors;
    final backBtn = MiuixIconButton(
      onPressed: Get.back,
      child: Icon(
        Icons.arrow_back_ios_new_rounded,
        size: 20,
        color: miuix.onSurface,
      ),
    );

    if (_isPortrait) {
      return MiuixScaffold(
        topBar: MiuixTopAppBar(
          title: '设置',
          scrollBehavior: _scrollBehavior,
          navigationIcon: backBtn,
        ),
        content: (padding) => Material(
          type: MaterialType.transparency,
          child: MiuixScrollBehaviorListener(
            behavior: _scrollBehavior,
            child: Padding(
              padding: EdgeInsets.only(top: padding.top),
              child: ViewSafeArea.horizontal(child: _buildList()),
            ),
          ),
        ),
      );
    }

    return MiuixScaffold(
      topBar: MiuixSmallTopAppBar(
        title: _type.title,
        navigationIcon: backBtn,
      ),
      content: (padding) => Material(
        type: MaterialType.transparency,
        child: Padding(
          padding: EdgeInsets.only(top: padding.top),
          child: ViewSafeArea.horizontal(
            child: SettingLayout(
              left: _buildList(),
              dividerColor: miuix.dividerLine.withValues(alpha: 0.6),
              right: switch (_type) {
                .webdavSetting => const WebDavSettingPage(showAppBar: false),
                .about => const AboutPage(showAppBar: false),
                _ => CommonSetting(settingType: _type, showAppBar: false),
              },
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _scrollBehavior.state.dispose();
    _noAccount.close();
    super.dispose();
  }

  void _toPage(SettingType type) {
    if (_isPortrait) {
      Get.to(
        () => switch (type) {
          .webdavSetting => const WebDavSettingPage(),
          .about => const AboutPage(),
          _ => CommonSetting(settingType: type),
        },
      );
    } else {
      _type = type;
      setState(() {});
    }
  }

  Widget _buildPreferenceItem(_SettingsModel item) {
    final selected = !_isPortrait && item.type == _type;
    final miuix = MiuixTheme.of(context).colors;
    final pref = MiuixArrowPreference(
      title: item.type.title,
      summary: item.subtitle,
      startAction: MiuixIconBadge(
        icon: item.icon,
        color: item.accent,
        size: 34,
        iconSize: 19,
        cornerRadius: 10,
      ),
      onClick: () => _toPage(item.type),
    );
    if (!selected) return pref;
    return ColoredBox(
      color: miuix.tertiaryContainer.withValues(alpha: 0.55),
      child: pref,
    );
  }

  Widget _buildList() {
    final miuix = MiuixTheme.of(context).colors;
    return CustomScrollView(
      slivers: [
        SliverList.list(
          children: [
            _buildSearchItem(),
            const MiuixSmallTitle('内容与播放'),
            MiuixGroupedCard(
              dividerIndent: 62,
              children: _coreItems.map(_buildPreferenceItem).toList(),
            ),
            const SizedBox(height: 8),
            const MiuixSmallTitle('外观与扩展'),
            MiuixGroupedCard(
              dividerIndent: 62,
              children: _appearanceItems.map(_buildPreferenceItem).toList(),
            ),
            const SizedBox(height: 8),
            const MiuixSmallTitle('账号与关于'),
            Obx(
              () => MiuixGroupedCard(
                dividerIndent: 62,
                children: [
                  MiuixArrowPreference(
                    title: '切换账号',
                    startAction: const MiuixIconBadge(
                      icon: Icon(Icons.switch_account_outlined),
                      color: Color(0xFF3482FF),
                      size: 34,
                      iconSize: 19,
                      cornerRadius: 10,
                    ),
                    onClick: () =>
                        LoginPageController.switchAccountDialog(context),
                  ),
                  if (!_noAccount.value)
                    MiuixArrowPreference(
                      title: '退出登录',
                      titleColor: MiuixBasicComponentColors(
                        color: miuix.error,
                        disabledColor: miuix.error.withValues(alpha: 0.4),
                      ),
                      startAction: MiuixIconBadge(
                        icon: const Icon(Icons.logout_outlined),
                        color: miuix.error,
                        size: 34,
                        iconSize: 19,
                        cornerRadius: 10,
                      ),
                      onClick: () => _logoutDialog(context),
                    ),
                  _buildPreferenceItem(_aboutItem),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
        const ViewSliverSafeArea.bottom(),
      ],
    );
  }

  Future<void> _removeAccounts(Set<LoginAccount> accounts) async {
    await Accounts.deleteAll(accounts);
    if (mounted) _noAccount.value = Accounts.account.isEmpty;
  }

  static Future<LoginAccount?> _logoutWrapper(LoginAccount account) async {
    try {
      final res = await LoginHttp.logout(account);
      return res.isSuccess ? account : null;
    } catch (e, s) {
      Utils.reportError(e, s);
      return null;
    }
  }

  Future<void> _logoutDialog(BuildContext context) async {
    final result = await showDialog<Set<LoginAccount>>(
      context: context,
      builder: (context) => MultiSelectDialog<LoginAccount>(
        title: '选择要登出的账号uid',
        initValues: const Iterable.empty(),
        values: {
          for (final i in Accounts.account.values) i: i.mid.toString(),
        },
      ),
    );
    if (!context.mounted || result == null || result.isEmpty) return;

    showDialog(
      context: context,
      builder: (context) {
        final miuix = MiuixTheme.of(context).colors;
        return MiuixDialogShell(
          title: '退出登录',
          summary:
              "确认要退出以下账号登录吗？\n\n${result.map((i) => i.mid).join('\n')}",
          actions: [
            MiuixDialogSecondaryButton(
              text: '取消',
              onPressed: Get.back,
            ),
            MiuixDialogSecondaryButton(
              text: '仅登出',
              textColor: miuix.error,
              onPressed: () {
                Get.back();
                _removeAccounts(result);
              },
            ),
            MiuixDialogPrimaryButton(
              text: '确认',
              isDestructive: true,
              onPressed: () async {
                SmartDialog.showLoading();
                final res = await Future.wait(result.map(_logoutWrapper));
                SmartDialog.dismiss();
                final logoutAccounts = res.nonNulls.toSet();
                if (logoutAccounts.isEmpty) {
                  SmartDialog.showToast('所选账号均退出登录失败');
                } else {
                  Get.back();
                  _removeAccounts(logoutAccounts);
                  if (logoutAccounts.length != result.length) {
                    result.removeWhere(logoutAccounts.contains);
                    SmartDialog.showToast(
                      '账号 ${result.map((i) => i.mid).join(",")} 退出登录失败',
                    );
                  }
                }
              },
            ),
          ],
        );
      },
    );
  }

  Widget _buildSearchItem() {
    final miuix = MiuixTheme.of(context).colors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 8),
      child: MiuixPressable(
        onPressed: () => Get.toNamed('/settingsSearch'),
        feedbackType: MiuixPressFeedbackType.sink,
        sinkAmount: 0.98,
        shape: const MiuixSquircleBorder(cornerRadius: 22),
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: miuix.surfaceContainer,
            shape: MiuixSquircleBorder(
              cornerRadius: 22,
              side: BorderSide(
                color: miuix.dividerLine.withValues(alpha: 0.45),
                width: 0.75,
              ),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 16),
            child: Row(
              children: [
                MiuixIcon(
                  vector: MiuixIcons.basic.search,
                  size: 18,
                  tint: miuix.onSurfaceVariantActions,
                ),
                const SizedBox(width: 10),
                Text(
                  '搜索设置项',
                  style: TextStyle(
                    fontSize: 15,
                    color: miuix.onSurfaceVariantSummary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
