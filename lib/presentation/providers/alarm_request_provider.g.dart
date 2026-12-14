// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'alarm_request_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(AlarmRequest)
final alarmRequestProvider = AlarmRequestProvider._();

final class AlarmRequestProvider extends $NotifierProvider<AlarmRequest, int?> {
  AlarmRequestProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'alarmRequestProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$alarmRequestHash();

  @$internal
  @override
  AlarmRequest create() => AlarmRequest();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int?>(value),
    );
  }
}

String _$alarmRequestHash() => r'60643d7b19d62addd35080665a780e571bd65043';

abstract class _$AlarmRequest extends $Notifier<int?> {
  int? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<int?, int?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<int?, int?>,
              int?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
