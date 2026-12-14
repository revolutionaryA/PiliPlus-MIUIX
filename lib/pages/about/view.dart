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
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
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
  late final MiuixExitUntilCollapsedScrollBehavior _scrollBehavior =
      miuixScrollBehavior();

  late int _pressCount = 0;

  @override
  void initState() {
    super.initState();
    getCacheSize();
  }

  @override
  void dispose() {
    _scrollBehavior.state.dispose();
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

  Widget _buildBody(bool showAppBar) {
    final miuix = MiuixTheme.of(context).colors;
    return Material(
      type: MaterialType.transparency,
      child: CustomScrollView(
        slivers: [
          ViewSliverSafeArea.bottom(
            left: showAppBar,
            right: showAppBar,
            sliver: SliverList.list(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                  child: MiuixCard(
                    cornerRadius: 20,
                    insideMargin: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 22,
                    ),
                    child: Column(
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
                          child: ClipPath(
                            clipper: const ShapeBorderClipper(
                              shape: MiuixSquircleBorder(cornerRadius: 24),
                            ),
                            child: Image.asset(
                              width: 88,
                              height: 88,
                              excludeFromSemantics: true,
                              cacheWidth: 88.cacheSize(context),
                              Assets.logo,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          '${Constants.appName} · MIUIX',
                          textAlign: TextAlign.center,
                          style: MiuixTheme.of(context).textStyles.title3
                              .copyWith(
                                fontWeight: FontWeight.w700,
                                color: miuix.onSurfaceContainer,
                              ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              '使用 Flutter 开发的 HyperOS 风格 B 站客户端',
                              style: TextStyle(
                                fontSize: 13,
                                color: miuix.onSurfaceVariantSummary,
                              ),
                              semanticsLabel: '与你一起，发现不一样的世界',
                            ),
                            const SizedBox(width: 4),
                            Icon(
                              Icons.accessibility_new,
                              semanticLabel: "无障碍适配",
                              size: 16,
                              color: miuix.primary,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const MiuixSmallTitle('版本信息'),
                MiuixGroupedCard(
                  children: [
                    GestureDetector(
                      onLongPress: () => Utils.copyText(currentVersion),
                      onSecondaryTap: PlatformUtils.isMobile
                          ? null
                          : () => Utils.copyText(currentVersion),
                      child: MiuixArrowPreference(
                        title: '当前版本',
                        startAction: MiuixIconBadge(
                          icon: const Icon(Icons.commit_outlined),
                          color: miuix.primary,
                        ),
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
                            'Build Time: ${DateFormatUtils.format(BuildConfig.buildTime, format: DateFormatUtils.longFormatDs)}\nCommit Hash: ${BuildConfig.commitHash}',
                        startAction: const MiuixIconBadge(
                          icon: Icon(Icons.info_outline),
                          color: Color(0xFF28B463),
                        ),
                        onClick: () => PageUtils.launchURL(
                          '${Constants.sourceCodeUrl}/commit/${BuildConfig.commitHash}',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const MiuixSmallTitle('项目与支持'),
                MiuixGroupedCard(
                  children: [
                    MiuixArrowPreference(
                      title: 'Source Code',
                      summary: Constants.sourceCodeUrl,
                      startAction: const MiuixIconBadge(
                        icon: Icon(Icons.code),
                        color: Color(0xFF7B61FF),
                      ),
                      onClick: () => PageUtils.launchURL(Constants.sourceCodeUrl),
                    ),
                    if (Platform.isAndroid)
                      const MiuixArrowPreference(
                        title: '打开受支持的链接',
                        startAction: MiuixIconBadge(
                          icon: Icon(MdiIcons.linkBoxOutline),
                          color: Color(0xFF00ACC1),
                        ),
                        onClick: AndroidHelper.openLinkVerifySettings,
                      ),
                    MiuixArrowPreference(
                      title: '问题反馈',
                      startAction: const MiuixIconBadge(
                        icon: Icon(Icons.feedback_outlined),
                        color: Color(0xFFFF7A2F),
                      ),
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
                        summary: '长按清除日志',
                        startAction: const MiuixIconBadge(
                          icon: Icon(Icons.bug_report_outlined),
                          color: Color(0xFFEC407A),
                        ),
                        onClick: () => Get.toNamed('/logs'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const MiuixSmallTitle('数据与缓存'),
                MiuixGroupedCard(
                  children: [
                    Obx(
                      () => MiuixArrowPreference(
                        title: '清除缓存',
                        summary: '图片及网络缓存 ${cacheSize.value}',
                        startAction: const MiuixIconBadge(
                          icon: Icon(Icons.delete_outline),
                          color: Color(0xFFFF9800),
                        ),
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
                      title: '导入/导出登录信息',
                      startAction: const MiuixIconBadge(
                        icon: Icon(Icons.import_export_outlined),
                        color: Color(0xFF3482FF),
                      ),
                      onClick: () =>
                          showImportExportDialog<Map<String, dynamic>>(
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
                      title: '导入/导出设置',
                      startAction: const MiuixIconBadge(
                        icon: Icon(Icons.import_export_outlined),
                        color: Color(0xFF26A69A),
                      ),
                      onClick: () =>
                          showImportExportDialog<Map<String, dynamic>>(
                            context,
                            title: '设置',
                            localFileName: () =>
                                'setting_${DeviceUtils.platformName}',
                            onExport: GStorage.exportAllSettings,
                            onImport: GStorage.importAllJsonSettings,
                          ),
                    ),
                    MiuixArrowPreference(
                      title: '导入/导出所有数据',
                      startAction: const MiuixIconBadge(
                        icon: Icon(Icons.archive_outlined),
                        color: Color(0xFF5C6BC0),
                      ),
                      onClick: () => showDataImportExportDialog(context),
                    ),
                    MiuixArrowPreference(
                      title: '重置所有设置',
                      titleColor: MiuixBasicComponentColors(
                        color: miuix.error,
                        disabledColor: miuix.error.withValues(alpha: 0.4),
                      ),
                      startAction: MiuixIconBadge(
                        icon: const Icon(Icons.settings_backup_restore_outlined),
                        color: miuix.error,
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
                                color: miuix.dividerLine.withValues(alpha: 0.5),
                              ),
                              MiuixBasicComponent(
                                title: '重置所有数据（含登录信息）',
                                titleColor: MiuixBasicComponentColors(
                                  color: miuix.error,
                                  disabledColor: miuix.error.withValues(
                                    alpha: 0.4,
                                  ),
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
                const SizedBox(height: 16),
              ],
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
        title: '关于',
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
