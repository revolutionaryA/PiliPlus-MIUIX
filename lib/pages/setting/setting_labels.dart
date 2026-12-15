/// Presentation only. Registry identifiers and persisted preference keys stay intact.
abstract final class SettingLabels {
  static const _names = <String, String>{
    '深浅外观': '浅色与深色',
    '纯黑深色模式': '深色模式用纯黑背景',
    '播放页强制深色': '播放页始终用深色',
    '启动后默认页面': '启动页',
    '首页频道管理': '首页频道',
    '我的页显示模块': '“我的”页面布局',
    '渲染性能档位': '流畅度与耗电',
    '页面过渡动画': '页面转场',
    '底部导航栏': '底栏项目与顺序',
    '隐藏侧边栏文字': '隐藏侧栏文字',
    '流量默认画质': '移动网络画质',
    '流量默认音质': '移动网络音质',
    '流量直播画质': '移动网络直播画质',
    '播完后动作': '播放结束后',
    '开播自动全屏': '自动全屏',
    '退回桌面开启画中画': '回到桌面时小窗播放',
    '左右侧滑动调节亮度/音量': '滑动调亮度和音量',
    '双击快退/快进': '双击快进或快退',
    '双击快进/快退时长': '双击跳转时长',
    '滑动快进/快退时长': '滑动跳转幅度',
    '滑动快进/快退使用相对时长': '按视频比例跳转',
    '中间滑动进入/退出全屏': '中间滑动切换全屏',
    '滑动跳转预览视频缩略图': '拖动时预览画面',
    '启用点击弹幕': '允许点按弹幕',
    '楼中楼默认排序': '回复排序',
    '评论默认排序': '评论排序',
    '评论折叠行数': '长评论折叠行数',
    '手势侧滑返回': '侧滑返回',
    '用系统浏览器打开链接': '用外部浏览器打开',
    '允许三方APP访问私有存储': '允许其他应用访问私有文件',
    '最大缓存大小': '缓存上限',
    '自动跳过广告片段（空降助手）': '自动跳过广告片段',
    '自动跳过番剧片头/片尾': '跳过番剧片头和片尾',
    '开启 AI 视频总结': 'AI 视频总结',
    '底部迷你进度条': '显示细进度条',
    '搜索默认词': '显示推荐搜索词',
    '硬解模式': '硬件解码方式',
    '首选解码格式': '优先视频编码',
    '画质增强（超分辨率）': '超分辨率增强',
  };

  static String name(String id) => _names[id] ?? id;

  static String normalize(String input) => input.toLowerCase()
      .replaceAll(RegExp(r'[\s\-_/·]'), '');

  static String keywords(String id) => switch (id) {
    '触感反馈' => '震动 振动 触觉',
    '退回桌面开启画中画' => '浮窗 悬浮窗 pip 小窗',
    '深浅外观' => '黑夜 夜间 暗色 白天 主题',
    '流量默认画质' || '流量默认音质' => '蜂窝 省流量 4g 5g',
    '默认播放倍速' => '速度 加速 慢放',
    '手势侧滑返回' => '返回手势 边缘返回',
    '自动跳过广告片段（空降助手）' => '空降 sponsorblock',
    '最大缓存大小' => '空间 存储',
    _ => '',
  };
}

abstract final class QuickPreferences {
  static const key = 'rev.quickSettings.v1';
  static List<String> decode(Object? value) =>
      value is List ? value.whereType<String>().toSet().toList() : <String>[];

  static List<String> toggle(List<String> current, String id) =>
      current.contains(id) ? (List<String>.of(current)..remove(id)) : [...current, id];
}
