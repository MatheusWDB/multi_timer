import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:multi_timer/core/constants/notification_constants.dart';
import 'package:multi_timer/core/services/notification_setup.dart';
import 'package:multi_timer/presentation/providers/active_timers_provider.dart';
import 'package:multi_timer/presentation/providers/alarm_request_provider.dart';
import 'package:multi_timer/presentation/providers/history_provider.dart';
import 'package:multi_timer/presentation/providers/usecase_providers.dart';

Future<void> handleNotificationResponse(
  ProviderContainer providerContainer,
  NotificationResponse res,
) async {
  final payload = res.payload;
  if (payload == null || payload.isEmpty) return;

  final timerId = int.tryParse(payload);
  if (timerId == null) return;

  try {
    switch (res.actionId) {
      case NotificationConstants.actionStopId:
        await providerContainer.read(finishTimerProvider)(timerId: timerId);
      case NotificationConstants.actionAddMinuteId:
        await providerContainer.read(addMinuteProvider)(timerId: timerId);
      default:
        providerContainer.read(alarmRequestProvider.notifier).show(timerId);
    }
  } catch (_) {
    // Sem tela para mostrar o erro (ex.: limite de timers no +1 min).
  } finally {
    providerContainer.invalidate(activeTimersProvider);
    providerContainer.invalidate(historyProvider);
  }
}

@pragma('vm:entry-point')
Future<void> notificationBackgroundHandler(NotificationResponse res) async {
  final providerContainer = ProviderContainer();

  try {
    await configureLocalTimezone();
    await handleNotificationResponse(providerContainer, res);
  } catch (_) {
    // Falhas em segundo plano são ignoradas.
  } finally {
    providerContainer.dispose();
  }
}
