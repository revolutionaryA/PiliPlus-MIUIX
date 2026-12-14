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

class SettingCategoryBundle {
  const SettingCategoryBundle({
    required this.primarySections,
    required this.advancedSections,
    this.advancedSubtitle,
  });

  final List<SettingSection> primarySections;
  final List<SettingSection> advancedSections;
  final String? advancedSubtitle;

  int get advancedCount =>
      advancedSections.fold(0, (sum, s) => sum + s.items.length);

  List<SettingsModel> get allItems => [
    for (final s in primarySections) ...s.items,
    for (final s in advancedSections) ...s.items,
  ];
}

/// Organizes all PiliPlus settings into clean, semantic primary sections and
/// collapsed power-user advanced sections so everyday usage stays minimalist
/// while preserving full customizability.
abstract final class SettingRegistry {
  static SettingCategoryBundle bundleFor(SettingType type) {
    return switch (type) {
      .appearance => _buildAppearance(),
      .videoQuality => _buildVideoQuality(),
      .playback => _buildPlayback(),
      .interaction => _buildInteraction(),
      .contentFilter => _buildContentFilter(),
      .general => _buildGeneral(),
      .webdavSetting || .about => throw UnimplementedError(),
    };
  }

  /// Flat list of all searchable settings across every category.
  static List<SettingsModel> get allSearchableSettings => [
    ..._buildAppearance().allItems,
    ..._buildVideoQuality().allItems,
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

  static SettingCategoryBundle _buildAppearance() {
    final pool = List<SettingsModel>.of(styleSettings);

    final primary = _compact([
      SettingSection(
        title: '主题与色彩',
        items: _take(pool, [
          '主题模式',
          '应用主题',
          '纯黑主题',
          '视频播放页使用深色主题',
        ]),
      ),
      SettingSection(
        title: '排版与显示',
        items: _take(pool, [
          'App字体设置',
          '界面缩放',
          '屏幕帧率',
          '图片质量',
        ]),
      ),
      SettingSection(
        title: '导航与主页',
        items: _take(pool, [
          '默认启动页',
          '首页标签页',
          'Navbar编辑',
          '悬浮底栏',
          '底栏始终显示文字',
          '首页顶栏收起',
          '首页底栏收起',
        ]),
      ),
    ]);

    final advanced = _compact([
      SettingSection(
        title: '动效与过渡',
        items: _take(pool, [
          '页面过渡动画',
          '首页切换页面动画',
          '滑动动画弹簧参数',
          '顶/底栏收起类型',
        ]),
      ),
      SettingSection(
        title: '布局与大屏适配',
        items: _take(pool, [
          '横屏适配',
          '改用侧边栏',
          '隐藏侧边栏文字',
          '优化平板导航栏',
          '列表宽度（dp）限制',
          '播放页移除安全边距',
          '我的页卡片',
          '首页显示刷新按钮',
          '返回时直接退出',
        ]),
      ),
      SettingSection(
        title: '动态、角标与细节',
        items: _take(pool, [
          '动态页启用瀑布流',
          '动态页UP主显示位置',
          '动态页显示所有已关注UP主',
          '动态页展开正在直播UP列表',
          '动态未读标记',
          '消息未读标记',
          '消息未读类型',
          '显示粉丝勋章',
          '展示头像/评论/动态装饰',
          '点击表情显示 Tooltip',
          '用户页默认展示TAB',
          '显示UP主页小店TAB',
          '查看大图质量',
          '深色下图片颜色叠加',
          '气泡提示不透明度',
          '显示窗口标题栏',
          '显示托盘图标',
        ]),
      ),
      if (pool.isNotEmpty) SettingSection(title: '更多外观微调', items: pool),
    ]);

    return SettingCategoryBundle(
      primarySections: primary,
      advancedSections: advanced,
      advancedSubtitle: '动效参数、平板大屏、角标与装饰微调',
    );
  }

  static SettingCategoryBundle _buildVideoQuality() {
    final pool = List<SettingsModel>.of(videoSettings);

    final primary = _compact([
      SettingSection(
        title: '画质与音质',
        items: _take(pool, [
          '默认画质',
          '蜂窝网络画质',
          '默认音质',
          '蜂窝网络音质',
          '直播默认画质',
          '蜂窝网络直播默认画质',
        ]),
      ),
      SettingSection(
        title: '解码与基础播放',
        items: _take(pool, [
          '开启硬解',
          '免登录1080P',
          'B站定向流量支持',
        ]),
      ),
    ]);

    final advanced = _compact([
      SettingSection(
        title: 'CDN 与音频线路',
        items: _take(pool, [
          'CDN 设置',
          '直播 CDN 设置',
          'CDN 测速',
          '音频不跟随 CDN 设置',
          '音频输出设备',
        ]),
      ),
      SettingSection(
        title: '编码格式与 MPV 缓冲参数',
        items: _take(pool, [
          '首选解码格式',
          '蜂窝网络首选解码格式',
          '硬解模式',
          '缓冲大小',
          '缓冲时长',
          '直播缓冲大小',
          '直播缓冲时长',
          '自动同步',
          '视频同步',
        ]),
      ),
      if (pool.isNotEmpty) SettingSection(title: '更多音视频参数', items: pool),
    ]);

    return SettingCategoryBundle(
      primarySections: primary,
      advancedSections: advanced,
      advancedSubtitle: 'CDN 线路、解码器偏好与 MPV 缓冲参数',
    );
  }

  static SettingCategoryBundle _buildPlayback() {
    final playPool = List<SettingsModel>.of(playSettings);
    final extraPool = List<SettingsModel>.of(extraSettings);
    final pgcSkip = _take(extraPool, ['番剧片头/片尾跳过类型']);

    final primary = _compact([
      SettingSection(
        title: '常规播放',
        items: [
          ..._take(playPool, [
            '自动播放',
            '默认全屏方向',
            '自动全屏',
            '自动退出全屏',
            '播放顺序',
            '倍速设置',
          ]),
          ...pgcSkip,
        ],
      ),
      SettingSection(
        title: '后台与画中画',
        items: _take(playPool, [
          '后台播放',
          '后台画中画',
          '画中画不加载弹幕',
          '后台音频服务',
        ]),
      ),
      SettingSection(
        title: '手势与音画增强',
        items: _take(playPool, [
          '双击快退/快进',
          '左右侧滑动调节亮度/音量',
          '中间滑动进入/退出全屏',
          '底部进度条展示',
          '自动启用字幕',
          '音量均衡',
          '超分辨率',
        ]),
      ),
    ]);

    final advanced = _compact([
      SettingSection(
        title: '手势与音量细节',
        items: _take(playPool, [
          '双击快进/快退时长',
          '滑动快进/快退时长',
          '滑动快进/快退使用相对时长',
          '全屏手势反向',
          '调节系统亮度',
          '启用双指缩小视频',
          '启用拖拽字幕调整底部边距',
          '播放器音量',
          '最高音量',
          '倾斜角度阈值',
        ]),
      ),
      SettingSection(
        title: '播放器界面与分P行为',
        items: _take(playPool, [
          '滑动跳转预览视频缩略图',
          '显示高能进度条',
          '全屏显示锁定按钮',
          '全屏显示截图按钮',
          '全屏显示电池电量',
          '全屏展示点赞/投币/收藏等操作按钮',
          '竖屏扩大展示',
          '观看人数',
          '视频页显示相关视频',
          '默认展开视频简介',
          '显示视频分段信息',
          '显示视频警告/争议信息',
          '显示继续播放分P提示',
          '分P/合集：倒序播放从首集开始播放',
        ]),
      ),
      SettingSection(
        title: '直播、横屏与高阶播控',
        items: _take(playPool, [
          '自动佩戴直播间粉丝牌',
          'SuperChat (醒目留言) 显示类型',
          '全屏 SuperChat 设置',
          '横屏自动展开视频简介',
          '横屏分P/合集列表显示在Tab栏',
          '横屏播放页在侧栏打开UP主页',
          '横屏在侧栏打开图片预览',
          '提前初始化播放器',
          '延长播放控件显示时间',
          '播放器设置仅对当前生效',
          '滚轮调节音量',
          '最小化时暂停/还原时播放',
          '启用键盘控制',
        ]),
      ),
      if (playPool.isNotEmpty) SettingSection(title: '更多播控微调', items: playPool),
    ]);

    return SettingCategoryBundle(
      primarySections: primary,
      advancedSections: advanced,
      advancedSubtitle: '手势时长、全屏按钮显隐、直播与横屏细节',
    );
  }

  static SettingCategoryBundle _buildInteraction() {
    final dmPool = List<SettingsModel>.of(dmSettings);
    final replyPool = List<SettingsModel>.of(replySettings);
    final dynPool = List<SettingsModel>.of(dynSettings);

    // Filter items belong in contentFilter; remove them from interaction pools.
    _take(replyPool, [
      '屏蔽带货评论',
      '屏蔽评论@数量',
      '屏蔽只包含@的评论',
      '屏蔽复制简介评论',
      '评论关键词过滤',
    ]);
    _take(dynPool, [
      '动态关键词过滤',
      '屏蔽带货动态',
    ]);

    final primary = _compact([
      SettingSection(
        title: '弹幕',
        items: _take(dmPool, [
          '弹幕开关',
          '启用点击弹幕',
          '弹幕行高',
          '显示会员彩色弹幕',
          '合并弹幕',
        ]),
      ),
      SettingSection(
        title: '评论展示',
        items: _take(replyPool, [
          '显示视频评论',
          '显示番剧评论',
          '默认展示评论区',
          '评论展示',
          '楼中楼评论展示',
          '评论折叠行数',
          '记录评论',
        ]),
      ),
      SettingSection(
        title: '动态展示',
        items: _take(dynPool, [
          '动态展示',
          '检查未读动态',
          '显示动态互动内容',
          '动态/专栏详情页展示底部操作栏',
        ]),
      ),
    ]);

    final advanced = _compact([
      SettingSection(
        title: '反诈检查与展示细节',
        items: [
          ..._take(replyPool, [
            '发评反诈',
            '使用「哔哩发评反诈」检查评论',
            '线程式评论折叠阈值',
            '评论区搜索关键词',
          ]),
          ..._take(dynPool, [
            '发布/转发动态反诈',
            '显示动态警告/争议信息',
          ]),
          ...dmPool,
          ...replyPool,
          ...dynPool,
        ],
      ),
    ]);

    return SettingCategoryBundle(
      primarySections: primary,
      advancedSections: advanced,
      advancedSubtitle: '发评/动态反诈、线程折叠与警告提示',
    );
  }

  static SettingCategoryBundle _buildContentFilter() {
    final rcmdPool = List<SettingsModel>.of(recommendSettings);
    final replyPool = List<SettingsModel>.of(replySettings);
    final dynPool = List<SettingsModel>.of(dynSettings);
    final extraPool = List<SettingsModel>.of(extraSettings);

    final primary = _compact([
      SettingSection(
        title: '推荐流与内容增强',
        items: [
          ..._take(rcmdPool, [
            '首页推荐来源',
            '保留首页推荐刷新',
            '显示上次看到位置提示',
          ]),
          ..._take(extraPool, [
            '空降助手',
            '启用AI总结',
            '显示热门推荐',
          ]),
        ],
      ),
      SettingSection(
        title: '关键词屏蔽',
        items: [
          ..._take(rcmdPool, [
            '标题关键词过滤',
            '分区关键词过滤',
          ]),
          ..._take(replyPool, ['评论关键词过滤']),
          ..._take(dynPool, ['动态关键词过滤']),
        ],
      ),
    ]);

    final advanced = _compact([
      SettingSection(
        title: '推荐数值过滤与豁免',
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
        title: '评论与动态净化',
        items: [
          ..._take(replyPool, [
            '屏蔽带货评论',
            '屏蔽评论@数量',
            '屏蔽只包含@的评论',
            '屏蔽复制简介评论',
          ]),
          ..._take(dynPool, ['屏蔽带货动态']),
        ],
      ),
    ]);

    return SettingCategoryBundle(
      primarySections: primary,
      advancedSections: advanced,
      advancedSubtitle: '数值阈值过滤、带货拦截与已关注豁免规则',
    );
  }

  static SettingCategoryBundle _buildGeneral() {
    final privacyPool = List<SettingsModel>.of(privacySettings);
    final extraPool = List<SettingsModel>.of(extraSettings);

    // Remove items already homed in playback or contentFilter.
    _take(extraPool, [
      '番剧片头/片尾跳过类型',
      '空降助手',
      '启用AI总结',
      '显示热门推荐',
    ]);

    final primary = _compact([
      SettingSection(
        title: '交互与搜索',
        items: _take(extraPool, [
          '震动反馈',
          '侧滑关闭二级页面',
          '快速收藏',
          '使用外部浏览器打开链接',
          '搜索建议',
          '记录搜索历史',
          '大家都在搜',
          '搜索发现',
          '搜索默认词',
        ]),
      ),
      SettingSection(
        title: '隐私、存储与媒体',
        items: [
          ..._take(privacyPool, ['黑名单管理']),
          ..._take(extraPool, [
            '最大缓存大小',
            '缓存路径',
            '静默下载图片',
            '长按/右键显示图片菜单',
            '预览 Live Photo',
            '展示追番时间表',
            '检查更新',
          ]),
        ],
      ),
    ]);

    final advanced = _compact([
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
        title: '系统与底层选项',
        items: [
          ..._take(privacyPool, [
            'buvid设置',
            '了解账号模式',
          ]),
          ..._take(extraPool, [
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
    ]);

    return SettingCategoryBundle(
      primarySections: primary,
      advancedSections: advanced,
      advancedSubtitle: '网络代理、HTTP/2、SSL 校验、buvid 与底层阈值',
    );
  }
}
