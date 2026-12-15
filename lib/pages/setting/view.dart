import 'package:PiliPlus/common/widgets/icon/custom_icons.dart';
import 'package:PiliPlus/common/widgets/miuix/miuix_widgets.dart';
import 'package:PiliPlus/router/motion_route.dart';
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
  final Icon icon;

  const _SettingsModel({
    required this.type,
    required this.icon,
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

  static const List<_SettingsModel> _coreItems = [
    _SettingsModel(
      type: .appearance,
      icon: Icon(Icons.palette_outlined),
    ),
    _SettingsModel(
      type: .playback,
      icon: Icon(Icons.play_circle_outline_rounded),
    ),
    _SettingsModel(
      type: .interaction,
      icon: Icon(CustomIcons.dm_settings),
    ),
  ];

  static const List<_SettingsModel> _contentSystemItems = [
    _SettingsModel(
      type: .contentFilter,
      icon: Icon(Icons.tune_rounded),
    ),
    _SettingsModel(
      type: .general,
      icon: Icon(Icons.settings_outlined),
    ),
  ];

  static const _SettingsModel _webdavItem = _SettingsModel(
    type: .webdavSetting,
    icon: Icon(MdiIcons.cloudSyncOutline),
  );

  static const _SettingsModel _aboutItem = _SettingsModel(
    type: .about,
    icon: Icon(Icons.info_outline_rounded),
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
      Navigator.of(context).push(
        MotionRoute<void>(
          page: () => switch (type) {
            .webdavSetting => const WebDavSettingPage(),
            .about => const AboutPage(),
            _ => CommonSetting(settingType: type),
          },
        ),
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
      insideMargin: const EdgeInsets.symmetric(horizontal: 14, vertical: 9.5),
      startAction: MiuixIconBadge(
        icon: item.icon,
        color: miuix.primaryVariant,
        size: 28,
        iconSize: 16,
        cornerRadius: 7.5,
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
      const SizedBox(height: 10),
      MiuixGroupedCard(
        dividerIndent: 54,
        children: _coreItems.map(_buildPreferenceItem).toList(),
      ),
      const SizedBox(height: 14),
      MiuixGroupedCard(
        dividerIndent: 54,
        children: _contentSystemItems.map(_buildPreferenceItem).toList(),
      ),
      const SizedBox(height: 14),
      MiuixGroupedCard(
        dividerIndent: 54,
        children: [
          _buildPreferenceItem(_webdavItem),
          MiuixArrowPreference(
            title: '切换账号',
            insideMargin: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 9.5,
            ),
            startAction: MiuixIconBadge(
              icon: const Icon(Icons.switch_account_outlined),
              color: miuix.primaryVariant,
              size: 28,
              iconSize: 16,
              cornerRadius: 7.5,
            ),
            onClick: () => LoginPageController.switchAccountDialog(context),
          ),
          _buildPreferenceItem(_aboutItem),
        ],
      ),
      Obx(
        () => _noAccount.value
            ? const SizedBox.shrink()
            : Padding(
                padding: const EdgeInsets.only(top: 20),
                child: MiuixGroupedCard(
                  children: [
                    MiuixArrowPreference(
                      title: '退出登录',
                      insideMargin: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 9.5,
                      ),
                      titleColor: MiuixBasicComponentColors(
                        color: miuix.error,
                        disabledColor: miuix.error.withValues(alpha: 0.4),
                      ),
                      startAction: MiuixIconBadge(
                        icon: const Icon(Icons.logout_rounded),
                        color: miuix.error,
                        size: 28,
                        iconSize: 16,
                        cornerRadius: 7.5,
                      ),
                      onClick: () => _logoutDialog(context),
                    ),
                  ],
                ),
              ),
      ),
      const SizedBox(height: 20),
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
          summary: "确认要退出以下账号登录吗？\n\n${result.map((i) => i.mid).join('\n')}",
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
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 2),
      child: MiuixPressable(
        onPressed: () => Get.toNamed('/settingsSearch'),
        feedbackType: MiuixPressFeedbackType.sink,
        sinkAmount: 0.985,
        shape: const RoundedSuperellipseBorder(
          borderRadius: BorderRadius.all(Radius.circular(22)),
        ),
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: miuix.secondaryContainer,
            shape: const RoundedSuperellipseBorder(
              borderRadius: BorderRadius.all(Radius.circular(22)),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
            child: Row(
              children: [
                MiuixIcon(
                  vector: MiuixIcons.basic.search,
                  size: 16,
                  tint: miuix.onSurfaceVariantSummary,
                ),
                const SizedBox(width: 7),
                Text(
                  '搜索',
                  style: TextStyle(
                    fontSize: 14.5,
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
