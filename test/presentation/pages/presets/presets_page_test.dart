import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multi_timer/domain/entities/settings_entity.dart';
import 'package:multi_timer/domain/repositories/settings_repository.dart';
import 'package:multi_timer/presentation/pages/presets/presets_page.dart';
import 'package:multi_timer/presentation/pages/presets/widgets/presets_list.dart';
import 'package:multi_timer/presentation/providers/dependency_providers.dart';
import 'package:multi_timer/presentation/sheets/preset_sheet.dart';

import '../../../domain/fakes/fake_alarm_scheduler.dart';
import '../../../domain/fakes/fake_preset_repository.dart';
import '../../../domain/fakes/fake_timer_repository.dart';

class _FakeSettingsRepository implements SettingsRepository {
  @override
  Future<SettingsEntity> getSettings() async => const SettingsEntity.defaults();

  @override
  Future<void> saveSettings(SettingsEntity settings) async {}
}

void main() {
  final fixedNow = DateTime(2026, 1, 1, 12, 0, 0);

  Future<void> pumpPage(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final container = ProviderContainer(
      overrides: [
        presetRepositoryProvider.overrideWithValue(FakePresetRepository()),
        timerRepositoryProvider.overrideWithValue(FakeTimerRepository()),
        alarmSchedulerProvider.overrideWithValue(FakeAlarmScheduler()),
        clockProvider.overrideWithValue(() => fixedNow),
        settingsRepositoryProvider.overrideWithValue(_FakeSettingsRepository()),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: PresetsPage()),
      ),
    );
    await tester.pumpAndSettle();
  }

  group('PresetsPage', () {
    testWidgets('mostra o título, a lista e o botão de novo preset', (
      tester,
    ) async {
      await pumpPage(tester);

      expect(find.text('Presets'), findsOneWidget);
      expect(find.byType(PresetsList), findsOneWidget);
      expect(find.text('Novo preset'), findsOneWidget);
    });

    testWidgets('tocar em "Novo preset" abre o sheet de criação', (
      tester,
    ) async {
      await pumpPage(tester);

      await tester.tap(find.text('Novo preset'));
      await tester.pumpAndSettle();

      expect(find.byType(PresetSheet), findsOneWidget);
    });
  });
}
