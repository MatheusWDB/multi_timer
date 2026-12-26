import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:multi_timer/core/services/audioplayers_sound_previewer.dart';
import 'package:multi_timer/core/services/local_notification_alarm_scheduler.dart';
import 'package:multi_timer/core/services/method_channel_device_lock_service.dart';
import 'package:multi_timer/core/services/method_channel_system_sound_previewer.dart';
import 'package:multi_timer/core/services/method_channel_system_sound_service.dart';
import 'package:multi_timer/core/services/package_info_app_info_service.dart';
import 'package:multi_timer/core/services/permission_handler_permission_service.dart';
import 'package:multi_timer/core/services/routing_sound_previewer.dart';
import 'package:multi_timer/core/services/wakelock_plus_screen_wakelock.dart';
import 'package:multi_timer/data/database/app_database.dart';
import 'package:multi_timer/data/repositories/sqlite_preset_repository.dart';
import 'package:multi_timer/data/repositories/sqlite_settings_repository.dart';
import 'package:multi_timer/data/repositories/sqlite_timer_repository.dart';
import 'package:multi_timer/domain/repositories/preset_repository.dart';
import 'package:multi_timer/domain/repositories/settings_repository.dart';
import 'package:multi_timer/domain/repositories/timer_repository.dart';
import 'package:multi_timer/domain/services/alarm_scheduler.dart';
import 'package:multi_timer/domain/services/app_info_service.dart';
import 'package:multi_timer/domain/services/device_lock_service.dart';
import 'package:multi_timer/domain/services/permission_service.dart';
import 'package:multi_timer/domain/services/screen_wakelock.dart';
import 'package:multi_timer/domain/services/sound_previewer.dart';
import 'package:multi_timer/domain/services/system_sound_service.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'dependency_providers.g.dart';

typedef Clock = DateTime Function();

@Riverpod(keepAlive: true)
AppDatabase appDatabase(Ref ref) => AppDatabase();

@Riverpod(keepAlive: true)
TimerRepository timerRepository(Ref ref) =>
    SqliteTimerRepository(appDatabase: ref.watch(appDatabaseProvider));

@Riverpod(keepAlive: true)
PresetRepository presetRepository(Ref ref) =>
    SqlitePresetRepository(appDatabase: ref.watch(appDatabaseProvider));

@Riverpod(keepAlive: true)
SettingsRepository settingsRepository(Ref ref) =>
    SqliteSettingsRepository(appDatabase: ref.watch(appDatabaseProvider));

@Riverpod(keepAlive: true)
AlarmScheduler alarmScheduler(Ref ref) => LocalNotificationAlarmScheduler(
  plugin: FlutterLocalNotificationsPlugin(),
  settingsRepository: ref.watch(settingsRepositoryProvider),
  systemSoundService: ref.watch(systemSoundServiceProvider),
);

@Riverpod(keepAlive: true)
Clock clock(Ref ref) => DateTime.now;

@Riverpod(keepAlive: true)
ScreenWakelock screenWakelock(Ref ref) => WakelockPlusScreenWakelock();

@Riverpod(keepAlive: true)
PermissionService permissionService(Ref ref) =>
    PermissionHandlerPermissionService();

@riverpod
SoundPreviewer soundPreviewer(Ref ref) {
  final previewer = RoutingSoundPreviewer(
    assetPreviewer: AudioplayersSoundPreviewer(audioPlayer: AudioPlayer()),
    systemPreviewer: MethodChannelSystemSoundPreviewer(),
  );

  ref.onDispose(() {
    previewer.dispose();
  });

  return previewer;
}

@Riverpod(keepAlive: true)
DeviceLockService deviceLockService(Ref ref) =>
    MethodChannelDeviceLockService();

@Riverpod(keepAlive: true)
SystemSoundService systemSoundService(Ref ref) =>
    MethodChannelSystemSoundService();

@Riverpod(keepAlive: true)
AppInfoService appInfoService(Ref ref) => PackageInfoAppInfoService();
