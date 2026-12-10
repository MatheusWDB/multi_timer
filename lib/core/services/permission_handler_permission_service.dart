import 'package:multi_timer/domain/services/permission_service.dart';
import 'package:permission_handler/permission_handler.dart' as ph;

class PermissionHandlerPermissionService implements PermissionService {
  @override
  Future<bool> requestNotifications() async {
    return await ph.Permission.notification.request().isGranted;
  }

  @override
  Future<bool> requestExactAlarms() async {
    return await ph.Permission.scheduleExactAlarm.request().isGranted;
  }

  @override
  Future<void> openSettings() async {
    await ph.openAppSettings();
  }
}
