import 'package:flutter_test/flutter_test.dart';
import 'package:multi_timer/core/constants/app_sounds.dart';
import 'package:multi_timer/core/services/routing_sound_previewer.dart';

import '../../domain/fakes/fake_sound_previewer.dart';

void main() {
  final systemId = AppSounds.systemIdOf(
    'content://media/internal/audio/media/42',
  );

  late FakeSoundPreviewer assetPreviewer;
  late FakeSoundPreviewer systemPreviewer;
  late RoutingSoundPreviewer router;

  setUp(() {
    assetPreviewer = FakeSoundPreviewer();
    systemPreviewer = FakeSoundPreviewer();
    router = RoutingSoundPreviewer(
      assetPreviewer: assetPreviewer,
      systemPreviewer: systemPreviewer,
    );
    addTearDown(router.dispose);
  });

  group('RoutingSoundPreviewer - play', () {
    test('som embutido toca no previewer de assets', () async {
      await router.play('soft_bell');

      expect(assetPreviewer.played, ['soft_bell']);
      expect(systemPreviewer.played, isEmpty);
    });

    test('som do sistema toca no previewer nativo', () async {
      await router.play(systemId);

      expect(systemPreviewer.played, [systemId]);
      expect(assetPreviewer.played, isEmpty);
    });

    test(
      'tocar um som do sistema para o embutido que estava tocando',
      () async {
        await router.play('soft_bell');

        await router.play(systemId);

        expect(assetPreviewer.stopCalls, 1);
      },
    );

    test(
      'tocar um som embutido para o do sistema que estava tocando',
      () async {
        await router.play(systemId);

        await router.play('soft_bell');

        expect(systemPreviewer.stopCalls, 1);
      },
    );
  });

  group('RoutingSoundPreviewer - stop', () {
    test('para os dois previewers', () async {
      await router.stop();

      expect(assetPreviewer.stopCalls, 1);
      expect(systemPreviewer.stopCalls, 1);
    });
  });

  group('RoutingSoundPreviewer - onCompleted', () {
    test('avisa quando qualquer um dos dois termina', () async {
      var completions = 0;
      final subscription = router.onCompleted.listen((_) => completions++);
      addTearDown(subscription.cancel);

      assetPreviewer.complete();
      systemPreviewer.complete();
      await pumpEventQueue();

      expect(completions, 2);
    });
  });

  group('RoutingSoundPreviewer - dispose', () {
    test('libera os dois previewers', () async {
      await router.dispose();

      expect(assetPreviewer.disposed, isTrue);
      expect(systemPreviewer.disposed, isTrue);
    });
  });
}
