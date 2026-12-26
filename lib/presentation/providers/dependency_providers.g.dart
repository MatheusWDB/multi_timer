// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dependency_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(appDatabase)
final appDatabaseProvider = AppDatabaseProvider._();

final class AppDatabaseProvider
    extends $FunctionalProvider<AppDatabase, AppDatabase, AppDatabase>
    with $Provider<AppDatabase> {
  AppDatabaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appDatabaseProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appDatabaseHash();

  @$internal
  @override
  $ProviderElement<AppDatabase> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AppDatabase create(Ref ref) {
    return appDatabase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AppDatabase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AppDatabase>(value),
    );
  }
}

String _$appDatabaseHash() => r'98a09c6cfd43966155dfbdb0787fa18c85438e13';

@ProviderFor(timerRepository)
final timerRepositoryProvider = TimerRepositoryProvider._();

final class TimerRepositoryProvider
    extends
        $FunctionalProvider<TimerRepository, TimerRepository, TimerRepository>
    with $Provider<TimerRepository> {
  TimerRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'timerRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$timerRepositoryHash();

  @$internal
  @override
  $ProviderElement<TimerRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  TimerRepository create(Ref ref) {
    return timerRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TimerRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TimerRepository>(value),
    );
  }
}

String _$timerRepositoryHash() => r'eca3856ee2aa23883ec55bf7f26a424a40b7378e';

@ProviderFor(presetRepository)
final presetRepositoryProvider = PresetRepositoryProvider._();

final class PresetRepositoryProvider
    extends
        $FunctionalProvider<
          PresetRepository,
          PresetRepository,
          PresetRepository
        >
    with $Provider<PresetRepository> {
  PresetRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'presetRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$presetRepositoryHash();

  @$internal
  @override
  $ProviderElement<PresetRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  PresetRepository create(Ref ref) {
    return presetRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PresetRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PresetRepository>(value),
    );
  }
}

String _$presetRepositoryHash() => r'3512ad656cfedbaa82f7ae33a8356fd927909df5';

@ProviderFor(settingsRepository)
final settingsRepositoryProvider = SettingsRepositoryProvider._();

final class SettingsRepositoryProvider
    extends
        $FunctionalProvider<
          SettingsRepository,
          SettingsRepository,
          SettingsRepository
        >
    with $Provider<SettingsRepository> {
  SettingsRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'settingsRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$settingsRepositoryHash();

  @$internal
  @override
  $ProviderElement<SettingsRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  SettingsRepository create(Ref ref) {
    return settingsRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SettingsRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SettingsRepository>(value),
    );
  }
}

String _$settingsRepositoryHash() =>
    r'898f72fecb1919e918ad776c4753866919d0095d';

@ProviderFor(alarmScheduler)
final alarmSchedulerProvider = AlarmSchedulerProvider._();

final class AlarmSchedulerProvider
    extends $FunctionalProvider<AlarmScheduler, AlarmScheduler, AlarmScheduler>
    with $Provider<AlarmScheduler> {
  AlarmSchedulerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'alarmSchedulerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$alarmSchedulerHash();

  @$internal
  @override
  $ProviderElement<AlarmScheduler> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AlarmScheduler create(Ref ref) {
    return alarmScheduler(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AlarmScheduler value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AlarmScheduler>(value),
    );
  }
}

String _$alarmSchedulerHash() => r'6ff5405470a8314a88b7be63da2e9cbc55904be0';

@ProviderFor(clock)
final clockProvider = ClockProvider._();

final class ClockProvider extends $FunctionalProvider<Clock, Clock, Clock>
    with $Provider<Clock> {
  ClockProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'clockProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$clockHash();

  @$internal
  @override
  $ProviderElement<Clock> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Clock create(Ref ref) {
    return clock(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Clock value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Clock>(value),
    );
  }
}

String _$clockHash() => r'ce4c8073e4878f6859ed9a59fae2c1819b4179af';

@ProviderFor(screenWakelock)
final screenWakelockProvider = ScreenWakelockProvider._();

final class ScreenWakelockProvider
    extends $FunctionalProvider<ScreenWakelock, ScreenWakelock, ScreenWakelock>
    with $Provider<ScreenWakelock> {
  ScreenWakelockProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'screenWakelockProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$screenWakelockHash();

  @$internal
  @override
  $ProviderElement<ScreenWakelock> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ScreenWakelock create(Ref ref) {
    return screenWakelock(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ScreenWakelock value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ScreenWakelock>(value),
    );
  }
}

String _$screenWakelockHash() => r'4c96746c6fa4c3b73cf3794ff3f0dae20192e43f';

@ProviderFor(permissionService)
final permissionServiceProvider = PermissionServiceProvider._();

final class PermissionServiceProvider
    extends
        $FunctionalProvider<
          PermissionService,
          PermissionService,
          PermissionService
        >
    with $Provider<PermissionService> {
  PermissionServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'permissionServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$permissionServiceHash();

  @$internal
  @override
  $ProviderElement<PermissionService> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  PermissionService create(Ref ref) {
    return permissionService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PermissionService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PermissionService>(value),
    );
  }
}

String _$permissionServiceHash() => r'dd95ba11f71ab745d27f8c0656f0c045a97a3ecb';

@ProviderFor(soundPreviewer)
final soundPreviewerProvider = SoundPreviewerProvider._();

final class SoundPreviewerProvider
    extends $FunctionalProvider<SoundPreviewer, SoundPreviewer, SoundPreviewer>
    with $Provider<SoundPreviewer> {
  SoundPreviewerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'soundPreviewerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$soundPreviewerHash();

  @$internal
  @override
  $ProviderElement<SoundPreviewer> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SoundPreviewer create(Ref ref) {
    return soundPreviewer(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SoundPreviewer value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SoundPreviewer>(value),
    );
  }
}

String _$soundPreviewerHash() => r'0d3ee896edbd50928282443b3d13a47ccbd86fec';

@ProviderFor(deviceLockService)
final deviceLockServiceProvider = DeviceLockServiceProvider._();

final class DeviceLockServiceProvider
    extends
        $FunctionalProvider<
          DeviceLockService,
          DeviceLockService,
          DeviceLockService
        >
    with $Provider<DeviceLockService> {
  DeviceLockServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'deviceLockServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$deviceLockServiceHash();

  @$internal
  @override
  $ProviderElement<DeviceLockService> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  DeviceLockService create(Ref ref) {
    return deviceLockService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DeviceLockService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DeviceLockService>(value),
    );
  }
}

String _$deviceLockServiceHash() => r'8752b195990e62bf3fe1bc9948077cacbdff177c';

@ProviderFor(systemSoundService)
final systemSoundServiceProvider = SystemSoundServiceProvider._();

final class SystemSoundServiceProvider
    extends
        $FunctionalProvider<
          SystemSoundService,
          SystemSoundService,
          SystemSoundService
        >
    with $Provider<SystemSoundService> {
  SystemSoundServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'systemSoundServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$systemSoundServiceHash();

  @$internal
  @override
  $ProviderElement<SystemSoundService> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  SystemSoundService create(Ref ref) {
    return systemSoundService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SystemSoundService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SystemSoundService>(value),
    );
  }
}

String _$systemSoundServiceHash() =>
    r'e90660fb01490e1d2dc30adde906a1b52782900a';

@ProviderFor(appInfoService)
final appInfoServiceProvider = AppInfoServiceProvider._();

final class AppInfoServiceProvider
    extends $FunctionalProvider<AppInfoService, AppInfoService, AppInfoService>
    with $Provider<AppInfoService> {
  AppInfoServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appInfoServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appInfoServiceHash();

  @$internal
  @override
  $ProviderElement<AppInfoService> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AppInfoService create(Ref ref) {
    return appInfoService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AppInfoService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AppInfoService>(value),
    );
  }
}

String _$appInfoServiceHash() => r'15c89e59122a9eb3a187a042a85f8b76d912ed59';
