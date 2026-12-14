import 'package:flutter/services.dart';
import 'package:multi_timer/domain/services/device_lock_service.dart';

class MethodChannelDeviceLockService implements DeviceLockService {
  // Mesmo nome registrado na MainActivity.
  static const MethodChannel _channel = MethodChannel(
    'br.com.hematsu.multi_timer/device_lock',
  );

  @override
  Future<bool> isDeviceLocked() async {
    try {
      return await _channel.invokeMethod<bool>('isDeviceLocked') ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }
}
