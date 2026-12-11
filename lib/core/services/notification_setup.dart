import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart';
import 'package:timezone/timezone.dart' as tz;

Future<void> configureLocalTimezone() async {
  initializeTimeZones();
  final localTimezone = await FlutterTimezone.getLocalTimezone();
  tz.setLocalLocation(tz.getLocation(localTimezone.identifier));
}

Future<void> initializeNotifications({
  required DidReceiveNotificationResponseCallback onResponse,
  required DidReceiveBackgroundNotificationResponseCallback
  onBackgroundResponse,
}) async {
  const settings = InitializationSettings(
    android: AndroidInitializationSettings('@mipmap/ic_launcher'),
  );

  await FlutterLocalNotificationsPlugin().initialize(
    settings: settings,
    onDidReceiveNotificationResponse: onResponse,
    onDidReceiveBackgroundNotificationResponse: onBackgroundResponse,
  );
}
