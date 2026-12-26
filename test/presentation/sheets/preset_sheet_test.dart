import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multi_timer/core/constants/app_colors.dart';
import 'package:multi_timer/core/constants/app_sounds.dart';
import 'package:multi_timer/domain/entities/preset.dart';
import 'package:multi_timer/domain/entities/settings_entity.dart';
import 'package:multi_timer/domain/exceptions/timer_exceptions.dart';
import 'package:multi_timer/domain/repositories/settings_repository.dart';
import 'package:multi_timer/presentation/providers/dependency_providers.dart';
import 'package:multi_timer/presentation/providers/presets_provider.dart';
import 'package:multi_timer/presentation/providers/settings_provider.dart';
import 'package:multi_timer/presentation/sheets/preset_sheet.dart';

import '../../domain/fakes/fake_preset_repository.dart';

class _FakeSettingsRepository implements SettingsRepository {
  @override
  Future<SettingsEntity> getSettings() async => const SettingsEntity.defaults();

  @override
  Future<void> saveSettings(SettingsEntity settings) async {}
}

void main() {
  final fixedNow = DateTime(2026, 1, 1, 12, 0, 0);
  // Com a escala de fonte padrão (1.0), cada item da roda mede 48.
  const itemExtent = 48.0;

  late FakePresetRepository repository;

  setUp(() => repository = FakePresetRepository());

  Future<PresetEntity> insertPreset() {
    return repository.insert(
      PresetEntity(
        name: 'Café coado',
        durationSeconds: 300,
        color: AppColors.timerColors[1],
        soundId: AppSounds.defaultId,
        createdAt: fixedNow,
        position: 0,
      ),
    );
  }

  Future<void> openSheet(WidgetTester tester, {PresetEntity? preset}) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final container = ProviderContainer(
      overrides: [
        presetRepositoryProvider.overrideWithValue(repository),
        clockProvider.overrideWithValue(() => fixedNow),
        settingsRepositoryProvider.overrideWithValue(_FakeSettingsRepository()),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          home: Scaffold(
            body: Consumer(
              builder: (context, ref, _) {
                ref.watch(settingsProvider);
                ref.watch(presetsProvider);
                return TextButton(
                  onPressed: () => showPresetSheet(context, preset: preset),
                  child: const Text('Abrir'),
                );
              },
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Abrir'));
    await tester.pumpAndSettle();
  }

  // Gira a roda de minutos (índice 1) o número de itens informado.
  Future<void> spinMinutes(WidgetTester tester, int items) async {
    await tester.drag(
      find.byType(ListWheelScrollView).at(1),
      Offset(0, -itemExtent * items),
    );
    await tester.pumpAndSettle();
  }

  Finder saveButton() => find.widgetWithText(FilledButton, 'Salvar');

  bool canSave(WidgetTester tester) {
    return tester.widget<FilledButton>(saveButton()).onPressed != null;
  }

  Future<void> save(WidgetTester tester) async {
    await tester.tap(saveButton());
    await tester.pumpAndSettle();
  }

  group('PresetSheet - criar', () {
    testWidgets('abre vazio, com som padrão e sem o botão de excluir', (
      tester,
    ) async {
      await openSheet(tester);

      expect(find.text('Novo modelo'), findsOneWidget);
      expect(find.text(AppSounds.defaultOption.label), findsOneWidget);
      expect(find.text('Excluir modelo'), findsNothing);
      expect(canSave(tester), isFalse);
    });

    testWidgets('só habilita Salvar com nome e duração válidos', (
      tester,
    ) async {
      await openSheet(tester);

      await tester.enterText(find.byType(TextField), 'Ovo');
      await tester.pump();
      expect(canSave(tester), isFalse); // falta a duração

      await spinMinutes(tester, 5);
      expect(canSave(tester), isTrue);

      await tester.enterText(find.byType(TextField), '   ');
      await tester.pump();
      expect(canSave(tester), isFalse); // nome só com espaços
    });

    testWidgets('salva o modelo com os dados informados e fecha', (
      tester,
    ) async {
      await openSheet(tester);

      await tester.enterText(find.byType(TextField), '  Ovo cozido  ');
      await tester.tap(find.byType(Ink).at(1));
      await tester.pump();
      await spinMinutes(tester, 3);
      await save(tester);

      final preset = repository.presets.single;
      expect(preset.name, 'Ovo cozido');
      expect(preset.durationSeconds, 180);
      expect(preset.color, AppColors.timerColors[1]);
      expect(preset.soundId, AppSounds.defaultId);
      expect(preset.position, 0);
      expect(preset.createdAt, fixedNow);
      expect(find.byType(PresetSheet), findsNothing);
    });
  });

  group('PresetSheet - editar', () {
    testWidgets('abre com os dados do modelo e o botão de excluir', (
      tester,
    ) async {
      final preset = await insertPreset();
      await openSheet(tester, preset: preset);

      final field = tester.widget<TextField>(find.byType(TextField));
      expect(find.text('Editar modelo'), findsOneWidget);
      expect(field.controller!.text, 'Café coado');
      expect(find.text('Excluir modelo'), findsOneWidget);
      expect(canSave(tester), isTrue);
    });

    testWidgets('salvar sem mexer na duração mantém a duração original', (
      tester,
    ) async {
      final preset = await insertPreset();
      await openSheet(tester, preset: preset);

      await save(tester);

      expect(repository.presets.single.durationSeconds, 300);
      expect(find.byType(PresetSheet), findsNothing);
    });

    testWidgets('alterar o nome atualiza o mesmo modelo', (tester) async {
      final preset = await insertPreset();
      await openSheet(tester, preset: preset);

      await tester.enterText(find.byType(TextField), '  Café forte  ');
      await tester.pump();
      await save(tester);

      expect(repository.presets, hasLength(1));
      expect(repository.presets.single.id, preset.id);
      expect(repository.presets.single.name, 'Café forte');
    });
  });

  group('PresetSheet - excluir', () {
    testWidgets('confirmar exclui o modelo e fecha o sheet', (tester) async {
      final preset = await insertPreset();
      await openSheet(tester, preset: preset);

      await tester.tap(find.widgetWithText(TextButton, 'Excluir modelo'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Excluir'));
      await tester.pumpAndSettle();

      expect(repository.presets, isEmpty);
      expect(find.byType(PresetSheet), findsNothing);
    });

    testWidgets('cancelar a confirmação mantém o modelo e o sheet', (
      tester,
    ) async {
      final preset = await insertPreset();
      await openSheet(tester, preset: preset);

      await tester.tap(find.widgetWithText(TextButton, 'Excluir modelo'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();

      expect(repository.presets, hasLength(1));
      expect(find.byType(PresetSheet), findsOneWidget);
    });
  });

  group('PresetSheet - erros', () {
    testWidgets('erro ao salvar aparece dentro do sheet e ele continua '
        'aberto', (tester) async {
      repository.error = const InvalidDurationException('Duração inválida.');
      await openSheet(tester);

      await tester.enterText(find.byType(TextField), 'Ovo');
      await spinMinutes(tester, 1);
      await save(tester);

      expect(find.text('Duração inválida.'), findsOneWidget);
      expect(find.byType(PresetSheet), findsOneWidget);
      expect(canSave(tester), isTrue);
    });
  });
}
