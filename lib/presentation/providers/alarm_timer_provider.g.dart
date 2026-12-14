// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'alarm_timer_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(alarmTimer)
final alarmTimerProvider = AlarmTimerFamily._();

final class AlarmTimerProvider
    extends
        $FunctionalProvider<
          AsyncValue<TimerEntity?>,
          TimerEntity?,
          FutureOr<TimerEntity?>
        >
    with $FutureModifier<TimerEntity?>, $FutureProvider<TimerEntity?> {
  AlarmTimerProvider._({
    required AlarmTimerFamily super.from,
    required int super.argument,
  }) : super(
         retry: null,
         name: r'alarmTimerProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$alarmTimerHash();

  @override
  String toString() {
    return r'alarmTimerProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<TimerEntity?> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<TimerEntity?> create(Ref ref) {
    final argument = this.argument as int;
    return alarmTimer(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is AlarmTimerProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$alarmTimerHash() => r'e27c4bd1fb2d25fd24b6db44e959f4cb91889542';

final class AlarmTimerFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<TimerEntity?>, int> {
  AlarmTimerFamily._()
    : super(
        retry: null,
        name: r'alarmTimerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  AlarmTimerProvider call(int timerId) =>
      AlarmTimerProvider._(argument: timerId, from: this);

  @override
  String toString() => r'alarmTimerProvider';
}
