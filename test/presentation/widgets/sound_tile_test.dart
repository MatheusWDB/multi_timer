import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multi_timer/core/constants/app_sounds.dart';
import 'package:multi_timer/presentation/providers/dependency_providers.dart';
import 'package:multi_timer/presentation/widgets/sound_tile.dart';

import '../../domain/fakes/fake_sound_previewer.dart';
import '../../domain/fakes/fake_system_sound_service.dart';

void main() {
  final defaultLabel = AppSounds.defaultOption.label;
  final ringtone = SoundOption(
    id: AppSounds.systemIdOf('content://media/internal/audio/media/42'),
    label: 'Toque clássico',
  );

  late List<String> changes;
  late FakeSoundPreviewer previewer;
  late FakeSystemSoundService systemSounds;

  setUp(() {
    changes = [];
    previewer = FakeSoundPreviewer();
    systemSounds = FakeSystemSoundService();
    addTearDown(previewer.dispose);
  });

  Future<void> pumpTile(WidgetTester tester, {required String soundId}) async {
    // Tela alta, para o sheet mostrar a lista inteira sem rolar.
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          soundPreviewerProvider.overrideWithValue(previewer),
          systemSoundServiceProvider.overrideWithValue(systemSounds),
        ],
        child: MaterialApp(
          home: Scaffold(
            body: SoundTile(soundId: soundId, onChanged: changes.add),
          ),
        ),
      ),
    );
    // Deixa o catálogo de sons carregar.
    await tester.pumpAndSettle();
  }

  Future<void> openSheet(WidgetTester tester) async {
    await tester.tap(find.byType(SoundTile));
    await tester.pumpAndSettle();
  }

  // Busca só dentro do sheet, para não confundir com o subtítulo do tile.
  Finder inSheet(Finder matching) {
    return find.descendant(of: find.byType(BottomSheet), matching: matching);
  }

  group('SoundTile - exibição', () {
    testWidgets('mostra o título e o nome do som atual', (tester) async {
      await pumpTile(tester, soundId: AppSounds.defaultId);

      expect(find.text('Som'), findsOneWidget);
      expect(find.text(defaultLabel), findsOneWidget);
    });

    testWidgets('id desconhecido mostra o nome do alarme padrão', (
      tester,
    ) async {
      await pumpTile(tester, soundId: 'inexistente');

      expect(find.text(defaultLabel), findsOneWidget);
    });

    testWidgets('id de um som embutido antigo mostra o alarme padrão', (
      tester,
    ) async {
      await pumpTile(tester, soundId: 'soft_bell');

      expect(find.text(defaultLabel), findsOneWidget);
    });
  });

  group('SoundPickerSheet - lista', () {
    testWidgets('tocar no tile abre o sheet com o alarme padrão', (
      tester,
    ) async {
      await pumpTile(tester, soundId: AppSounds.defaultId);

      await openSheet(tester);

      expect(find.byType(BottomSheet), findsOneWidget);
      expect(inSheet(find.text(defaultLabel)), findsOneWidget);
      for (final sound in AppSounds.all) {
        expect(inSheet(find.text(sound.label)), findsOneWidget);
      }
    });

    testWidgets('só o som atual aparece marcado com check', (tester) async {
      await pumpTile(tester, soundId: AppSounds.defaultId);

      await openSheet(tester);

      expect(inSheet(find.byIcon(Icons.check)), findsOneWidget);

      final row = inSheet(find.widgetWithText(ListTile, defaultLabel));
      expect(
        find.descendant(of: row, matching: find.byIcon(Icons.check)),
        findsOneWidget,
      );
    });

    testWidgets('id antigo aparece marcado como o alarme padrão', (
      tester,
    ) async {
      await pumpTile(tester, soundId: 'soft_bell');

      await openSheet(tester);

      final row = inSheet(find.widgetWithText(ListTile, defaultLabel));
      expect(
        find.descendant(of: row, matching: find.byIcon(Icons.check)),
        findsOneWidget,
      );
    });
  });

  group('SoundPickerSheet - escolha', () {
    testWidgets('escolher o alarme padrão chama onChanged com o id e fecha', (
      tester,
    ) async {
      systemSounds.sounds = [ringtone];
      await pumpTile(tester, soundId: ringtone.id);
      await openSheet(tester);

      await tester.tap(inSheet(find.text(defaultLabel)));
      await tester.pumpAndSettle();

      expect(changes, [AppSounds.defaultId]);
      expect(find.byType(BottomSheet), findsNothing);
    });

    testWidgets('fechar sem escolher não chama onChanged', (tester) async {
      await pumpTile(tester, soundId: AppSounds.defaultId);
      await openSheet(tester);

      // Canto da tela: fica na área escura, fora do sheet.
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();

      expect(changes, isEmpty);
      expect(find.byType(BottomSheet), findsNothing);
    });
  });

  group('SoundPickerSheet - pré-escuta', () {
    testWidgets('ouvir toca o som sem selecionar nem fechar o sheet', (
      tester,
    ) async {
      await pumpTile(tester, soundId: AppSounds.defaultId);
      await openSheet(tester);

      // Primeiro item da lista: o alarme padrão.
      await tester.tap(inSheet(find.byTooltip('Ouvir')).first);
      await tester.pumpAndSettle();

      expect(previewer.played, [AppSounds.defaultId]);
      expect(changes, isEmpty);
      expect(find.byType(BottomSheet), findsOneWidget);
      expect(inSheet(find.byTooltip('Parar')), findsOneWidget);
    });

    testWidgets('tocar de novo no som que está tocando para a pré-escuta', (
      tester,
    ) async {
      await pumpTile(tester, soundId: AppSounds.defaultId);
      await openSheet(tester);
      await tester.tap(inSheet(find.byTooltip('Ouvir')).first);
      await tester.pumpAndSettle();

      await tester.tap(inSheet(find.byTooltip('Parar')));
      await tester.pumpAndSettle();

      expect(previewer.stopCalls, 1);
      expect(inSheet(find.byTooltip('Parar')), findsNothing);
      // O alarme padrão mais os sons embutidos.
      expect(
        inSheet(find.byTooltip('Ouvir')),
        findsNWidgets(1 + AppSounds.all.length),
      );
    });

    testWidgets('quando o som termina sozinho o botão volta a "Ouvir"', (
      tester,
    ) async {
      await pumpTile(tester, soundId: AppSounds.defaultId);
      await openSheet(tester);
      await tester.tap(inSheet(find.byTooltip('Ouvir')).first);
      await tester.pumpAndSettle();
      expect(inSheet(find.byTooltip('Parar')), findsOneWidget);

      previewer.complete();
      await tester.pumpAndSettle();

      expect(inSheet(find.byTooltip('Parar')), findsNothing);
    });

    testWidgets('ouvir outro som toca o novo e marca só ele como tocando', (
      tester,
    ) async {
      systemSounds.sounds = [ringtone];
      await pumpTile(tester, soundId: AppSounds.defaultId);
      await openSheet(tester);

      await tester.tap(inSheet(find.byTooltip('Ouvir')).first);
      await tester.pumpAndSettle();
      // O primeiro já está tocando, então o primeiro "Ouvir" é o próximo.
      await tester.tap(inSheet(find.byTooltip('Ouvir')).first);
      await tester.pumpAndSettle();

      expect(previewer.played, [AppSounds.defaultId, ringtone.id]);
      expect(inSheet(find.byTooltip('Parar')), findsOneWidget);
    });
  });

  group('SoundTile - sons do sistema', () {
    testWidgets('mostra o nome do som do sistema escolhido', (tester) async {
      systemSounds.sounds = [ringtone];

      await pumpTile(tester, soundId: ringtone.id);

      expect(find.text('Toque clássico'), findsOneWidget);
    });

    testWidgets('som do sistema que sumiu mostra o nome do alarme padrão', (
      tester,
    ) async {
      await pumpTile(tester, soundId: ringtone.id);

      expect(find.text(defaultLabel), findsOneWidget);
    });

    testWidgets('sem sons do sistema o sheet mostra só o alarme padrão', (
      tester,
    ) async {
      await pumpTile(tester, soundId: AppSounds.defaultId);

      await openSheet(tester);

      expect(
        inSheet(find.byType(ListTile)),
        findsNWidgets(1 + AppSounds.all.length),
      );
    });

    testWidgets(
      'com sons do sistema o sheet mostra o alarme padrão e os sons',
      (tester) async {
        systemSounds.sounds = [ringtone];
        await pumpTile(tester, soundId: AppSounds.defaultId);

        await openSheet(tester);

        expect(inSheet(find.text(defaultLabel)), findsOneWidget);
        expect(inSheet(find.text('Toque clássico')), findsOneWidget);
        expect(
          inSheet(find.byType(ListTile)),
          findsNWidgets(1 + AppSounds.all.length + 1),
        );
      },
    );

    testWidgets(
      'escolher um som do sistema chama onChanged com o id prefixado',
      (tester) async {
        systemSounds.sounds = [ringtone];
        await pumpTile(tester, soundId: AppSounds.defaultId);
        await openSheet(tester);

        await tester.tap(inSheet(find.text('Toque clássico')));
        await tester.pumpAndSettle();

        expect(changes, [ringtone.id]);
        expect(find.byType(BottomSheet), findsNothing);
      },
    );

    testWidgets('só o som do sistema atual aparece marcado com check', (
      tester,
    ) async {
      systemSounds.sounds = [ringtone];
      await pumpTile(tester, soundId: ringtone.id);

      await openSheet(tester);

      expect(inSheet(find.byIcon(Icons.check)), findsOneWidget);

      final row = inSheet(find.widgetWithText(ListTile, 'Toque clássico'));
      expect(
        find.descendant(of: row, matching: find.byIcon(Icons.check)),
        findsOneWidget,
      );
    });

    testWidgets('ouvir um som do sistema toca o id prefixado', (tester) async {
      systemSounds.sounds = [ringtone];
      await pumpTile(tester, soundId: AppSounds.defaultId);
      await openSheet(tester);

      // O som do sistema é o último da lista.
      await tester.tap(inSheet(find.byTooltip('Ouvir')).last);
      await tester.pumpAndSettle();

      expect(previewer.played, [ringtone.id]);
      expect(changes, isEmpty);
    });
  });
}
