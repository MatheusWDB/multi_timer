// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'permissions_status_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(permissionsStatus)
final permissionsStatusProvider = PermissionsStatusProvider._();

final class PermissionsStatusProvider
    extends
        $FunctionalProvider<
          AsyncValue<PermissionsStatus>,
          PermissionsStatus,
          FutureOr<PermissionsStatus>
        >
    with
        $FutureModifier<PermissionsStatus>,
        $FutureProvider<PermissionsStatus> {
  PermissionsStatusProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'permissionsStatusProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$permissionsStatusHash();

  @$internal
  @override
  $FutureProviderElement<PermissionsStatus> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<PermissionsStatus> create(Ref ref) {
    return permissionsStatus(ref);
  }
}

String _$permissionsStatusHash() => r'b1298a2a4289258066d23a12a8e56e4f1c7ba704';
