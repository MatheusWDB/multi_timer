import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multi_timer/domain/entities/settings_entity.dart';
import 'package:multi_timer/domain/entities/timer.dart';
import 'package:multi_timer/domain/entities/timer_status.dart';
import 'package:multi_timer/domain/repositories/settings_repository.dart';
import 'package:multi_timer/domain/services/screen_wakelock.dart';
import 'package:multi_timer/presentation/pages/app_shell.dart';
import 'package:multi_timer/presentation/providers/dependency_providers.dart';

import '../../domain/fakes/fake_alarm_scheduler.dart';
import '../../domain/fakes/fake_permission_service.dart';
import '../../domain/fakes/fake_timer_repository.dart';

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
  const dialogTitle = 'Permissão necessária';

  late FakeTimerRepository repository;
  late FakePermissionService permissions;

  setUp(() {
    repository = FakeTimerRepository();
    permissions = FakePermissionService();
  });

  Future<void> pumpShell(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final container = ProviderContainer(
      overrides: [
        timerRepositoryProvider.overrideWithValue(repository),
        alarmSchedulerProvider.overrideWithValue(FakeAlarmScheduler()),
        clockProvider.overrideWithValue(() => fixedNow),
        screenWakelockProvider.overrideWithValue(_FakeScreenWakelock()),
        settingsRepositoryProvider.overrideWithValue(_FakeSettingsRepository()),
        permissionServiceProvider.overrideWithValue(permissions),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: AppShell()),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> openTab(WidgetTester tester, String label) async {
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text(label),
      ),
    );
    await tester.pumpAndSettle();
  }

  // Simula ir para segundo plano e voltar.
  Future<void> backgroundAndResume(WidgetTester tester) async {
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
  }

  Future<void> insertRunning(String name) {
    return repository.insert(
      TimerEntity(
        name: name,
        soundId: 'default',
        color: 0xFFE4572E,
        durationSeconds: 600,
        remainingSeconds: 600,
        notificationId: 1,
        createdAt: fixedNow,
        status: TimerStatus.running,
        endsAt: fixedNow.add(const Duration(minutes: 10)),
      ),
    );
  }

  Future<void> insertFinished(String name, {DateTime? finishedAt}) {
    return repository.insert(
      TimerEntity(
        name: name,
        soundId: 'default',
        color: 0xFFE4572E,
        durationSeconds: 600,
        remainingSeconds: 600,
        notificationId: 2,
        createdAt: fixedNow,
        finishedAt: finishedAt ?? fixedNow,
        status: TimerStatus.finished,
      ),
    );
  }

  // Timer que venceu enquanto o app estava fechado.
  Future<void> insertExpired(String name) {
    return repository.insert(
      TimerEntity(
        name: name,
        soundId: 'default',
        color: 0xFFE4572E,
        durationSeconds: 600,
        remainingSeconds: 600,
        notificationId: 3,
        createdAt: fixedNow.subtract(const Duration(minutes: 10)),
        status: TimerStatus.running,
        endsAt: fixedNow.subtract(const Duration(minutes: 1)),
      ),
    );
  }

  group('AppShell - navegação', () {
    testWidgets('abre na Home e troca de aba pela barra inferior', (
      tester,
    ) async {
      await pumpShell(tester);

      expect(find.text('Novo timer'), findsOneWidget);

      await openTab(tester, 'Presets');
      expect(find.text('Novo preset'), findsOneWidget);

      await openTab(tester, 'Ajustes');
      expect(find.text('Vibrar'), findsOneWidget);
    });
  });

  group('AppShell - permissões', () {
    testWidgets('ao abrir pede notificações e alarmes exatos', (tester) async {
      await pumpShell(tester);

      expect(permissions.requestNotificationsCalls, 1);
      expect(permissions.requestExactAlarmsCalls, 1);
    });

    testWidgets('com tudo concedido não mostra o diálogo', (tester) async {
      await pumpShell(tester);

      expect(find.text(dialogTitle), findsNothing);
    });

    testWidgets('notificações negadas mostram o diálogo', (tester) async {
      permissions.notificationsGranted = false;

      await pumpShell(tester);

      expect(find.text(dialogTitle), findsOneWidget);
    });

    testWidgets('alarme exato negado mostra o diálogo', (tester) async {
      permissions.exactAlarmsGranted = false;

      await pumpShell(tester);

      expect(find.text(dialogTitle), findsOneWidget);
    });

    testWidgets('as duas negadas mostram um diálogo só', (tester) async {
      permissions.notificationsGranted = false;
      permissions.exactAlarmsGranted = false;

      await pumpShell(tester);

      expect(find.text(dialogTitle), findsOneWidget);
    });

    testWidgets('"Abrir ajustes" abre os ajustes uma vez e fecha', (
      tester,
    ) async {
      permissions.notificationsGranted = false;
      await pumpShell(tester);

      await tester.tap(find.text('Abrir ajustes'));
      await tester.pumpAndSettle();

      expect(permissions.openSettingsCalls, 1);
      expect(find.text(dialogTitle), findsNothing);
    });

    testWidgets('"Agora não" fecha sem abrir os ajustes', (tester) async {
      permissions.notificationsGranted = false;
      await pumpShell(tester);

      await tester.tap(find.text('Agora não'));
      await tester.pumpAndSettle();

      expect(permissions.openSettingsCalls, 0);
      expect(find.text(dialogTitle), findsNothing);
    });

    testWidgets('trocar de aba e voltar do segundo plano não pede de novo', (
      tester,
    ) async {
      await pumpShell(tester);

      await openTab(tester, 'Histórico');
      await backgroundAndResume(tester);

      expect(permissions.requestNotificationsCalls, 1);
      expect(permissions.requestExactAlarmsCalls, 1);
    });
  });

  group('AppShell - voltar do segundo plano', () {
    testWidgets('a lista de timers é recarregada', (tester) async {
      await pumpShell(tester);
      expect(find.text('Macarrão'), findsNothing);

      // Mudança feita "por fora", como as ações da notificação fazem.
      await insertRunning('Macarrão');
      await backgroundAndResume(tester);

      expect(find.text('Macarrão'), findsOneWidget);
    });

    testWidgets('o histórico é recarregado', (tester) async {
      await pumpShell(tester);
      await openTab(tester, 'Histórico');
      expect(find.text('Café'), findsNothing);

      await insertFinished('Café');
      await backgroundAndResume(tester);

      expect(find.text('Café'), findsOneWidget);
    });
  });

  group('AppShell - limpeza do histórico', () {
    final oldDate = fixedNow.subtract(const Duration(days: 40));

    testWidgets('ao abrir apaga o histórico mais antigo que a retenção', (
      tester,
    ) async {
      await insertFinished('Antigo', finishedAt: oldDate);
      await insertFinished('Recente');

      await pumpShell(tester);

      expect(repository.timers.map((timer) => timer.name), ['Recente']);
    });

    testWidgets('ao voltar do segundo plano limpa antes de recarregar', (
      tester,
    ) async {
      await pumpShell(tester);
      await openTab(tester, 'Histórico');

      await insertFinished('Antigo', finishedAt: oldDate);
      await backgroundAndResume(tester);

      expect(repository.timers, isEmpty);
      expect(find.text('Antigo'), findsNothing);
    });
  });

  group('AppShell - aviso de timers finalizados', () {
    testWidgets('um timer vencido mostra o nome dele', (tester) async {
      await insertExpired('Macarrão');

      await pumpShell(tester);

      expect(find.text('Macarrão terminou'), findsOneWidget);
    });

    testWidgets('vários timers vencidos mostram a quantidade', (tester) async {
      await insertExpired('Macarrão');
      await insertExpired('Café');

      await pumpShell(tester);

      expect(find.text('2 timers terminaram'), findsOneWidget);
    });

    testWidgets('sem timers vencidos não mostra aviso', (tester) async {
      await insertRunning('Macarrão');

      await pumpShell(tester);

      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('ao voltar do segundo plano avisa dos que venceram', (
      tester,
    ) async {
      await pumpShell(tester);
      expect(find.byType(SnackBar), findsNothing);

      await insertExpired('Macarrão');
      await backgroundAndResume(tester);

      expect(find.text('Macarrão terminou'), findsOneWidget);
    });

    testWidgets('o aviso é limpo e não se acumula com o próximo', (
      tester,
    ) async {
      await insertExpired('Macarrão');
      await pumpShell(tester);
      expect(find.text('Macarrão terminou'), findsOneWidget);

      // Espera o primeiro SnackBar sumir (duração de 6 s).
      await tester.pump(const Duration(seconds: 7));
      await tester.pumpAndSettle();

      await insertExpired('Café');
      await backgroundAndResume(tester);

      expect(find.text('Café terminou'), findsOneWidget);
      expect(find.text('2 timers terminaram'), findsNothing);
    });
  });
}
