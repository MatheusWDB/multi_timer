import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multi_timer/domain/entities/settings_entity.dart';
import 'package:multi_timer/domain/repositories/settings_repository.dart';
import 'package:multi_timer/domain/services/screen_wakelock.dart';
import 'package:multi_timer/presentation/pages/home/home_page.dart';
import 'package:multi_timer/presentation/pages/home/widgets/home_timers_list.dart';
import 'package:multi_timer/presentation/providers/dependency_providers.dart';
import 'package:multi_timer/presentation/sheets/new_timer_sheet.dart';

import '../../../domain/fakes/fake_alarm_scheduler.dart';
import '../../../domain/fakes/fake_timer_repository.dart';

class _FakeScreenWakelock implements ScreenWakelock {
  @override
  Future<void> enable() async {}

  @override
  Future<void> disable() async {}
}

class _FakeSettingsRepository implements SettingsRepository {
  @override
  Future<SettingsEntity> getSettings() async => const SettingsEntity.defaults();

  @override
  Future<void> saveSettings(SettingsEntity settings) async {}
}

void main() {
  final fixedNow = DateTime(2026, 1, 1, 12, 0, 0);

  Future<void> pumpHome(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final container = ProviderContainer(
      overrides: [
        timerRepositoryProvider.overrideWithValue(FakeTimerRepository()),
        alarmSchedulerProvider.overrideWithValue(FakeAlarmScheduler()),
        clockProvider.overrideWithValue(() => fixedNow),
        screenWakelockProvider.overrideWithValue(_FakeScreenWakelock()),
        settingsRepositoryProvider.overrideWithValue(_FakeSettingsRepository()),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: HomePage()),
      ),
    );
    await tester.pumpAndSettle();
  }

  group('HomePage', () {
    testWidgets('mostra o título, a lista de timers e o botão de novo timer', (
      tester,
    ) async {
      await pumpHome(tester);

      expect(find.text('Timers'), findsOneWidget);
      expect(find.byType(HomeTimersList), findsOneWidget);
      expect(find.text('Novo timer'), findsOneWidget);
    });

    testWidgets('tocar em "Novo timer" abre o sheet de criação', (
      tester,
    ) async {
      await pumpHome(tester);

      await tester.tap(find.text('Novo timer'));
      await tester.pumpAndSettle();

      expect(find.byType(NewTimerSheet), findsOneWidget);
    });
  });
}
