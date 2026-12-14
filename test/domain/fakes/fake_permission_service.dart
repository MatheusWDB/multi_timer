import 'package:multi_timer/domain/entities/permissions_status.dart';
import 'package:multi_timer/domain/services/permission_service.dart';

class FakePermissionService implements PermissionService {
  // O estado de cada permissão. Os testes trocam para simular negação.
  bool notificationsGranted = true;
  bool exactAlarmsGranted = true;
  bool batteryUnrestrictedGranted = true;
  bool fullScreenIntentGranted = true;

  // Quando ligado, pedir a permissão passa a concedê-la (usuário aceitou).
  bool grantsOnRequest = false;

  int requestNotificationsCalls = 0;
  int requestExactAlarmsCalls = 0;
  int requestBatteryUnrestrictedCalls = 0;
  int requestFullScreenIntentCalls = 0;
  int checkStatusCalls = 0;
  int openSettingsCalls = 0;

  @override
  Future<bool> requestNotifications() async {
    requestNotificationsCalls++;
    if (grantsOnRequest) notificationsGranted = true;
    return notificationsGranted;
  }

  @override
  Future<bool> requestExactAlarms() async {
    requestExactAlarmsCalls++;
    if (grantsOnRequest) exactAlarmsGranted = true;
    return exactAlarmsGranted;
  }

  @override
  Future<bool> requestBatteryUnrestricted() async {
    requestBatteryUnrestrictedCalls++;
    if (grantsOnRequest) batteryUnrestrictedGranted = true;
    return batteryUnrestrictedGranted;
  }

  @override
  Future<bool> requestFullScreenIntent() async {
    requestFullScreenIntentCalls++;
    if (grantsOnRequest) fullScreenIntentGranted = true;
    return fullScreenIntentGranted;
  }

  @override
  Future<PermissionsStatus> checkStatus() async {
    checkStatusCalls++;
    return PermissionsStatus(
      notifications: notificationsGranted,
      exactAlarms: exactAlarmsGranted,
      batteryUnrestricted: batteryUnrestrictedGranted,
    );
  }

  @override
  Future<void> openSettings() async {
    openSettingsCalls++;
  }
}
