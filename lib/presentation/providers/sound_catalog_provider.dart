import 'package:multi_timer/core/constants/app_sounds.dart';
import 'package:multi_timer/presentation/providers/dependency_providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'sound_catalog_provider.g.dart';

@Riverpod(keepAlive: true)
Future<List<SoundOption>> soundCatalog(Ref ref) async {
  try {
    final systemSounds = await ref
        .read(systemSoundServiceProvider)
        .getSystemSounds();

    return [...AppSounds.all, ...systemSounds];
  } catch (_) {
    return AppSounds.all;
  }
}
