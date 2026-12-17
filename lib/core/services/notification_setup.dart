import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart';
import 'package:timezone/timezone.dart' as tz;

Future<void> configureLocalTimezone() async {
  initializeTimeZones();
  final localTimezone = await FlutterTimezone.getLocalTimezone();
  
  try {
    tz.setLocalLocation(tz.getLocation(localTimezone.identifier));
  } catch (_) {
    // Fuso desconhecido (ex.: "GMT"): usa UTC, que tem o mesmo deslocamento.
    tz.setLocalLocation(tz.UTC);
  }
}

Future<void> initializeNotifications({
  required DidReceiveNotificationResponseCallback onResponse,
  required DidReceiveBackgroundNotificationResponseCallback
  onBackgroundResponse,
}) async {
  const settings = InitializationSettings(
    android: AndroidInitializationSettings('ic_stat_timer'),
  );

  await FlutterLocalNotificationsPlugin().initialize(
    settings: settings,
    onDidReceiveNotificationResponse: onResponse,
    onDidReceiveBackgroundNotificationResponse: onBackgroundResponse,
  );
}
