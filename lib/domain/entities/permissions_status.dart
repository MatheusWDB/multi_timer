class PermissionsStatus {
  final bool notifications;
  final bool exactAlarms;
  final bool batteryUnrestricted;

  const PermissionsStatus({
    required this.notifications,
    required this.exactAlarms,
    required this.batteryUnrestricted,
  });
}
