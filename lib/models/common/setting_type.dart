import 'package:PiliPlus/pages/setting/models/model.dart';
import 'package:PiliPlus/pages/setting/setting_registry.dart';

enum SettingType {
  appearance('外观与布局'),
  playback('播放与画质'),
  interaction('弹幕与评论'),
  contentFilter('推荐与屏蔽'),
  general('通用与存储'),
  webdavSetting('WebDAV 备份'),
  about('关于'),
  ;

  final String title;
  const SettingType(this.title);

  SettingCategoryBundle get bundle => SettingRegistry.bundleFor(this);

  List<SettingsModel> get settings => bundle.allItems;
}
