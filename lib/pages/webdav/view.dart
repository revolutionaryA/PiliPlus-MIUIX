import 'package:PiliPlus/common/widgets/miuix/miuix_widgets.dart';
import 'package:PiliPlus/common/widgets/view_insets_safe_area.dart';
import 'package:PiliPlus/common/widgets/view_sliver_safe_area.dart';
import 'package:PiliPlus/pages/webdav/webdav.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:PiliPlus/utils/storage_key.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:flutter_miuix/miuix.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

class WebDavSettingPage extends StatefulWidget {
  const WebDavSettingPage({
    super.key,
    this.showAppBar = true,
  });

  final bool showAppBar;

  @override
  State<WebDavSettingPage> createState() => _WebDavSettingPageState();
}

class _WebDavSettingPageState extends State<WebDavSettingPage> {
  final _uriCtr = TextEditingController(text: Pref.webdavUri);
  final _usernameCtr = TextEditingController(text: Pref.webdavUsername);
  final _passwordCtr = TextEditingController(text: Pref.webdavPassword);
  final _directoryCtr = TextEditingController(text: Pref.webdavDirectory);
  bool _obscureText = true;

  @override
  void dispose() {
    _uriCtr.dispose();
    _usernameCtr.dispose();
    _passwordCtr.dispose();
    _directoryCtr.dispose();
    super.dispose();
  }

  Future<void> _saveConfig() async {
    await GStorage.setting.putAll({
      SettingBoxKey.webdavUri: _uriCtr.text,
      SettingBoxKey.webdavUsername: _usernameCtr.text,
      SettingBoxKey.webdavPassword: _passwordCtr.text,
      SettingBoxKey.webdavDirectory: _directoryCtr.text,
    });
    if (_uriCtr.text.isEmpty) {
      SmartDialog.showToast('已保存');
      return;
    }
    try {
      final res = await WebDav().init();
      if (res.first) {
        SmartDialog.showToast('配置成功');
      } else {
        SmartDialog.showToast('配置失败: ${res.second}');
      }
    } catch (e) {
      SmartDialog.showToast('配置失败: ${e.toString()}');
    }
  }

  Widget _buildFieldRow({
    required String label,
    required TextEditingController controller,
    required String hint,
    bool obscureText = false,
    Iterable<String>? autofillHints,
    Widget? suffix,
  }) {
    final miuix = MiuixTheme.of(context).colors;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 68,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: miuix.onSurfaceContainer,
              ),
            ),
          ),
          Expanded(
            child: TextField(
              controller: controller,
              obscureText: obscureText,
              autofillHints: autofillHints,
              style: TextStyle(fontSize: 15, color: miuix.onSurface),
              decoration: InputDecoration(
                filled: false,
                hintText: hint,
                hintStyle: TextStyle(
                  fontSize: 14.5,
                  color: miuix.onSurfaceVariantSummary.withValues(alpha: 0.75),
                ),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
          ?suffix,
        ],
      ),
    );
  }

  List<Widget> _buildSlivers(bool showAppBar) {
    final miuix = MiuixTheme.of(context).colors;
    return [
      ViewSliverSafeArea.bottom(
        left: showAppBar,
        right: showAppBar,
        sliver: SliverList.list(
          children: [
            const MiuixSectionHeader(
              '服务器配置',
              padding: EdgeInsets.fromLTRB(28, 12, 20, 7),
            ),
            MiuixGroupedCard(
              dividerIndent: 16,
              children: [
                _buildFieldRow(
                  label: '地址',
                  controller: _uriCtr,
                  hint: 'https://dav.example.com',
                ),
                _buildFieldRow(
                  label: '用户',
                  controller: _usernameCtr,
                  hint: '账号用户名',
                ),
                _buildFieldRow(
                  label: '密码',
                  controller: _passwordCtr,
                  hint: '应用密码或访问令牌',
                  obscureText: _obscureText,
                  autofillHints: const [AutofillHints.password],
                  suffix: MiuixIconButton(
                    onPressed: () =>
                        setState(() => _obscureText = !_obscureText),
                    minWidth: 34,
                    minHeight: 34,
                    child: Icon(
                      _obscureText
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      size: 19,
                      color: miuix.onSurfaceVariantSummary,
                    ),
                  ),
                ),
                _buildFieldRow(
                  label: '路径',
                  controller: _directoryCtr,
                  hint: '/PiliPlus',
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
              child: MiuixDialogPrimaryButton(
                text: '保存并校验连接',
                onPressed: _saveConfig,
              ),
            ),
            const MiuixSectionHeader('数据操作'),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    child: MiuixDialogSecondaryButton(
                      text: '备份设置',
                      onPressed: WebDav().backup,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: MiuixDialogSecondaryButton(
                      text: '恢复设置',
                      onPressed: WebDav().restore,
                    ),
                  ),
                ],
              ),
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
        child: ViewInsetsSafeArea(
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            ),
            slivers: _buildSlivers(false),
          ),
        ),
      );
    }

    return ViewInsetsSafeArea(
      child: MiuixSliverPage(
        title: 'WebDAV 备份',
        onBack: Get.back,
        slivers: _buildSlivers(true),
      ),
    );
  }
}
