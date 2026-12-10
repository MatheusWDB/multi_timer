abstract interface class PermissionService {
  Future<bool> requestNotifications();
  Future<bool> requestExactAlarms();
  Future<void> openSettings();
}
