import 'package:flutter_test/flutter_test.dart';
import 'package:multi_timer/core/constants/app_sounds.dart';
import 'package:multi_timer/core/constants/notification_constants.dart';

void main() {
  const ringtoneUri = 'content://media/internal/audio/media/42';
  final ringtoneId = AppSounds.systemIdOf(ringtoneUri);
  final defaultLabel = AppSounds.defaultOption.label;

  group('AppSounds.defaultOption', () {
    test('usa o id e a uri do alarme padrão do aparelho', () {
      expect(AppSounds.defaultUri, 'content://settings/system/alarm_alert');
      expect(AppSounds.defaultOption.id, AppSounds.defaultId);
      expect(
        AppSounds.defaultId,
        'system:content://settings/system/alarm_alert',
      );
      expect(AppSounds.defaultOption.label, 'Alarme padrão do aparelho');
    });

    test('o id padrão é um som do sistema e devolve a uri padrão', () {
      expect(AppSounds.isSystem(AppSounds.defaultId), isTrue);
      expect(AppSounds.uriOf(AppSounds.defaultId), AppSounds.defaultUri);
    });
  });

  group('AppSounds.labelOf', () {
    test('o id padrão devolve o label do alarme padrão', () {
      expect(AppSounds.labelOf(AppSounds.defaultId), defaultLabel);
    });

    // Percorre o catálogo embutido: hoje está vazio, mas o teste passa a
    // valer sozinho quando houver sons novos.
    for (final sound in AppSounds.all) {
      test('devolve o label do som "${sound.id}"', () {
        expect(AppSounds.labelOf(sound.id), sound.label);
      });
    }

    test('id desconhecido devolve o label do alarme padrão', () {
      expect(AppSounds.labelOf('inexistente'), defaultLabel);
    });

    test('id vazio devolve o label do alarme padrão', () {
      expect(AppSounds.labelOf(''), defaultLabel);
    });

    test('id de um som embutido antigo devolve o label do alarme padrão', () {
      expect(AppSounds.labelOf('soft_bell'), defaultLabel);
      expect(AppSounds.labelOf('default'), defaultLabel);
    });
  });

  group('AppSounds.labelOf - sons extras', () {
    final extra = [SoundOption(id: ringtoneId, label: 'Toque clássico')];

    test('devolve o label de um som que só existe nos extras', () {
      expect(AppSounds.labelOf(ringtoneId, extra: extra), 'Toque clássico');
    });

    test('o alarme padrão continua usando o label do app', () {
      final conflicting = [
        SoundOption(id: AppSounds.defaultId, label: 'Outro'),
      ];

      expect(
        AppSounds.labelOf(AppSounds.defaultId, extra: conflicting),
        defaultLabel,
      );
    });

    test('id fora do catálogo e dos extras devolve o alarme padrão', () {
      expect(
        AppSounds.labelOf('system:content://sumiu', extra: extra),
        defaultLabel,
      );
    });

    test('sem extras o id do sistema devolve o alarme padrão', () {
      expect(AppSounds.labelOf(ringtoneId), defaultLabel);
    });
  });

  group('AppSounds.all', () {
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

  group('AppSounds.isEmbedded', () {
    test('ids que não estão no catálogo embutido não são embutidos', () {
      expect(AppSounds.isEmbedded('soft_bell'), isFalse);
      expect(AppSounds.isEmbedded(ringtoneId), isFalse);
      expect(AppSounds.isEmbedded(AppSounds.defaultId), isFalse);
    });

    for (final sound in AppSounds.all) {
      test('o som "${sound.id}" é embutido', () {
        expect(AppSounds.isEmbedded(sound.id), isTrue);
      });
    }
  });

  group('AppSounds.resolve', () {
    test('som do sistema continua o mesmo', () {
      expect(AppSounds.resolve(ringtoneId), ringtoneId);
    });

    test('o alarme padrão continua o mesmo', () {
      expect(AppSounds.resolve(AppSounds.defaultId), AppSounds.defaultId);
    });

    test('ids antigos dos sons removidos caem no alarme padrão', () {
      for (final oldId in ['default', 'soft_bell', 'digital_beep', 'rooster']) {
        expect(AppSounds.resolve(oldId), AppSounds.defaultId);
      }
    });

    test('id vazio cai no alarme padrão', () {
      expect(AppSounds.resolve(''), AppSounds.defaultId);
    });

    for (final sound in AppSounds.all) {
      test('som embutido "${sound.id}" continua o mesmo', () {
        expect(AppSounds.resolve(sound.id), sound.id);
      });
    }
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

    test('o alarme padrão também gera uma chave "sys"', () {
      expect(
        AppSounds.channelKeyOf(AppSounds.defaultId),
        matches(RegExp(r'^sys[0-9a-f]+$')),
      );
      expect(
        AppSounds.channelKeyOf(AppSounds.defaultId),
        isNot(AppSounds.channelKeyOf(ringtoneId)),
      );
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
