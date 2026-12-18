import 'package:flutter_test/flutter_test.dart';
import 'package:multi_timer/core/constants/app_sounds.dart';
import 'package:multi_timer/core/constants/notification_constants.dart';

void main() {
  const ringtoneUri = 'content://media/internal/audio/media/42';
  final ringtoneId = AppSounds.systemIdOf(ringtoneUri);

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

  group('AppSounds.labelOf - sons extras', () {
    final extra = [SoundOption(id: ringtoneId, label: 'Toque clássico')];

    test('devolve o label de um som que só existe nos extras', () {
      expect(AppSounds.labelOf(ringtoneId, extra: extra), 'Toque clássico');
    });

    test('som embutido continua usando o label do app', () {
      final conflicting = [const SoundOption(id: 'default', label: 'Outro')];

      expect(
        AppSounds.labelOf('default', extra: conflicting),
        AppSounds.all.first.label,
      );
    });

    test('id fora do catálogo e dos extras devolve o primeiro som', () {
      expect(
        AppSounds.labelOf('system:content://sumiu', extra: extra),
        AppSounds.all.first.label,
      );
    });

    test('sem extras o id do sistema devolve o primeiro som', () {
      expect(AppSounds.labelOf(ringtoneId), AppSounds.all.first.label);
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

    test('nenhum som embutido usa o prefixo reservado do sistema', () {
      for (final sound in AppSounds.all) {
        expect(AppSounds.isSystem(sound.id), isFalse);
      }
    });
  });

  group('AppSounds.assetPathOf', () {
    test('monta o caminho do asset a partir do id', () {
      expect(AppSounds.assetPathOf('soft_bell'), 'sounds/alarm_soft_bell.mp3');
    });

    test('não inclui o prefixo "assets/" (o AssetSource já o assume)', () {
      for (final sound in AppSounds.all) {
        expect(AppSounds.assetPathOf(sound.id), isNot(startsWith('assets/')));
      }
    });

    // Os mesmos arquivos servem de som da notificação (res/raw), então o
    // nome precisa seguir o prefixo usado lá.
    for (final sound in AppSounds.all) {
      test('o caminho do som "${sound.id}" usa o prefixo das notificações', () {
        expect(
          AppSounds.assetPathOf(sound.id),
          contains('${NotificationConstants.soundResourcePrefix}${sound.id}'),
        );
      });
    }
  });

  group('AppSounds.isSystem', () {
    test('id com o prefixo é um som do sistema', () {
      expect(AppSounds.isSystem(ringtoneId), isTrue);
    });

    test('id embutido não é um som do sistema', () {
      expect(AppSounds.isSystem('soft_bell'), isFalse);
    });

    test('id vazio não é um som do sistema', () {
      expect(AppSounds.isSystem(''), isFalse);
    });

    test('prefixo no meio do id não conta', () {
      expect(AppSounds.isSystem('meu_system:x'), isFalse);
    });
  });

  group('AppSounds.systemIdOf e uriOf', () {
    test('systemIdOf monta o prefixo seguido da uri', () {
      expect(AppSounds.systemIdOf(ringtoneUri), 'system:$ringtoneUri');
    });

    test('uriOf devolve a uri sem o prefixo', () {
      expect(AppSounds.uriOf('system:$ringtoneUri'), ringtoneUri);
    });

    test('ida e volta preserva a uri', () {
      expect(AppSounds.uriOf(AppSounds.systemIdOf(ringtoneUri)), ringtoneUri);
    });
  });

  group('AppSounds.channelKeyOf', () {
    for (final sound in AppSounds.all) {
      test('som embutido "${sound.id}" usa o próprio id', () {
        expect(AppSounds.channelKeyOf(sound.id), sound.id);
      });
    }

    test('som do sistema usa "sys" mais o hash do id', () {
      expect(AppSounds.channelKeyOf(ringtoneId), 'sys3d20b34a');
    });

    test('a mesma uri sempre gera a mesma chave', () {
      expect(
        AppSounds.channelKeyOf(AppSounds.systemIdOf(ringtoneUri)),
        AppSounds.channelKeyOf(AppSounds.systemIdOf(ringtoneUri)),
      );
    });

    test('uris diferentes geram chaves diferentes', () {
      final other = AppSounds.systemIdOf(
        'content://media/internal/audio/media/43',
      );

      expect(AppSounds.channelKeyOf(other), 'sys3e20b4dd');
      expect(
        AppSounds.channelKeyOf(other),
        isNot(AppSounds.channelKeyOf(ringtoneId)),
      );
    });

    test('a chave só tem letras minúsculas e números', () {
      expect(
        AppSounds.channelKeyOf(ringtoneId),
        matches(RegExp(r'^sys[0-9a-f]+$')),
      );
    });
  });
}
