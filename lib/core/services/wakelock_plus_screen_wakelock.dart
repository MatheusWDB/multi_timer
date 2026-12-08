import 'package:multi_timer/domain/services/screen_wakelock.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

class WakelockPlusScreenWakelock implements ScreenWakelock {
  @override
  Future<void> enable() async {
    await WakelockPlus.enable();
  }

  @override
  Future<void> disable() async {
    await WakelockPlus.disable();
  }
}
