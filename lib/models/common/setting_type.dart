import 'package:PiliPlus/pages/setting/models/model.dart';
import 'package:PiliPlus/pages/setting/setting_registry.dart';

enum SettingType {
  appearance('外观与显示'),
  playback('播放与画质'),
  interaction('弹幕与互动'),
  contentFilter('内容净化'),
  general('通用'),
  webdavSetting('WebDAV 备份'),
  about('关于'),
  ;

  final String title;
  const SettingType(this.title);

  SettingCategoryBundle get bundle => SettingRegistry.bundleFor(this);

  List<SettingsModel> get settings => bundle.allItems;
}
