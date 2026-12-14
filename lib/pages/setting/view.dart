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
  late SettingType _type = .appearance;
  final RxBool _noAccount = Accounts.account.isEmpty.obs;
  late bool _isPortrait;

  static const List<_SettingsModel> _experienceItems = [
    _SettingsModel(
      type: .appearance,
      subtitle: '主题、排版与导航',
      icon: Icon(Icons.palette_outlined),
      accent: Color(0xFF007AFF),
    ),
    _SettingsModel(
      type: .videoQuality,
      subtitle: '画质、音质与硬解',
      icon: Icon(Icons.high_quality_outlined),
      accent: Color(0xFF5856D6),
    ),
    _SettingsModel(
      type: .playback,
      subtitle: '全屏、后台与手势',
      icon: Icon(Icons.play_circle_outline_rounded),
      accent: Color(0xFF30B0C7),
    ),
    _SettingsModel(
      type: .interaction,
      subtitle: '弹幕、评论与动态',
      icon: Icon(CustomIcons.dm_settings),
      accent: Color(0xFF5E5CE6),
    ),
  ];

  static const List<_SettingsModel> _contentSystemItems = [
    _SettingsModel(
      type: .contentFilter,
      subtitle: '推荐流、空降助手与屏蔽',
      icon: Icon(Icons.tune_rounded),
      accent: Color(0xFF34C759),
    ),
    _SettingsModel(
      type: .general,
      subtitle: '搜索、缓存、隐私与网络',
      icon: Icon(Icons.settings_outlined),
      accent: Color(0xFF8E8E93),
    ),
  ];

  static const _SettingsModel _webdavItem = _SettingsModel(
    type: .webdavSetting,
    subtitle: '云端同步与恢复',
    icon: Icon(MdiIcons.cloudSyncOutline),
    accent: Color(0xFF5AC8FA),
  );

  static const _SettingsModel _aboutItem = _SettingsModel(
    type: .about,
    icon: Icon(Icons.info_outline_rounded),
    accent: Color(0xFF8E8E93),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _isPortrait = MediaQuery.isPortraitOf(context);
  }

  @override
  void dispose() {
    _noAccount.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final miuix = MiuixTheme.of(context).colors;

    if (_isPortrait) {
      return MiuixSliverPage(
        title: '设置',
        onBack: Get.back,
        slivers: [
          SliverToBoxAdapter(
            child: ViewSafeArea.horizontal(child: _buildSearchItem()),
          ),
          ViewSliverSafeArea.bottom(
            sliver: SliverList.list(
              children: _buildGroupedSections(),
            ),
          ),
        ],
      );
    }

    return Scaffold(
      backgroundColor: miuix.surface,
      appBar: AppBar(
        backgroundColor: miuix.surface,
        leading: MiuixIconButton(
          onPressed: Get.back,
          child: Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 19,
            color: miuix.onSurface,
          ),
        ),
        title: Text(_type.title),
      ),
      body: ViewSafeArea.horizontal(
        child: SettingLayout(
          left: CustomScrollView(
            physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            ),
            slivers: [
              SliverToBoxAdapter(child: _buildSearchItem()),
              SliverList.list(children: _buildGroupedSections()),
              const ViewSliverSafeArea.bottom(),
            ],
          ),
          dividerColor: miuix.dividerLine.withValues(alpha: 0.55),
          right: switch (_type) {
            .webdavSetting => const WebDavSettingPage(showAppBar: false),
            .about => const AboutPage(showAppBar: false),
            _ => CommonSetting(settingType: _type, showAppBar: false),
          },
        ),
      ),
    );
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
      insideMargin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      startAction: MiuixIconBadge(
        icon: item.icon,
        color: item.accent,
        size: 30,
        iconSize: 17,
        cornerRadius: 8.5,
      ),
      onClick: () => _toPage(item.type),
    );
    if (!selected) return pref;
    return ColoredBox(
      color: miuix.tertiaryContainer.withValues(alpha: 0.5),
      child: pref,
    );
  }

  List<Widget> _buildGroupedSections() {
    final miuix = MiuixTheme.of(context).colors;
    return [
      const MiuixSectionHeader(
        '体验与外观',
        padding: EdgeInsets.fromLTRB(28, 12, 20, 7),
      ),
      MiuixGroupedCard(
        dividerIndent: 58,
        children: _experienceItems.map(_buildPreferenceItem).toList(),
      ),
      const MiuixSectionHeader('内容与系统'),
      MiuixGroupedCard(
        dividerIndent: 58,
        children: _contentSystemItems.map(_buildPreferenceItem).toList(),
      ),
      const MiuixSectionHeader('同步与账号'),
      Obx(
        () => MiuixGroupedCard(
          dividerIndent: 58,
          children: [
            _buildPreferenceItem(_webdavItem),
            MiuixArrowPreference(
              title: '切换账号',
              insideMargin: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
              startAction: const MiuixIconBadge(
                icon: Icon(Icons.switch_account_outlined),
                color: Color(0xFF007AFF),
                size: 30,
                iconSize: 17,
                cornerRadius: 8.5,
              ),
              onClick: () => LoginPageController.switchAccountDialog(context),
            ),
            if (!_noAccount.value)
              MiuixArrowPreference(
                title: '退出登录',
                insideMargin: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                titleColor: MiuixBasicComponentColors(
                  color: miuix.error,
                  disabledColor: miuix.error.withValues(alpha: 0.4),
                ),
                startAction: MiuixIconBadge(
                  icon: const Icon(Icons.logout_rounded),
                  color: miuix.error,
                  size: 30,
                  iconSize: 17,
                  cornerRadius: 8.5,
                ),
                onClick: () => _logoutDialog(context),
              ),
            _buildPreferenceItem(_aboutItem),
          ],
        ),
      ),
      const SizedBox(height: 24),
    ];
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
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 4),
      child: MiuixPressable(
        onPressed: () => Get.toNamed('/settingsSearch'),
        feedbackType: MiuixPressFeedbackType.sink,
        sinkAmount: 0.985,
        shape: const RoundedSuperellipseBorder(
          borderRadius: BorderRadius.all(Radius.circular(14)),
        ),
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: miuix.secondaryContainer,
            shape: const RoundedSuperellipseBorder(
              borderRadius: BorderRadius.all(Radius.circular(14)),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
            child: Row(
              children: [
                MiuixIcon(
                  vector: MiuixIcons.basic.search,
                  size: 17,
                  tint: miuix.onSurfaceVariantSummary,
                ),
                const SizedBox(width: 8),
                Text(
                  '搜索设置',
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
