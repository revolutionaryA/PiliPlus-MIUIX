import 'package:PiliPlus/models/common/setting_type.dart';
import 'package:PiliPlus/pages/setting/models/dm_settings.dart';
import 'package:PiliPlus/pages/setting/models/dyn_settings.dart';
import 'package:PiliPlus/pages/setting/models/extra_settings.dart';
import 'package:PiliPlus/pages/setting/models/model.dart';
import 'package:PiliPlus/pages/setting/models/play_settings.dart';
import 'package:PiliPlus/pages/setting/models/privacy_settings.dart';
import 'package:PiliPlus/pages/setting/models/recommend_settings.dart';
import 'package:PiliPlus/pages/setting/models/reply_settings.dart';
import 'package:PiliPlus/pages/setting/models/style_settings.dart';
import 'package:PiliPlus/pages/setting/models/video_settings.dart';

class SettingSection {
  const SettingSection({
    this.title,
    required this.items,
  });

  final String? title;
  final List<SettingsModel> items;
}

class SettingSubPageGroup {
  const SettingSubPageGroup({
    required this.title,
    required this.sections,
  });

  final String title;
  final List<SettingSection> sections;

  int get itemCount => sections.fold(0, (sum, s) => sum + s.items.length);

  List<SettingsModel> get allItems => [
    for (final s in sections) ...s.items,
  ];
}

class SettingCategoryBundle {
  const SettingCategoryBundle({
    required this.primarySections,
    this.subPages = const [],
    this.searchableExtras = const [],
  });

  final List<SettingSection> primarySections;
  final List<SettingSubPageGroup> subPages;
  final List<SettingsModel> searchableExtras;

  List<SettingsModel> get allItems => [
    ...searchableExtras,
    for (final s in primarySections) ...s.items,
    for (final p in subPages) ...p.allItems,
  ];
}

/// Curated, ultra-minimal iOS Settings architecture: keeps ~50 high-impact,
/// genuinely useful controls while intentionally pruning low-value geek flags
/// and redundant sub-options so every screen stays calm and immediately clear.
abstract final class SettingRegistry {
  static SettingCategoryBundle bundleFor(SettingType type) {
    return switch (type) {
      .appearance => _buildAppearance(),
      .playback => _buildPlayback(),
      .interaction => _buildInteraction(),
      .contentFilter => _buildContentFilter(),
      .general => _buildGeneral(),
      .webdavSetting || .about => throw UnimplementedError(),
    };
  }

  static List<SettingsModel> get allSearchableSettings => [
    ..._buildAppearance().allItems,
    ..._buildPlayback().allItems,
    ..._buildInteraction().allItems,
    ..._buildContentFilter().allItems,
    ..._buildGeneral().allItems,
  ];

  static List<SettingsModel> _take(
    List<SettingsModel> pool,
    List<String> titles,
  ) {
    final result = <SettingsModel>[];
    for (final target in titles) {
      final idx = pool.indexWhere((e) => e.effectiveTitle == target);
      if (idx != -1) {
        result.add(pool.removeAt(idx));
      }
    }
    return result;
  }

  static List<SettingSection> _compact(List<SettingSection> sections) =>
      sections.where((s) => s.items.isNotEmpty).toList();

  static List<SettingSubPageGroup> _compactSubPages(
    List<SettingSubPageGroup> pages,
  ) => pages.where((p) => p.itemCount > 0).toList();

  static SettingCategoryBundle _buildAppearance() {
    final pool = List<SettingsModel>.of(styleSettings);
    // Controlled directly by AppearanceHeroCard, kept searchable.
    final heroIndexed = _take(pool, ['深浅外观']);

    return SettingCategoryBundle(
      primarySections: _compact([
        SettingSection(
          title: '显示',
          items: _take(pool, [
            '纯黑深色模式',
            '播放页强制深色',
            '屏幕刷新率',
            '渲染性能档位',
            '动效风格',
            '页面过渡动画',
            '字体与字号',
            '界面缩放',
          ]),
        ),
        SettingSection(
          title: '图片',
          items: _take(pool, [
            '封面清晰度',
            '大图清晰度',
            '深色模式图片降亮',
          ]),
        ),
        SettingSection(
          title: '导航与布局',
          items: _take(pool, [
            '导航方式',
            '隐藏侧边栏文字',
            '启动后默认页面',
            '首页频道管理',
            '底部导航栏',
            '悬浮底栏',
            '底栏始终显示文字',
            '滚动隐藏顶部栏',
            '滚动隐藏底部栏',
            '横屏适配',
            '我的页显示模块',
            '动态页启用瀑布流',
          ]),
        ),
      ]),
      searchableExtras: heroIndexed,
    );
  }

  static SettingCategoryBundle _buildPlayback() {
    final videoPool = List<SettingsModel>.of(videoSettings);
    final playPool = List<SettingsModel>.of(playSettings);

    final primary = _compact([
      SettingSection(
        title: '清晰度',
        items: _take(videoPool, [
          'Wi-Fi 默认画质',
          '流量默认画质',
          'Wi-Fi 默认音质',
          '流量默认音质',
          '免登录1080P',
        ]),
      ),
      SettingSection(
        title: '播放与手势',
        items: _take(playPool, [
          '自动播放',
          '默认播放倍速',
          '播完后动作',
          '自动启用字幕',
          '底部迷你进度条',
          '双击快退/快进',
          '左右侧滑动调节亮度/音量',
        ]),
      ),
      SettingSection(
        title: '全屏与后台',
        items: _take(playPool, [
          '默认全屏方向',
          '开播自动全屏',
          '后台继续播放',
          '退回桌面开启画中画',
        ]),
      ),
    ]);

    final subPages = _compactSubPages([
      SettingSubPageGroup(
        title: '解码与线路',
        sections: _compact([
          SettingSection(
            items: [
              ..._take(videoPool, [
                '硬件加速解码',
                '硬解模式',
                '首选解码格式',
              ]),
              ..._take(playPool, ['画质增强（超分辨率）']),
              ..._take(videoPool, [
                'CDN 线路设置',
                'CDN 测速',
                '直播默认画质',
                '点播缓冲大小',
                '点播缓冲时长',
                '音画自动同步',
              ]),
            ],
          ),
        ]),
      ),
    ]);

    return SettingCategoryBundle(
      primarySections: primary,
      subPages: subPages,
    );
  }

  static SettingCategoryBundle _buildInteraction() {
    final dmPool = List<SettingsModel>.of(dmSettings);
    final replyPool = List<SettingsModel>.of(replySettings);
    final dynPool = List<SettingsModel>.of(dynSettings);

    final primary = _compact([
      SettingSection(
        title: '弹幕',
        items: _take(dmPool, [
          '默认开启弹幕',
          '启用点击弹幕',
          '显示会员彩色弹幕',
          '合并弹幕',
          '弹幕行高',
        ]),
      ),
      SettingSection(
        title: '评论',
        items: [
          ..._take(replyPool, [
            '评论默认排序',
            '楼中楼默认排序',
            '评论折叠行数',
            '显示视频评论',
          ]),
        ],
      ),
      SettingSection(
        title: '动态',
        items: [
          ..._take(dynPool, [
            '默认动态分类',
            '检查未读动态',
          ]),
        ],
      ),
    ]);

    return SettingCategoryBundle(primarySections: primary);
  }

  static SettingCategoryBundle _buildContentFilter() {
    final rcmdPool = List<SettingsModel>.of(recommendSettings);
    final replyPool = List<SettingsModel>.of(replySettings);
    final dynPool = List<SettingsModel>.of(dynSettings);
    final extraPool = List<SettingsModel>.of(extraSettings);
    final privacyPool = List<SettingsModel>.of(privacySettings);

    final primary = _compact([
      SettingSection(
        title: '智能跳过',
        items: _take(extraPool, [
          '自动跳过广告片段（空降助手）',
          '自动跳过番剧片头/片尾',
          '开启 AI 视频总结',
        ]),
      ),
      SettingSection(
        title: '屏蔽',
        items: [
          ..._take(rcmdPool, ['推荐内容来源']),
          ..._take(replyPool, ['屏蔽带货评论']),
          ..._take(dynPool, ['屏蔽带货动态']),
          ..._take(privacyPool, ['黑名单管理']),
        ],
      ),
    ]);

    return SettingCategoryBundle(
      primarySections: _compact([
        ...primary,
        SettingSection(
          title: '关键词屏蔽',
          items: [
            ..._take(rcmdPool, ['标题关键词过滤', '分区关键词过滤']),
            ..._take(replyPool, ['评论关键词过滤']),
            ..._take(dynPool, ['动态关键词过滤']),
          ],
        ),
      ]),
    );
  }

  static SettingCategoryBundle _buildGeneral() {
    final extraPool = List<SettingsModel>.of(extraSettings);

    final primary = _compact([
      SettingSection(
        items: _take(extraPool, [
          '触感反馈',
          '手势侧滑返回',
          '一键快速收藏',
          '用系统浏览器打开链接',
          '保存图片不弹窗',
        ]),
      ),
      SettingSection(
        title: '搜索',
        items: _take(extraPool, [
          '搜索建议',
          '记录搜索历史',
        ]),
      ),
      SettingSection(
        title: '缓存与网络',
        items: _take(extraPool, [
          '最大缓存大小',
          '允许三方APP访问私有存储',
          '设置代理',
          '检查更新',
        ]),
      ),
    ]);

    return SettingCategoryBundle(primarySections: primary);
  }
}
