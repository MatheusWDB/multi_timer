import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:multi_timer/core/services/notification_setup.dart';
import 'package:multi_timer/presentation/app.dart';
import 'package:multi_timer/presentation/notifications/notification_response_handler.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  final providerContainer = ProviderContainer();
  await configureLocalTimezone();
  await initializeNotifications(
    onBackgroundResponse: notificationBackgroundHandler,
    onResponse: (details) =>
        handleNotificationResponse(providerContainer, details),
  );

  final launchDetails = await FlutterLocalNotificationsPlugin()
      .getNotificationAppLaunchDetails();

  if (launchDetails?.didNotificationLaunchApp ?? false) {
    final response = launchDetails?.notificationResponse;

    if (response != null) {
      await handleNotificationResponse(providerContainer, response);
    }
  }

  runApp(
    UncontrolledProviderScope(
      container: providerContainer,
      child: const MainApp(),
    ),
  );
}
