import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multi_timer/core/constants/app_sounds.dart';
import 'package:multi_timer/domain/entities/app_theme_mode.dart';
import 'package:multi_timer/domain/entities/settings_entity.dart';
import 'package:multi_timer/domain/repositories/settings_repository.dart';
import 'package:multi_timer/presentation/pages/battery_guide/battery_guide_page.dart';
import 'package:multi_timer/presentation/pages/settings/settings_page.dart';
import 'package:multi_timer/presentation/providers/dependency_providers.dart';

import '../../../domain/fakes/fake_app_info_service.dart';
import '../../../domain/fakes/fake_permission_service.dart';
import '../../../domain/fakes/fake_sound_previewer.dart';
import '../../../domain/fakes/fake_system_sound_service.dart';

// Repositório em memória: guarda o que foi salvo para o teste conferir.
class _FakeSettingsRepository implements SettingsRepository {
  SettingsEntity current;

  _FakeSettingsRepository(this.current);

  @override
  Future<SettingsEntity> getSettings() async => current;

  @override
  Future<void> saveSettings(SettingsEntity settings) async {
    current = settings;
  }
}

void main() {
  final defaultLabel = AppSounds.defaultOption.label;
  final ringtone = SoundOption(
    id: AppSounds.systemIdOf('content://media/internal/audio/media/42'),
    label: 'Toque clássico',
  );

  final customSettings = SettingsEntity(
    defaultSoundId: AppSounds.defaultId,
    vibrate: false,
    keepScreenOn: true,
    themeMode: AppThemeMode.dark,
    historyRetentionDays: 30,
  );

  late _FakeSettingsRepository repository;
  late FakeSystemSoundService systemSounds;
  late FakeAppInfoService appInfo;

  setUp(() {
    systemSounds = FakeSystemSoundService()..sounds = [ringtone];
    appInfo = FakeAppInfoService();
  });

  Future<void> pumpPage(
    WidgetTester tester, {
    SettingsEntity? settings,
    bool settle = true,
  }) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    repository = _FakeSettingsRepository(settings ?? customSettings);
    final container = ProviderContainer(
      overrides: [
        settingsRepositoryProvider.overrideWithValue(repository),
        soundPreviewerProvider.overrideWithValue(FakeSoundPreviewer()),
        permissionServiceProvider.overrideWithValue(FakePermissionService()),
        systemSoundServiceProvider.overrideWithValue(systemSounds),
        appInfoServiceProvider.overrideWithValue(appInfo),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: SettingsPage()),
      ),
    );
    if (settle) await tester.pumpAndSettle();
  }

  SwitchListTile switchTile(WidgetTester tester, String title) {
    return tester.widget<SwitchListTile>(
      find.widgetWithText(SwitchListTile, title),
    );
  }

  group('SettingsPage - exibição', () {
    testWidgets('enquanto carrega mostra o indicador, já com o AppBar', (
      tester,
    ) async {
      await pumpPage(tester, settle: false);

      expect(find.text('Ajustes'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      await tester.pumpAndSettle();
    });

    testWidgets('mostra os valores atuais de cada ajuste', (tester) async {
      await pumpPage(tester);

      expect(find.text(defaultLabel), findsOneWidget);
      expect(switchTile(tester, 'Vibrar').value, isFalse);
      expect(switchTile(tester, 'Manter tela ligada').value, isTrue);

      final theme = tester.widget<SegmentedButton<AppThemeMode>>(
        find.byType(SegmentedButton<AppThemeMode>),
      );
      expect(theme.selected, {AppThemeMode.dark});

      final retention = tester.widget<DropdownMenu<int>>(
        find.byType(DropdownMenu<int>),
      );
      expect(retention.initialSelection, 30);
    });

    testWidgets('som padrão antigo mostra o nome do alarme padrão', (
      tester,
    ) async {
      await pumpPage(
        tester,
        settings: customSettings.copyWith(defaultSoundId: 'rooster'),
      );

      expect(find.text(defaultLabel), findsOneWidget);
    });

    testWidgets('retenção fora das opções padrão entra no menu, em ordem', (
      tester,
    ) async {
      await pumpPage(
        tester,
        settings: customSettings.copyWith(historyRetentionDays: 45),
      );

      final retention = tester.widget<DropdownMenu<int>>(
        find.byType(DropdownMenu<int>),
      );
      expect(retention.dropdownMenuEntries.map((entry) => entry.value), [
        7,
        30,
        45,
        90,
        365,
      ]);
      expect(retention.initialSelection, 45);
    });
  });

  group('SettingsPage - versão do app', () {
    testWidgets('mostra a versão no fim da lista', (tester) async {
      await pumpPage(tester);

      expect(find.text('Versão 1.0.0 (1)'), findsOneWidget);
    });

    testWidgets('mostra a versão informada pelo serviço', (tester) async {
      appInfo.version = '2.3.4 (7)';

      await pumpPage(tester);

      expect(find.text('Versão 2.3.4 (7)'), findsOneWidget);
    });
  });

  group('SettingsPage - salvar alterações', () {
    testWidgets('alternar "Vibrar" salva o novo valor', (tester) async {
      await pumpPage(tester);

      await tester.tap(find.widgetWithText(SwitchListTile, 'Vibrar'));
      await tester.pumpAndSettle();

      expect(repository.current.vibrate, isTrue);
      expect(switchTile(tester, 'Vibrar').value, isTrue);
    });

    testWidgets('alternar "Manter tela ligada" salva o novo valor', (
      tester,
    ) async {
      await pumpPage(tester);

      await tester.tap(
        find.widgetWithText(SwitchListTile, 'Manter tela ligada'),
      );
      await tester.pumpAndSettle();

      expect(repository.current.keepScreenOn, isFalse);
    });

    testWidgets('escolher outro tema salva o tema', (tester) async {
      await pumpPage(tester);

      await tester.tap(find.text('Claro'));
      await tester.pumpAndSettle();

      expect(repository.current.themeMode, AppThemeMode.light);
    });

    testWidgets('escolher outro som salva o som padrão', (tester) async {
      await pumpPage(tester);

      await tester.tap(find.text('Som'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(BottomSheet),
          matching: find.text('Toque clássico'),
        ),
      );
      await tester.pumpAndSettle();

      expect(repository.current.defaultSoundId, ringtone.id);
      expect(find.text('Toque clássico'), findsOneWidget);
    });

    testWidgets('escolher outra retenção salva os dias', (tester) async {
      await pumpPage(tester);

      final dropdown = find.byType(DropdownMenu<int>);
      final textField = find.descendant(
        of: dropdown,
        matching: find.byType(TextField),
      );

      await tester.tap(textField);
      await tester.pumpAndSettle();

      await tester.tap(find.text('90').last);
      await tester.pumpAndSettle();

      expect(repository.current.historyRetentionDays, 90);
    });

    testWidgets('mudar um ajuste não altera os outros', (tester) async {
      await pumpPage(tester);

      await tester.tap(find.text('Escuro'));
      await tester.tap(find.widgetWithText(SwitchListTile, 'Vibrar'));
      await tester.pumpAndSettle();

      expect(repository.current.defaultSoundId, AppSounds.defaultId);
      expect(repository.current.keepScreenOn, isTrue);
      expect(repository.current.historyRetentionDays, 30);
      expect(repository.current.vibrate, isTrue);
    });
  });

  group('SettingsPage - alarmes e bateria', () {
    testWidgets('mostra a linha que leva à tela de orientação', (tester) async {
      await pumpPage(tester);

      expect(find.text('Alarmes e bateria'), findsOneWidget);
      expect(
        find.text('Garanta que o alarme toque com o app fechado'),
        findsOneWidget,
      );
    });

    testWidgets('tocar na linha abre a tela de orientação de bateria', (
      tester,
    ) async {
      await pumpPage(tester);

      await tester.tap(find.text('Alarmes e bateria'));
      await tester.pumpAndSettle();

      expect(find.byType(BatteryGuidePage), findsOneWidget);
    });
  });
}
