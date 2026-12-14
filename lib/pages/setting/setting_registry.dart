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
    required this.title,
    required this.items,
  });

  final String title;
  final List<SettingsModel> items;
}

class SettingSubPageGroup {
  const SettingSubPageGroup({
    required this.title,
    required this.subtitle,
    required this.sections,
  });

  final String title;
  final String subtitle;
  final List<SettingSection> sections;

  int get itemCount => sections.fold(0, (sum, s) => sum + s.items.length);

  List<SettingsModel> get allItems => [
    for (final s in sections) ...s.items,
  ];
}

class SettingCategoryBundle {
  const SettingCategoryBundle({
    required this.primarySections,
    required this.subPages,
  });

  final List<SettingSection> primarySections;
  final List<SettingSubPageGroup> subPages;

  int get subPageItemCount =>
      subPages.fold(0, (sum, p) => sum + p.itemCount);

  List<SettingsModel> get allItems => [
    for (final s in primarySections) ...s.items,
    for (final p in subPages) ...p.allItems,
  ];
}

/// Organizes all PiliPlus settings into 5 intuitive top-level modules, each
/// exposing concise everyday controls up front and grouping deeper
/// customizations into dedicated secondary sub-pages.
abstract final class SettingRegistry {
  static const List<String> _dynStyleTitles = [
    '动态页启用瀑布流',
    '动态页UP主显示位置',
    '动态页显示所有已关注UP主',
    '动态页展开正在直播UP列表',
  ];

  static const List<String> _replyFilterTitles = [
    '屏蔽带货评论',
    '屏蔽评论@数量',
    '屏蔽只包含@的评论',
    '屏蔽复制简介评论',
    '评论关键词过滤',
  ];

  static const List<String> _dynFilterTitles = [
    '动态关键词过滤',
    '屏蔽带货动态',
  ];

  static const List<String> _contentFilterExtraTitles = [
    '自动跳过广告片段（空降助手）',
    '自动跳过番剧片头/片尾',
    '开启 AI 视频总结',
  ];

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

  /// Flat list of all searchable settings across every primary section and
  /// secondary sub-page.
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
    // Dynamic-page layout lives together with other dynamic controls.
    _take(pool, _dynStyleTitles);

    final primary = _compact([
      SettingSection(
        title: '主题与字号',
        items: _take(pool, [
          '深浅外观',
          '主题配色',
          '纯黑深色模式',
          '视频播放页使用深色主题',
          '字体与字号',
          '界面缩放',
        ]),
      ),
      SettingSection(
        title: '首页与导航',
        items: _take(pool, [
          '启动后默认页面',
          '首页频道管理',
          '底部导航栏',
          '悬浮底栏',
          '滚动隐藏顶部栏',
          '滚动隐藏底部栏',
        ]),
      ),
    ]);

    final subPages = _compactSubPages([
      SettingSubPageGroup(
        title: '图片与动效',
        subtitle: '封面清晰度、刷新率、过渡与弹簧动效',
        sections: _compact([
          SettingSection(
            title: '图片与视觉',
            items: _take(pool, [
              '图片清晰度',
              '查看大图画质',
              '深色下图片降亮叠加',
              '提示气泡不透明度',
            ]),
          ),
          SettingSection(
            title: '刷新率与动画',
            items: _take(pool, [
              '屏幕刷新率',
              '页面过渡动画',
              '首页切换页面动画',
              '滑动动画弹簧参数',
              '顶/底栏收起类型',
            ]),
          ),
        ]),
      ),
      SettingSubPageGroup(
        title: '平板与大屏布局',
        subtitle: '横屏适配、侧边导航栏与列宽控制',
        sections: _compact([
          SettingSection(
            title: '宽屏与导航栏',
            items: _take(pool, [
              '横屏适配',
              '改用侧边栏',
              '隐藏侧边栏文字',
              '优化平板导航栏',
              '列表宽度（dp）限制',
              '播放页移除安全边距',
            ]),
          ),
        ]),
      ),
      SettingSubPageGroup(
        title: '界面显示细节',
        subtitle: '角标装饰、我的页模块、主页与窗口微调',
        sections: _compact([
          SettingSection(
            title: '导航与页面入口',
            items: _take(pool, [
              '底栏始终显示文字',
              '我的页显示模块',
              '个人主页默认标签',
              '显示UP主页小店TAB',
              '首页显示刷新按钮',
              '返回键直接退出应用',
            ]),
          ),
          SettingSection(
            title: '角标、装饰与桌面端',
            items: [
              ..._take(pool, [
                '显示粉丝勋章',
                '展示头像/评论/动态装饰',
                '动态未读标记',
                '消息未读标记',
                '消息未读类型',
                '点击表情显示 Tooltip',
                '显示窗口标题栏',
                '显示托盘图标',
              ]),
              ...pool,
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

  static SettingCategoryBundle _buildPlayback() {
    final videoPool = List<SettingsModel>.of(videoSettings);
    final playPool = List<SettingsModel>.of(playSettings);

    final primary = _compact([
      SettingSection(
        title: '画质与音质',
        items: _take(videoPool, [
          'Wi-Fi 默认画质',
          '流量默认画质',
          'Wi-Fi 默认音质',
          '流量默认音质',
          '免登录1080P',
        ]),
      ),
      SettingSection(
        title: '播放行为',
        items: _take(playPool, [
          '自动播放',
          '默认播放倍速',
          '播完后动作',
          '默认全屏方向',
          '开播自动全屏',
          '播完自动退出全屏',
        ]),
      ),
      SettingSection(
        title: '后台与画中画',
        items: _take(playPool, [
          '后台继续播放',
          '退回桌面开启画中画',
          '画中画隐藏弹幕',
          '后台音频通知控制',
        ]),
      ),
    ]);

    final subPages = _compactSubPages([
      SettingSubPageGroup(
        title: '手势与播放控制',
        subtitle: '双击与滑动手势、字幕、音量均衡、超分与全屏按钮',
        sections: _compact([
          SettingSection(
            title: '手势与快捷操作',
            items: _take(playPool, [
              '双击快退/快进',
              '双击快进/快退时长',
              '左右侧滑动调节亮度/音量',
              '调节系统亮度',
              '中间滑动进入/退出全屏',
              '滑动快进/快退使用相对时长',
              '滑动快进/快退时长',
              '全屏手势反向',
              '启用双指缩小视频',
              '倾斜角度阈值',
              '滚轮调节音量',
              '启用键盘控制',
            ]),
          ),
          SettingSection(
            title: '音画增强与字幕',
            items: _take(playPool, [
              '自动启用字幕',
              '启用拖拽字幕调整底部边距',
              '音量均衡',
              '画质增强（超分辨率）',
              '播放器音量',
              '最高音量',
            ]),
          ),
          SettingSection(
            title: '播放器界面与分P行为',
            items: _take(playPool, [
              '底部迷你进度条',
              '滑动跳转预览视频缩略图',
              '显示高能进度条',
              '全屏显示锁定按钮',
              '全屏显示截图按钮',
              '全屏显示电池电量',
              '全屏显示三连与分享按钮',
              '竖屏扩大展示',
              '显示同时在看人数',
              '视频页显示相关视频',
              '默认展开视频简介',
              '显示视频分段信息',
              '显示视频警告/争议信息',
              '显示继续播放分P提示',
              '分P/合集：倒序播放从首集开始播放',
              '延长播放控件显示时间',
              '播放页改动仅对当前视频生效',
              '提前初始化播放器',
              '最小化时暂停/还原时播放',
            ]),
          ),
        ]),
      ),
      SettingSubPageGroup(
        title: '直播与横屏播放',
        subtitle: '直播清晰度、粉丝牌、SuperChat 与横屏分栏体验',
        sections: _compact([
          SettingSection(
            title: '直播间设置',
            items: [
              ..._take(videoPool, [
                '直播默认画质',
                '流量直播画质',
              ]),
              ..._take(playPool, [
                '自动佩戴直播间粉丝牌',
                'SuperChat (醒目留言) 显示类型',
                '全屏 SuperChat 设置',
              ]),
            ],
          ),
          SettingSection(
            title: '横屏与大屏分栏',
            items: [
              ..._take(playPool, [
                '横屏自动展开视频简介',
                '横屏分P/合集列表显示在Tab栏',
                '横屏播放页在侧栏打开UP主页',
                '横屏在侧栏打开图片预览',
              ]),
              ...playPool,
            ],
          ),
        ]),
      ),
      SettingSubPageGroup(
        title: '解码、CDN 与缓冲',
        subtitle: '硬件加速、编码偏好、CDN 线路测速与 MPV 底层参数',
        sections: _compact([
          SettingSection(
            title: '解码器与编码格式',
            items: _take(videoPool, [
              '硬件加速解码',
              '硬解模式',
              '首选解码格式',
              '流量首选解码格式',
              '音频输出设备',
            ]),
          ),
          SettingSection(
            title: 'CDN 线路',
            items: _take(videoPool, [
              'CDN 线路设置',
              '直播 CDN 设置',
              'CDN 测速',
              '音频不跟随 CDN',
            ]),
          ),
          SettingSection(
            title: 'MPV 缓冲与同步',
            items: [
              ..._take(videoPool, [
                '点播缓冲大小',
                '点播缓冲时长',
                '直播缓冲大小',
                '直播缓冲时长',
                '音画自动同步',
                '视频帧同步方式',
              ]),
              ...videoPool,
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
    final dynStylePool = _take(
      List<SettingsModel>.of(styleSettings),
      _dynStyleTitles,
    );

    // Filter rules belong in contentFilter.
    _take(replyPool, _replyFilterTitles);
    _take(dynPool, _dynFilterTitles);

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
        items: _take(replyPool, [
          '显示视频评论',
          '显示番剧评论',
          '默认展示评论区',
          '评论默认排序',
          '楼中楼默认排序',
          '评论折叠行数',
        ]),
      ),
      SettingSection(
        title: '动态',
        items: [
          ..._take(dynPool, [
            '默认动态分类',
            '检查未读动态',
            '显示动态互动内容',
          ]),
          ..._take(dynStylePool, ['动态页启用瀑布流']),
        ],
      ),
    ]);

    final subPages = _compactSubPages([
      SettingSubPageGroup(
        title: '反诈检查与展示细节',
        subtitle: '发评与动态反诈、动态页 UP 栏布局与详情页操作栏',
        sections: _compact([
          SettingSection(
            title: '评论反诈与记录',
            items: _take(replyPool, [
              '发评反诈',
              '使用「哔哩发评反诈」检查评论',
              '记录评论',
              '线程式评论折叠阈值',
              '评论区搜索关键词',
            ]),
          ),
          SettingSection(
            title: '动态布局与反诈',
            items: [
              ..._take(dynStylePool, [
                '动态页UP主显示位置',
                '动态页显示所有已关注UP主',
                '动态页展开正在直播UP列表',
              ]),
              ..._take(dynPool, [
                '详情页显示底部操作栏',
                '发布/转发动态反诈',
                '显示动态警告/争议信息',
              ]),
              ...dmPool,
              ...replyPool,
              ...dynPool,
              ...dynStylePool,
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

  static SettingCategoryBundle _buildContentFilter() {
    final rcmdPool = List<SettingsModel>.of(recommendSettings);
    final replyPool = List<SettingsModel>.of(replySettings);
    final dynPool = List<SettingsModel>.of(dynSettings);
    final extraPool = List<SettingsModel>.of(extraSettings);
    final privacyPool = List<SettingsModel>.of(privacySettings);

    final primary = _compact([
      SettingSection(
        title: '推荐与自动跳过',
        items: [
          ..._take(rcmdPool, [
            '推荐内容来源',
            '刷新后保留上次推荐',
            '显示上次看到位置',
          ]),
          ..._take(extraPool, [
            '自动跳过广告片段（空降助手）',
            '自动跳过番剧片头/片尾',
            '开启 AI 视频总结',
          ]),
        ],
      ),
      SettingSection(
        title: '常用屏蔽',
        items: [
          ..._take(replyPool, ['屏蔽带货评论']),
          ..._take(dynPool, ['屏蔽带货动态']),
          ..._take(privacyPool, ['黑名单管理']),
        ],
      ),
    ]);

    final subPages = _compactSubPages([
      SettingSubPageGroup(
        title: '关键词屏蔽规则',
        subtitle: '按标题、分区、评论与动态关键词过滤',
        sections: _compact([
          SettingSection(
            title: '自定义关键词屏蔽',
            items: [
              ..._take(rcmdPool, [
                '标题关键词过滤',
                '分区关键词过滤',
              ]),
              ..._take(replyPool, ['评论关键词过滤']),
              ..._take(dynPool, ['动态关键词过滤']),
            ],
          ),
        ]),
      ),
      SettingSubPageGroup(
        title: '精细过滤条件',
        subtitle: '点赞率、时长、播放量门槛与评论 @ 规则',
        sections: _compact([
          SettingSection(
            title: '推荐数值阈值与豁免',
            items: [
              ..._take(rcmdPool, [
                '点赞率过滤',
                '视频时长过滤',
                '播放量过滤',
                '已关注UP豁免推荐过滤',
                '过滤器也应用于详情页相关视频',
              ]),
              ...rcmdPool,
            ],
          ),
          SettingSection(
            title: '评论区净化规则',
            items: _take(replyPool, [
              '屏蔽评论@数量',
              '屏蔽只包含@的评论',
              '屏蔽复制简介评论',
            ]),
          ),
        ]),
      ),
    ]);

    return SettingCategoryBundle(
      primarySections: primary,
      subPages: subPages,
    );
  }

  static SettingCategoryBundle _buildGeneral() {
    final privacyPool = List<SettingsModel>.of(privacySettings);
    final extraPool = List<SettingsModel>.of(extraSettings);

    // Items already homed in contentFilter.
    _take(extraPool, _contentFilterExtraTitles);
    _take(privacyPool, ['黑名单管理']);

    final primary = _compact([
      SettingSection(
        title: '日常交互',
        items: _take(extraPool, [
          '触感反馈',
          '手势侧滑返回',
          '一键快速收藏',
          '用系统浏览器打开链接',
          '展示追番时间表',
          '显示热门推荐入口',
        ]),
      ),
      SettingSection(
        title: '搜索与存储',
        items: _take(extraPool, [
          '搜索建议',
          '记录搜索历史',
          '最大缓存大小',
          '缓存路径',
          '保存图片不弹窗',
          '预览 Live Photo',
          '检查更新',
        ]),
      ),
    ]);

    final subPages = _compactSubPages([
      SettingSubPageGroup(
        title: '搜索热词展示',
        subtitle: '控制搜索页热搜榜、搜索发现与默认占位词',
        sections: _compact([
          SettingSection(
            title: '搜索页推荐模块',
            items: _take(extraPool, [
              '大家都在搜',
              '搜索发现',
              '搜索默认词',
            ]),
          ),
        ]),
      ),
      SettingSubPageGroup(
        title: '网络、隐私与底层',
        subtitle: '代理、HTTP/2、SSL 校验、buvid 与手势灵敏度',
        sections: _compact([
          SettingSection(
            title: '网络与代理',
            items: _take(extraPool, [
              '设置代理',
              '启用HTTP/2',
              '连接重试次数',
              '连接重试间隔',
              '禁用 SSL 证书验证',
            ]),
          ),
          SettingSection(
            title: '隐私与底层参数',
            items: [
              ..._take(privacyPool, [
                'buvid设置',
                '了解账号模式',
              ]),
              ..._take(extraPool, [
                '长按/右键显示图片菜单',
                '允许三方APP访问私有存储',
                '消息页禁用"收到的赞"功能',
                '横向滑动阈值',
                '刷新指示器高度',
                '退出时最小化',
              ]),
              ...privacyPool,
              ...extraPool,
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
}
