import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multi_timer/core/constants/app_sounds.dart';
import 'package:multi_timer/core/services/method_channel_system_sound_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('br.com.hematsu.multi_timer/system_sounds');
  const uri = 'content://media/internal/audio/media/42';

  late MethodChannelSystemSoundService service;
  late List<MethodCall> calls;

  setUp(() {
    service = MethodChannelSystemSoundService();
    calls = [];
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  // Simula o lado nativo. Sem chamar isto, o canal não tem handler e lança
  // MissingPluginException, como no isolate de segundo plano.
  void mockNative(Object? Function(MethodCall call) handler) {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          calls.add(call);
          return handler(call);
        });
  }

  group('getSystemSounds', () {
    test('converte os mapas em sons com o id prefixado', () async {
      mockNative(
        (call) => [
          {'title': 'Toque clássico', 'uri': uri},
        ],
      );

      final sounds = await service.getSystemSounds();

      expect(sounds, hasLength(1));
      expect(sounds.single.id, AppSounds.systemIdOf(uri));
      expect(sounds.single.label, 'Toque clássico');
    });

    test('resposta nula devolve lista vazia', () async {
      mockNative((call) => null);

      expect(await service.getSystemSounds(), isEmpty);
    });

    test('sem o lado nativo devolve lista vazia', () async {
      expect(await service.getSystemSounds(), isEmpty);
    });

    test('erro da plataforma devolve lista vazia', () async {
      mockNative((call) => throw PlatformException(code: 'erro'));

      expect(await service.getSystemSounds(), isEmpty);
    });
  });

  group('isAvailable', () {
    test('som embutido é sempre disponível, sem consultar o nativo', () async {
      mockNative((call) => false);

      expect(await service.isAvailable('soft_bell'), isTrue);
      expect(calls, isEmpty);
    });

    test('envia a uri sem o prefixo', () async {
      mockNative((call) => true);

      await service.isAvailable(AppSounds.systemIdOf(uri));

      expect(calls.single.method, 'soundExists');
      expect(calls.single.arguments, {'uri': uri});
    });

    test('o nativo confirmando que existe devolve true', () async {
      mockNative((call) => true);

      expect(await service.isAvailable(AppSounds.systemIdOf(uri)), isTrue);
    });

    test('o nativo dizendo que não existe devolve false', () async {
      mockNative((call) => false);

      expect(await service.isAvailable(AppSounds.systemIdOf(uri)), isFalse);
    });

    // No isolate do "+1 min" o canal não existe: na dúvida, mantém o som.
    test('sem o lado nativo assume que o som existe', () async {
      expect(await service.isAvailable(AppSounds.systemIdOf(uri)), isTrue);
    });

    test('erro da plataforma assume que o som existe', () async {
      mockNative((call) => throw PlatformException(code: 'erro'));

      expect(await service.isAvailable(AppSounds.systemIdOf(uri)), isTrue);
    });
  });
}
