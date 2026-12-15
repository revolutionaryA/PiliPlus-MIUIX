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

/// Keep the same model instances for categories, shortcuts and search.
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
    final stylePool = List<SettingsModel>.of(styleSettings);
    return SettingCategoryBundle(
      primarySections: _compact([
      SettingSection(
        title: '主题与文字',
        items: [
          ..._take(stylePool, ['纯黑深色模式', '播放页强制深色', '字体与字号', '界面缩放']),
        ],
      ),
      SettingSection(
        title: '导航与布局',
        items: [
          ..._take(stylePool, ['导航方式', '隐藏侧边栏文字', '底部导航栏', '显示底栏文字', '悬浮底栏', '滚动隐藏顶部栏', '滚动隐藏底部栏']),
        ],
      ),
      ]),
      subPages: _compactSubPages([
      SettingSubPageGroup(
        title: '首页与个人页',
        sections: [SettingSection(items: [
          ..._take(stylePool, ['启动后默认页面', '首页频道管理', '首页显示刷新按钮', '我的页显示模块', '个人主页默认标签', '动态页启用瀑布流', '横屏适配']),
        ])],
      ),
      SettingSubPageGroup(
        title: '动画与性能',
        sections: [SettingSection(items: [
          ..._take(stylePool, ['动效风格', '页面过渡动画', '首页切换页面动画', '屏幕刷新率', '渲染性能档位']),
        ])],
      ),
      SettingSubPageGroup(
        title: '图片与装饰',
        sections: [SettingSection(items: [
          ..._take(stylePool, ['封面清晰度', '大图清晰度', '深色模式图片降亮', '显示粉丝勋章', '展示头像/评论/动态装饰']),
        ])],
      ),
      ]),
      searchableExtras: _take(stylePool, ['深浅外观']),
    );
  }

  static SettingCategoryBundle _buildPlayback() {
    final playPool = List<SettingsModel>.of(playSettings);
    final videoPool = List<SettingsModel>.of(videoSettings);
    return SettingCategoryBundle(
      primarySections: _compact([
      SettingSection(
        title: '播放',
        items: [
          ..._take(playPool, ['自动播放', '默认播放倍速', '播完后动作', '自动启用字幕', '后台继续播放', '退回桌面开启画中画']),
        ],
      ),
      SettingSection(
        title: '画质',
        items: [
          ..._take(videoPool, ['Wi-Fi 默认画质', '流量默认画质', '直播默认画质', '流量直播画质', '免登录1080P']),
        ],
      ),
      ]),
      subPages: _compactSubPages([
      SettingSubPageGroup(
        title: '手势与进度条',
        sections: [SettingSection(items: [
          ..._take(playPool, ['双击快退/快进', '双击快进/快退时长', '左右侧滑动调节亮度/音量', '中间滑动进入/退出全屏', '启用双指缩小视频', '滑动快进/快退使用相对时长', '滑动快进/快退时长', '滑动跳转预览视频缩略图', '底部迷你进度条', '显示高能进度条']),
        ])],
      ),
      SettingSubPageGroup(
        title: '全屏与控件',
        sections: [SettingSection(items: [
          ..._take(playPool, ['默认全屏方向', '开播自动全屏', '播完自动退出全屏', '全屏手势反向', '全屏显示锁定按钮', '全屏显示截图按钮', '全屏显示电池电量', '延长播放控件显示时间', '画中画隐藏弹幕', '启用拖拽字幕调整底部边距']),
        ])],
      ),
      SettingSubPageGroup(
        title: '声音与音质',
        sections: [SettingSection(items: [
          ..._take(videoPool, ['Wi-Fi 默认音质', '流量默认音质']),
          ..._take(playPool, ['音量均衡', '播放器音量', '最高音量', '后台音频通知控制']),
        ])],
      ),
      SettingSubPageGroup(
        title: '解码与线路',
        sections: [SettingSection(items: [
          ..._take(videoPool, ['硬件加速解码', '硬解模式', '首选解码格式', '流量首选解码格式', '音画自动同步']),
          ..._take(playPool, ['画质增强（超分辨率）']),
          ..._take(videoPool, ['CDN 线路设置', 'CDN 测速', '点播缓冲大小', '点播缓冲时长', '直播缓冲大小', '直播缓冲时长']),
        ])],
      ),
      ]),
    );
  }

  static SettingCategoryBundle _buildInteraction() {
    final dmPool = List<SettingsModel>.of(dmSettings);
    final replyPool = List<SettingsModel>.of(replySettings);
    final dynPool = List<SettingsModel>.of(dynSettings);
    final stylePool = List<SettingsModel>.of(styleSettings);
    return SettingCategoryBundle(
      primarySections: _compact([
      SettingSection(
        title: '弹幕',
        items: [
          ..._take(dmPool, ['默认开启弹幕', '启用点击弹幕', '合并弹幕', '显示会员彩色弹幕', '弹幕行高']),
        ],
      ),
      SettingSection(
        title: '评论',
        items: [
          ..._take(replyPool, ['显示视频评论', '显示番剧评论', '评论默认排序', '楼中楼默认排序', '评论折叠行数', '默认展示评论区']),
        ],
      ),
      ]),
      subPages: _compactSubPages([
      SettingSubPageGroup(
        title: '动态与提醒',
        sections: [SettingSection(items: [
          ..._take(dynPool, ['默认动态分类', '检查未读动态', '显示动态互动内容', '详情页显示底部操作栏']),
          ..._take(stylePool, ['动态未读标记', '消息未读标记', '消息未读类型']),
        ])],
      ),
      ]),
    );
  }

  static SettingCategoryBundle _buildContentFilter() {
    final recommendPool = List<SettingsModel>.of(recommendSettings);
    final extraPool = List<SettingsModel>.of(extraSettings);
    final privacyPool = List<SettingsModel>.of(privacySettings);
    final replyPool = List<SettingsModel>.of(replySettings);
    final dynPool = List<SettingsModel>.of(dynSettings);
    return SettingCategoryBundle(
      primarySections: _compact([
      SettingSection(
        title: '首页推荐',
        items: [
          ..._take(recommendPool, ['推荐内容来源', '刷新后保留上次推荐', '显示上次看到位置']),
        ],
      ),
      SettingSection(
        title: '观看辅助',
        items: [
          ..._take(extraPool, ['自动跳过广告片段（空降助手）', '自动跳过番剧片头/片尾', '开启 AI 视频总结']),
        ],
      ),
      ]),
      subPages: _compactSubPages([
      SettingSubPageGroup(
        title: '屏蔽与黑名单',
        sections: [SettingSection(items: [
          ..._take(privacyPool, ['黑名单管理']),
          ..._take(replyPool, ['屏蔽带货评论', '屏蔽只包含@的评论', '屏蔽复制简介评论']),
          ..._take(dynPool, ['屏蔽带货动态']),
        ])],
      ),
      SettingSubPageGroup(
        title: '关键词过滤',
        sections: [SettingSection(items: [
          ..._take(recommendPool, ['标题关键词过滤', '分区关键词过滤']),
          ..._take(replyPool, ['评论关键词过滤']),
          ..._take(dynPool, ['动态关键词过滤']),
        ])],
      ),
      ]),
    );
  }

  static SettingCategoryBundle _buildGeneral() {
    final extraPool = List<SettingsModel>.of(extraSettings);
    return SettingCategoryBundle(
      primarySections: _compact([
      SettingSection(
        title: '操作',
        items: [
          ..._take(extraPool, ['触感反馈', '手势侧滑返回', '一键快速收藏', '用系统浏览器打开链接', '保存图片不弹窗', '长按/右键显示图片菜单']),
        ],
      ),
      SettingSection(
        title: '应用',
        items: [
          ..._take(extraPool, ['最大缓存大小', '检查更新']),
        ],
      ),
      ]),
      subPages: _compactSubPages([
      SettingSubPageGroup(
        title: '搜索与历史',
        sections: [SettingSection(items: [
          ..._take(extraPool, ['搜索建议', '记录搜索历史', '搜索默认词', '大家都在搜', '搜索发现']),
        ])],
      ),
      SettingSubPageGroup(
        title: '网络与文件权限',
        sections: [SettingSection(items: [
          ..._take(extraPool, ['设置代理', '连接重试次数', '连接重试间隔', '允许三方APP访问私有存储']),
        ])],
      ),
      ]),
    );
  }

  static List<({String path, SettingsModel item})> get index {
    final entries = <({String path, SettingsModel item})>[];
    for (final type in [SettingType.appearance, SettingType.playback,
        SettingType.interaction, SettingType.contentFilter, SettingType.general]) {
      final bundle = bundleFor(type);
      void add(String path, List<SettingsModel> items) {
        for (final item in items) {
          entries.add((path: path, item: item));
        }
      }
      add(type.title, bundle.searchableExtras);
      for (final section in bundle.primarySections) {
        add([type.title, ?section.title].join(' › '), section.items);
      }
      for (final page in bundle.subPages) {
        add('${type.title} › ${page.title}', page.allItems);
      }
    }
    return entries;
  }
}
