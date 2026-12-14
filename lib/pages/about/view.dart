import 'dart:async';
import 'dart:io';

import 'package:PiliPlus/build_config.dart';
import 'package:PiliPlus/common/assets.dart';
import 'package:PiliPlus/common/constants.dart';
import 'package:PiliPlus/common/widgets/dialog/dialog.dart';
import 'package:PiliPlus/common/widgets/dialog/export_import.dart';
import 'package:PiliPlus/common/widgets/miuix/miuix_widgets.dart';
import 'package:PiliPlus/common/widgets/view_sliver_safe_area.dart';
import 'package:PiliPlus/services/logger.dart';
import 'package:PiliPlus/utils/accounts.dart';
import 'package:PiliPlus/utils/android/bindings.g.dart';
import 'package:PiliPlus/utils/app_scheme.dart';
import 'package:PiliPlus/utils/cache_manager.dart';
import 'package:PiliPlus/utils/date_utils.dart';
import 'package:PiliPlus/utils/device_utils.dart';
import 'package:PiliPlus/utils/extension/num_ext.dart';
import 'package:PiliPlus/utils/page_utils.dart';
import 'package:PiliPlus/utils/platform_utils.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:PiliPlus/utils/update.dart';
import 'package:PiliPlus/utils/utils.dart';
import 'package:flutter_miuix/miuix.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart' hide ListTile;

class AboutPage extends StatefulWidget {
  const AboutPage({super.key, this.showAppBar = true});

  final bool showAppBar;

  @override
  State<AboutPage> createState() => _AboutPageState();
}

class _AboutPageState extends State<AboutPage> {
  final currentVersion =
      '${BuildConfig.versionName}+${BuildConfig.versionCode}';
  RxString cacheSize = ''.obs;

  late int _pressCount = 0;

  @override
  void initState() {
    super.initState();
    getCacheSize();
  }

  @override
  void dispose() {
    cacheSize.close();
    super.dispose();
  }

  void getCacheSize() {
    CacheManager.loadApplicationCache().then((res) {
      if (mounted) {
        cacheSize.value = res.formatSize;
      }
    });
  }

  void _showDialog() => showDialog(
    context: context,
    builder: (context) => MiuixDialogShell(
      title: '路由跳转',
      content: Material(
        type: MaterialType.transparency,
        child: TextField(
          autofocus: true,
          decoration: const InputDecoration(hintText: '输入 URL 或 Scheme'),
          onSubmitted: (value) {
            Get.back();
            if (value.isNotEmpty) {
              PiliScheme.routePushFromUrl(value);
            }
          },
        ),
      ),
      actions: [
        MiuixDialogSecondaryButton(
          text: '取消',
          onPressed: Get.back,
        ),
      ],
    ),
  );

  List<Widget> _buildSlivers(bool showAppBar) {
    final miuix = MiuixTheme.of(context).colors;
    const rowPadding = EdgeInsets.symmetric(horizontal: 16, vertical: 13);
    return [
      ViewSliverSafeArea.bottom(
        left: showAppBar,
        right: showAppBar,
        sliver: SliverList.list(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
              child: MiuixGroupedCard(
                margin: EdgeInsets.zero,
                cornerRadius: 20,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 22,
                ),
                showDividers: false,
                children: [
                  Column(
                    children: [
                      GestureDetector(
                        onTap: () {
                          if (++_pressCount == 5) {
                            _pressCount = 0;
                            _showDialog();
                          }
                        },
                        onSecondaryTap: PlatformUtils.isDesktop
                            ? _showDialog
                            : null,
                        child: ClipRSuperellipse(
                          borderRadius: const BorderRadius.all(
                            Radius.circular(22),
                          ),
                          child: Image.asset(
                            width: 82,
                            height: 82,
                            excludeFromSemantics: true,
                            cacheWidth: 82.cacheSize(context),
                            Assets.logo,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        '${Constants.appName} MIUIX',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.3,
                          color: miuix.onSurfaceContainer,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '极简 iOS × 类 MIUIX 风格的第三方 B 站客户端',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          color: miuix.onSurfaceVariantSummary,
                        ),
                        semanticsLabel: '与你一起，发现不一样的世界',
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const MiuixSectionHeader('版本信息'),
            MiuixGroupedCard(
              dividerIndent: 16,
              children: [
                GestureDetector(
                  onLongPress: () => Utils.copyText(currentVersion),
                  onSecondaryTap: PlatformUtils.isMobile
                      ? null
                      : () => Utils.copyText(currentVersion),
                  child: MiuixArrowPreference(
                    title: '当前版本',
                    insideMargin: rowPadding,
                    endActions: [
                      Text(
                        currentVersion,
                        style: TextStyle(
                          fontSize: 13,
                          color: miuix.onSurfaceVariantSummary,
                        ),
                      ),
                    ],
                    onClick: () => Update.checkUpdate(false),
                  ),
                ),
                GestureDetector(
                  onLongPress: () => Utils.copyText(BuildConfig.commitHash),
                  onSecondaryTap: PlatformUtils.isMobile
                      ? null
                      : () => Utils.copyText(BuildConfig.commitHash),
                  child: MiuixArrowPreference(
                    title: '构建详情',
                    summary:
                        '${DateFormatUtils.format(BuildConfig.buildTime, format: DateFormatUtils.longFormatDs)} · ${BuildConfig.commitHash.length > 9 ? BuildConfig.commitHash.substring(0, 9) : BuildConfig.commitHash}',
                    insideMargin: rowPadding,
                    onClick: () => PageUtils.launchURL(
                      '${Constants.sourceCodeUrl}/commit/${BuildConfig.commitHash}',
                    ),
                  ),
                ),
              ],
            ),
            const MiuixSectionHeader('项目与支持'),
            MiuixGroupedCard(
              dividerIndent: 16,
              children: [
                MiuixArrowPreference(
                  title: '开源代码',
                  summary: Constants.sourceCodeUrl,
                  insideMargin: rowPadding,
                  onClick: () => PageUtils.launchURL(Constants.sourceCodeUrl),
                ),
                if (Platform.isAndroid)
                  const MiuixArrowPreference(
                    title: '打开受支持的链接',
                    insideMargin: rowPadding,
                    onClick: AndroidHelper.openLinkVerifySettings,
                  ),
                MiuixArrowPreference(
                  title: '问题反馈',
                  insideMargin: rowPadding,
                  onClick: () => PageUtils.launchURL(
                    '${Constants.sourceCodeUrl}/issues',
                  ),
                ),
                GestureDetector(
                  onLongPress: LoggerUtils.clearLogs,
                  onSecondaryTap: PlatformUtils.isMobile
                      ? null
                      : LoggerUtils.clearLogs,
                  child: MiuixArrowPreference(
                    title: '错误日志',
                    summary: '长按可快速清除',
                    insideMargin: rowPadding,
                    onClick: () => Get.toNamed('/logs'),
                  ),
                ),
              ],
            ),
            const MiuixSectionHeader('数据与维护'),
            MiuixGroupedCard(
              dividerIndent: 16,
              children: [
                Obx(
                  () => MiuixArrowPreference(
                    title: '清除缓存',
                    summary: cacheSize.value.isEmpty
                        ? '图片及网络缓存'
                        : '当前已占用 ${cacheSize.value}',
                    insideMargin: rowPadding,
                    onClick: () {
                      if (cacheSize.value.isNotEmpty) {
                        showConfirmDialog(
                          context: context,
                          title: const Text('清除缓存'),
                          content: const Text('该操作将清除图片及网络请求缓存数据，确认清除？'),
                          onConfirm: () async {
                            SmartDialog.showLoading(msg: '正在清除...');
                            try {
                              await CacheManager.clearLibraryCache();
                              SmartDialog.showToast('清除成功');
                            } catch (err) {
                              SmartDialog.showToast(err.toString());
                            } finally {
                              SmartDialog.dismiss();
                            }
                            getCacheSize();
                          },
                        );
                      }
                    },
                  ),
                ),
                MiuixArrowPreference(
                  title: '导入 / 导出登录信息',
                  insideMargin: rowPadding,
                  onClick: () => showImportExportDialog<Map<String, dynamic>>(
                    context,
                    title: '登录信息',
                    localFileName: () => 'account',
                    onExport: () => Utils.jsonEncoder.convert(
                      Accounts.account.toMap(),
                    ),
                    onImport: Accounts.importJsonAccount,
                  ),
                ),
                MiuixArrowPreference(
                  title: '导入 / 导出设置',
                  insideMargin: rowPadding,
                  onClick: () => showImportExportDialog<Map<String, dynamic>>(
                    context,
                    title: '设置',
                    localFileName: () => 'setting_${DeviceUtils.platformName}',
                    onExport: GStorage.exportAllSettings,
                    onImport: GStorage.importAllJsonSettings,
                  ),
                ),
                MiuixArrowPreference(
                  title: '导入 / 导出全部数据',
                  insideMargin: rowPadding,
                  onClick: () => showDataImportExportDialog(context),
                ),
                MiuixArrowPreference(
                  title: '重置所有设置',
                  insideMargin: rowPadding,
                  titleColor: MiuixBasicComponentColors(
                    color: miuix.error,
                    disabledColor: miuix.error.withValues(alpha: 0.4),
                  ),
                  onClick: () => showDialog(
                    context: context,
                    builder: (context) => MiuixDialogShell(
                      title: '是否重置所有设置？',
                      content: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          MiuixBasicComponent(
                            title: '重置可导出的设置',
                            insideMargin: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 12,
                            ),
                            onClick: () async {
                              Get.back();
                              await Future.wait([
                                GStorage.setting.clear(),
                                GStorage.video.clear(),
                              ]);
                              SmartDialog.showToast('重置成功');
                            },
                          ),
                          MiuixHorizontalDivider(
                            thickness: 0.5,
                            color: miuix.dividerLine.withValues(alpha: 0.55),
                          ),
                          MiuixBasicComponent(
                            title: '重置所有数据（含登录信息）',
                            titleColor: MiuixBasicComponentColors(
                              color: miuix.error,
                              disabledColor: miuix.error.withValues(alpha: 0.4),
                            ),
                            insideMargin: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 12,
                            ),
                            onClick: () async {
                              Get.back();
                              await GStorage.clear();
                              SmartDialog.showToast('重置成功');
                            },
                          ),
                        ],
                      ),
                      actions: [
                        MiuixDialogSecondaryButton(
                          text: '取消',
                          onPressed: Get.back,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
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
      return ColoredBox(
        color: MiuixTheme.of(context).colors.surface,
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          slivers: _buildSlivers(false),
        ),
      );
    }
    return MiuixSliverPage(
      title: '关于',
      onBack: Get.back,
      slivers: _buildSlivers(true),
    );
  }
}
