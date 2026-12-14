import 'package:PiliPlus/common/widgets/miuix/miuix_widgets.dart';
import 'package:PiliPlus/common/widgets/view_insets_safe_area.dart';
import 'package:PiliPlus/common/widgets/view_sliver_safe_area.dart';
import 'package:PiliPlus/pages/search/controller.dart' show DebounceStreamState;
import 'package:PiliPlus/pages/setting/models/model.dart';
import 'package:PiliPlus/pages/setting/setting_registry.dart';
import 'package:flutter_miuix/miuix.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

class SettingsSearchPage extends StatefulWidget {
  const SettingsSearchPage({super.key});

  @override
  State<SettingsSearchPage> createState() => _SettingsSearchPageState();
}

class _SettingsSearchPageState
    extends DebounceStreamState<SettingsSearchPage, String> {
  final _textEditingController = TextEditingController();
  final RxList<SettingsModel> _list = <SettingsModel>[].obs;
  final RxString _query = ''.obs;
  late final List<SettingsModel> _settings =
      SettingRegistry.allSearchableSettings;

  @override
  void onValueChanged(String value) {
    final trimmed = value.trim().toLowerCase();
    _query.value = trimmed;
    if (trimmed.isEmpty) {
      _list.clear();
    } else {
      _list.value = _settings
          .where(
            (item) =>
                item.effectiveTitle.toLowerCase().contains(trimmed) ||
                item.effectiveSubtitle?.toLowerCase().contains(trimmed) == true,
          )
          .toList();
    }
  }

  @override
  void dispose() {
    _textEditingController.dispose();
    _query.close();
    _list.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final miuix = MiuixTheme.of(context).colors;
    return Scaffold(
      backgroundColor: miuix.surface,
      appBar: AppBar(
        backgroundColor: miuix.surface,
        surfaceTintColor: Colors.transparent,
        leading: MiuixIconButton(
          onPressed: Get.back,
          child: Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 19,
            color: miuix.onSurface,
          ),
        ),
        titleSpacing: 0,
        title: Padding(
          padding: const EdgeInsets.only(right: 16),
          child: SizedBox(
            height: 38,
            child: DecoratedBox(
              decoration: ShapeDecoration(
                color: miuix.secondaryContainer,
                shape: const RoundedSuperellipseBorder(
                  borderRadius: BorderRadius.all(Radius.circular(13)),
                ),
              ),
              child: TextField(
                autofocus: true,
                controller: _textEditingController,
                textAlignVertical: TextAlignVertical.center,
                style: TextStyle(fontSize: 15, color: miuix.onSurface),
                onChanged: ctr!.add,
                decoration: InputDecoration(
                  isDense: true,
                  filled: false,
                  hintText: '搜索全部设置（画质、弹幕、导航栏、屏蔽…）',
                  hintStyle: TextStyle(
                    fontSize: 14.5,
                    color: miuix.onSurfaceVariantSummary,
                  ),
                  prefixIcon: Padding(
                    padding: const EdgeInsets.only(left: 12, right: 6),
                    child: MiuixIcon(
                      vector: MiuixIcons.basic.search,
                      size: 16,
                      tint: miuix.onSurfaceVariantSummary,
                    ),
                  ),
                  prefixIconConstraints: const BoxConstraints(
                    minWidth: 34,
                    minHeight: 34,
                  ),
                  suffixIcon: Obx(
                    () => _query.value.isEmpty
                        ? const SizedBox.shrink()
                        : MiuixIconButton(
                            onPressed: () {
                              _textEditingController.clear();
                              _query.value = '';
                              _list.clear();
                            },
                            minWidth: 32,
                            minHeight: 32,
                            child: Icon(
                              Icons.cancel_rounded,
                              size: 17,
                              color: miuix.onSurfaceVariantActions,
                            ),
                          ),
                  ),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 9),
                ),
              ),
            ),
          ),
        ),
      ),
      body: MinimalistSettingScope(
        hideLeadingIcons: true,
        child: ViewInsetsSafeArea(
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            ),
            slivers: [
              ViewSliverSafeArea.bottom(
                sliver: Obx(() {
                  if (_query.value.isEmpty) {
                    return SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(
                        child: Text(
                          '输入关键词，快速直达常用或高级设置',
                          style: TextStyle(
                            fontSize: 13.5,
                            color: miuix.onSurfaceVariantSummary,
                          ),
                        ),
                      ),
                    );
                  }
                  if (_list.isEmpty) {
                    return SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(
                        child: Text(
                          '未找到与「${_query.value}」相关的设置',
                          style: TextStyle(
                            fontSize: 13.5,
                            color: miuix.onSurfaceVariantSummary,
                          ),
                        ),
                      ),
                    );
                  }
                  return SliverPadding(
                    padding: const EdgeInsets.only(top: 12, bottom: 24),
                    sliver: SliverToBoxAdapter(
                      child: MiuixGroupedCard(
                        dividerIndent: 16,
                        children: [
                          for (final item in _list) item.widget,
                        ],
                      ),
                    ),
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
