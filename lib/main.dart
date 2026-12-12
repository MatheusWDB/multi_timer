import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:multi_timer/core/services/notification_setup.dart';
import 'package:multi_timer/presentation/app.dart';
import 'package:multi_timer/presentation/notifications/notification_response_handler.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final providerContainer = ProviderContainer();
  await configureLocalTimezone();
  await initializeNotifications(
    onBackgroundResponse: notificationBackgroundHandler,
    onResponse: (details) =>
        handleNotificationResponse(providerContainer, details),
  );

  runApp(
    UncontrolledProviderScope(
      container: providerContainer,
      child: const MainApp(),
    ),
  );
}
