// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sound_catalog_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(soundCatalog)
final soundCatalogProvider = SoundCatalogProvider._();

final class SoundCatalogProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<SoundOption>>,
          List<SoundOption>,
          FutureOr<List<SoundOption>>
        >
    with
        $FutureModifier<List<SoundOption>>,
        $FutureProvider<List<SoundOption>> {
  SoundCatalogProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'soundCatalogProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$soundCatalogHash();

  @$internal
  @override
  $FutureProviderElement<List<SoundOption>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<SoundOption>> create(Ref ref) {
    return soundCatalog(ref);
  }
}

String _$soundCatalogHash() => r'9e6966bd673be166934649d48416b1ae9bd2e159';
