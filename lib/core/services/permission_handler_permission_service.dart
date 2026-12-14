import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:multi_timer/domain/entities/permissions_status.dart';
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

  @override
  Future<PermissionsStatus> checkStatus() async {
    final notifications = await ph.Permission.notification.status;
    final exactAlarms = await ph.Permission.scheduleExactAlarm.status;
    final batteryUnrestricted =
        await ph.Permission.ignoreBatteryOptimizations.status;

    return PermissionsStatus(
      notifications: notifications.isGranted,
      exactAlarms: exactAlarms.isGranted,
      batteryUnrestricted: batteryUnrestricted.isGranted,
    );
  }

  @override
  Future<bool> requestBatteryUnrestricted() async {
    return await ph.Permission.ignoreBatteryOptimizations.request().isGranted;
  }

  @override
  Future<bool> requestFullScreenIntent() async {
    final androidImplementation = FlutterLocalNotificationsPlugin()
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();

    return await androidImplementation?.requestFullScreenIntentPermission() ??
        true;
  }
}
