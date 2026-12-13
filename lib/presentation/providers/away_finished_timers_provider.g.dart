// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'away_finished_timers_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(AwayFinishedTimers)
final awayFinishedTimersProvider = AwayFinishedTimersProvider._();

final class AwayFinishedTimersProvider
    extends $NotifierProvider<AwayFinishedTimers, List<TimerEntity>> {
  AwayFinishedTimersProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'awayFinishedTimersProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$awayFinishedTimersHash();

  @$internal
  @override
  AwayFinishedTimers create() => AwayFinishedTimers();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<TimerEntity> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<TimerEntity>>(value),
    );
  }
}

String _$awayFinishedTimersHash() =>
    r'd199df5353ea65bc176c1eacfe29e799c29c3369';

abstract class _$AwayFinishedTimers extends $Notifier<List<TimerEntity>> {
  List<TimerEntity> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<List<TimerEntity>, List<TimerEntity>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<List<TimerEntity>, List<TimerEntity>>,
              List<TimerEntity>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
