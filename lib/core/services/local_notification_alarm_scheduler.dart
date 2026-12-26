import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:multi_timer/core/constants/app_limits.dart';
import 'package:multi_timer/core/constants/app_sounds.dart';
import 'package:multi_timer/core/constants/notification_constants.dart';
import 'package:multi_timer/domain/entities/timer.dart';
import 'package:multi_timer/domain/repositories/settings_repository.dart';
import 'package:multi_timer/domain/services/alarm_scheduler.dart';
import 'package:multi_timer/domain/services/system_sound_service.dart';
import 'package:timezone/timezone.dart' as tz;

class LocalNotificationAlarmScheduler implements AlarmScheduler {
  // Notification.FLAG_INSISTENT do Android: repete o som até a notificação sair.
  static const int _insistentFlag = 4;
  static const String _exactAlarmDeniedCode = 'exact_alarms_not_permitted';

  final FlutterLocalNotificationsPlugin plugin;
  final SettingsRepository settingsRepository;
  final SystemSoundService systemSoundService;

  LocalNotificationAlarmScheduler({
    required this.plugin,
    required this.settingsRepository,
    required this.systemSoundService,
  });

  @override
  Future<void> cancelAlarm(int notificationId) async {
    await plugin.cancel(id: notificationId);
  }

  @override
  Future<void> scheduleAlarm({required TimerEntity timer}) async {
    final endsAt = timer.endsAt;
    if (endsAt == null || !endsAt.isAfter(DateTime.now())) return;

    final settings = await settingsRepository.getSettings();
    final vibrate = settings.vibrate;

    final isSystem = AppSounds.isSystem(timer.soundId);
    final isAvailable =
        !isSystem || await systemSoundService.isAvailable(timer.soundId);
    final effectiveSound = isAvailable
        ? AppSounds.resolve(timer.soundId)
        : AppSounds.defaultId;
    final useSystemSound = AppSounds.isSystem(effectiveSound);

    final channelId =
        '${NotificationConstants.channelIdPrefix}_${AppSounds.channelKeyOf(effectiveSound)}_'
        '${vibrate ? 'vibrate' : 'silent'}';

    final details = AndroidNotificationDetails(
      channelId,
      NotificationConstants.notificationChannelName,
      channelDescription: NotificationConstants.notificationChannelDescription,
      importance: Importance.max,
      priority: Priority.high,
      category: AndroidNotificationCategory.alarm,
      sound: useSystemSound
          ? UriAndroidNotificationSound(AppSounds.uriOf(effectiveSound))
          : RawResourceAndroidNotificationSound(
              '${NotificationConstants.soundResourcePrefix}$effectiveSound',
            ),
      enableVibration: vibrate,
      audioAttributesUsage: AudioAttributesUsage.alarm,
      additionalFlags: Int32List.fromList(<int>[_insistentFlag]),
      timeoutAfter: AppLimits.alarmMaxRingSeconds * 1000,
      visibility: NotificationVisibility.public,
      actions: [
        AndroidNotificationAction(
          NotificationConstants.actionStopId,
          NotificationConstants.actionStopLabel,
          showsUserInterface: false,
          cancelNotification: true,
        ),
        AndroidNotificationAction(
          NotificationConstants.actionAddMinuteId,
          NotificationConstants.actionAddMinuteLabel,
          showsUserInterface: false,
          cancelNotification: true,
        ),
      ],
      fullScreenIntent: true,
      autoCancel: false,
      color: Color(0xFF0E7C86),
    );

    Future<void> schedule(AndroidScheduleMode mode) {
      return plugin.zonedSchedule(
        id: timer.notificationId,
        title: timer.name,
        body: NotificationConstants.notificationBody,
        scheduledDate: tz.TZDateTime.from(endsAt, tz.local),
        notificationDetails: NotificationDetails(android: details),
        androidScheduleMode: mode,
        payload: timer.id.toString(),
      );
    }

    try {
      await schedule(AndroidScheduleMode.exactAllowWhileIdle);
    } on PlatformException catch (e) {
      if (e.code != _exactAlarmDeniedCode) rethrow;
      await schedule(AndroidScheduleMode.inexactAllowWhileIdle);
    }
  }
}
