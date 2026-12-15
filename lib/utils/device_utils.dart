import 'dart:io' show Platform, exit;

import 'package:PiliPlus/utils/android/bindings.g.dart';
import 'package:flutter/widgets.dart' show WidgetsBinding, Size;

abstract final class DeviceUtils {
  static final int sdkInt = Platform.isAndroid ? AndroidHelper.sdkInt() : 34;

  static final bool isChromeOS = Platform.isAndroid && AndroidHelper.isChromeOS;

  static bool get isTablet => size.shortestSide >= 600;

  static Size get size {
    final view = WidgetsBinding.instance.platformDispatcher.views.first;
    return view.physicalSize / view.devicePixelRatio;
  }

  static String get platformName => isTablet ? 'pad' : 'phone';

  static void exitApp() => exit(0);
}
