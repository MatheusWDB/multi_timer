import 'package:multi_timer/domain/services/device_lock_service.dart';

class FakeDeviceLockService implements DeviceLockService {
  bool locked = false;
  int checkCalls = 0;

  @override
  Future<bool> isDeviceLocked() async {
    checkCalls++;
    return locked;
  }
}
