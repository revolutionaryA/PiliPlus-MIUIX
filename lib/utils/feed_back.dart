import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:flutter/services.dart' show HapticFeedback;

bool enableFeedback = Pref.feedBackEnable;
final _sinceFeedback = Stopwatch();
void feedBack() {
  if (enableFeedback &&
      (!_sinceFeedback.isRunning || _sinceFeedback.elapsedMilliseconds >= 70)) {
    _sinceFeedback
      ..reset()
      ..start();
    HapticFeedback.lightImpact();
  }
}
