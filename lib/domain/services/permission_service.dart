import 'package:multi_timer/domain/entities/permissions_status.dart';

abstract interface class PermissionService {
  Future<bool> requestNotifications();
  Future<bool> requestExactAlarms();
  Future<void> openSettings();
  Future<PermissionsStatus> checkStatus();
  Future<bool> requestBatteryUnrestricted();
  Future<bool> requestFullScreenIntent();
}
