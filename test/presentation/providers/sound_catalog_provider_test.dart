import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multi_timer/core/constants/app_sounds.dart';
import 'package:multi_timer/presentation/providers/dependency_providers.dart';
import 'package:multi_timer/presentation/providers/sound_catalog_provider.dart';

import '../../domain/fakes/fake_system_sound_service.dart';

void main() {
  final ringtone = SoundOption(
    id: AppSounds.systemIdOf('content://media/internal/audio/media/42'),
    label: 'Toque clássico',
  );

  late FakeSystemSoundService systemSounds;
  late ProviderContainer container;

  setUp(() {
    systemSounds = FakeSystemSoundService();
    container = ProviderContainer(
      overrides: [systemSoundServiceProvider.overrideWithValue(systemSounds)],
    );
    addTearDown(container.dispose);
  });

  Future<List<SoundOption>> loadCatalog() {
    return container.read(soundCatalogProvider.future);
  }

  group('soundCatalogProvider', () {
    test('sem sons do sistema devolve só os embutidos', () async {
      final catalog = await loadCatalog();

      expect(
        catalog.map((sound) => sound.id),
        AppSounds.all.map((sound) => sound.id),
      );
    });

    test('junta os embutidos e os do sistema, nesta ordem', () async {
      systemSounds.sounds = [ringtone];

      final catalog = await loadCatalog();

      expect(catalog, hasLength(AppSounds.all.length + 1));
      expect(catalog.last.id, ringtone.id);
      expect(catalog.last.label, 'Toque clássico');
      expect(
        catalog.take(AppSounds.all.length).map((sound) => sound.id),
        AppSounds.all.map((sound) => sound.id),
      );
    });

    test('erro no serviço devolve só os embutidos', () async {
      systemSounds.error = Exception('falha');

      final catalog = await loadCatalog();

      expect(catalog, hasLength(AppSounds.all.length));
    });

    test('carrega uma vez só', () async {
      systemSounds.sounds = [ringtone];

      await loadCatalog();
      await loadCatalog();

      expect(systemSounds.getSystemSoundsCalls, 1);
    });
  });
}
