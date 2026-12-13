import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multi_timer/core/constants/app_sounds.dart';
import 'package:multi_timer/presentation/providers/dependency_providers.dart';
import 'package:multi_timer/presentation/widgets/sound_tile.dart';

import '../../domain/fakes/fake_sound_previewer.dart';

void main() {
  late List<String> changes;
  late FakeSoundPreviewer previewer;

  setUp(() {
    changes = [];
    previewer = FakeSoundPreviewer();
    addTearDown(previewer.dispose);
  });

  Future<void> pumpTile(WidgetTester tester, {required String soundId}) {
    return tester.pumpWidget(
      ProviderScope(
        overrides: [soundPreviewerProvider.overrideWithValue(previewer)],
        child: MaterialApp(
          home: Scaffold(
            body: SoundTile(soundId: soundId, onChanged: changes.add),
          ),
        ),
      ),
    );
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
      await pumpTile(tester, soundId: 'soft_bell');

      expect(find.text('Som'), findsOneWidget);
      expect(find.text(AppSounds.labelOf('soft_bell')), findsOneWidget);
    });

    testWidgets('id desconhecido mostra o nome do primeiro som', (
      tester,
    ) async {
      await pumpTile(tester, soundId: 'inexistente');

      expect(find.text(AppSounds.all.first.label), findsOneWidget);
    });
  });

  group('SoundPickerSheet - lista', () {
    testWidgets('tocar no tile abre o sheet com todos os sons', (tester) async {
      await pumpTile(tester, soundId: 'default');

      await openSheet(tester);

      expect(find.byType(BottomSheet), findsOneWidget);
      for (final sound in AppSounds.all) {
        expect(inSheet(find.text(sound.label)), findsOneWidget);
      }
    });

    testWidgets('só o som atual aparece marcado com check', (tester) async {
      await pumpTile(tester, soundId: 'rooster');

      await openSheet(tester);

      expect(inSheet(find.byIcon(Icons.check)), findsOneWidget);

      final rooster = inSheet(find.widgetWithText(ListTile, 'Galo'));
      expect(
        find.descendant(of: rooster, matching: find.byIcon(Icons.check)),
        findsOneWidget,
      );
    });
  });

  group('SoundPickerSheet - escolha', () {
    testWidgets('escolher um som chama onChanged com o id e fecha o sheet', (
      tester,
    ) async {
      await pumpTile(tester, soundId: 'default');
      await openSheet(tester);

      await tester.tap(inSheet(find.text('Sino suave')));
      await tester.pumpAndSettle();

      expect(changes, ['soft_bell']);
      expect(find.byType(BottomSheet), findsNothing);
    });

    testWidgets('fechar sem escolher não chama onChanged', (tester) async {
      await pumpTile(tester, soundId: 'default');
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
      await pumpTile(tester, soundId: 'default');
      await openSheet(tester);

      // Segundo item da lista: soft_bell.
      await tester.tap(inSheet(find.byTooltip('Ouvir')).at(1));
      await tester.pumpAndSettle();

      expect(previewer.played, ['soft_bell']);
      expect(changes, isEmpty);
      expect(find.byType(BottomSheet), findsOneWidget);
      expect(inSheet(find.byTooltip('Parar')), findsOneWidget);
    });

    testWidgets('tocar de novo no som que está tocando para a pré-escuta', (
      tester,
    ) async {
      await pumpTile(tester, soundId: 'default');
      await openSheet(tester);
      await tester.tap(inSheet(find.byTooltip('Ouvir')).first);
      await tester.pumpAndSettle();

      await tester.tap(inSheet(find.byTooltip('Parar')));
      await tester.pumpAndSettle();

      expect(previewer.stopCalls, 1);
      expect(inSheet(find.byTooltip('Parar')), findsNothing);
      expect(inSheet(find.byTooltip('Ouvir')), findsNWidgets(5));
    });

    testWidgets('quando o som termina sozinho o botão volta a "Ouvir"', (
      tester,
    ) async {
      await pumpTile(tester, soundId: 'default');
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
      await pumpTile(tester, soundId: 'default');
      await openSheet(tester);

      await tester.tap(inSheet(find.byTooltip('Ouvir')).first);
      await tester.pumpAndSettle();
      await tester.tap(inSheet(find.byTooltip('Ouvir')).first);
      await tester.pumpAndSettle();

      expect(previewer.played, ['default', 'soft_bell']);
      expect(inSheet(find.byTooltip('Parar')), findsOneWidget);
    });
  });
}
