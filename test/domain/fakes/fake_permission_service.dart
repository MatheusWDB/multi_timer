import 'package:multi_timer/domain/services/permission_service.dart';

class FakePermissionService implements PermissionService {
  // O que cada pedido devolve. Os testes trocam para simular negação.
  bool notificationsGranted = true;
  bool exactAlarmsGranted = true;

  int requestNotificationsCalls = 0;
  int requestExactAlarmsCalls = 0;
  int openSettingsCalls = 0;

  @override
  Future<bool> requestNotifications() async {
    requestNotificationsCalls++;
    return notificationsGranted;
  }

  @override
  Future<bool> requestExactAlarms() async {
    requestExactAlarmsCalls++;
    return exactAlarmsGranted;
  }

  @override
  Future<void> openSettings() async {
    openSettingsCalls++;
  }
}
