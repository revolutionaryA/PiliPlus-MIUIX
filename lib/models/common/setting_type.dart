import 'package:PiliPlus/pages/setting/models/model.dart';
import 'package:PiliPlus/pages/setting/setting_registry.dart';

enum SettingType {
  appearance('外观与显示'),
  videoQuality('画质与解码'),
  playback('播放与手势'),
  interaction('弹幕与互动'),
  contentFilter('推荐与过滤'),
  general('通用与网络'),
  webdavSetting('WebDAV 备份'),
  about('关于'),
  ;

  final String title;
  const SettingType(this.title);

  SettingCategoryBundle get bundle => SettingRegistry.bundleFor(this);

  List<SettingsModel> get settings => bundle.allItems;
}
