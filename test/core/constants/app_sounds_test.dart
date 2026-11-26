import 'package:flutter_test/flutter_test.dart';
import 'package:multi_timer/core/constants/app_sounds.dart';

void main() {
  group('AppSounds.labelOf', () {
    // Percorre o catálogo inteiro: se alguém trocar um label ou id,
    // o teste acusa. O "for" gera um teste para cada som.
    for (final sound in AppSounds.all) {
      test('devolve o label do som "${sound.id}"', () {
        expect(AppSounds.labelOf(sound.id), sound.label);
      });
    }

    test('id desconhecido devolve o label do primeiro som', () {
      expect(AppSounds.labelOf('inexistente'), AppSounds.all.first.label);
    });

    test('id vazio devolve o label do primeiro som', () {
      expect(AppSounds.labelOf(''), AppSounds.all.first.label);
    });
  });

  group('AppSounds.all', () {
    test('contém o som "default", usado como padrão nas configurações', () {
      expect(AppSounds.all.any((sound) => sound.id == 'default'), isTrue);
    });

    test('não tem ids repetidos', () {
      final ids = AppSounds.all.map((sound) => sound.id).toList();

      expect(ids.toSet().length, ids.length);
    });
  });
}
