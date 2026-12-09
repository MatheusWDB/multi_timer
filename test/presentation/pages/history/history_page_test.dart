import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multi_timer/domain/entities/timer.dart';
import 'package:multi_timer/domain/entities/timer_status.dart';
import 'package:multi_timer/presentation/pages/history/history_page.dart';
import 'package:multi_timer/presentation/pages/history/widgets/history_list.dart';
import 'package:multi_timer/presentation/providers/dependency_providers.dart';

import '../../../domain/fakes/fake_alarm_scheduler.dart';
import '../../../domain/fakes/fake_timer_repository.dart';

void main() {
  final fixedNow = DateTime(2026, 1, 1, 12, 0, 0);

  late FakeTimerRepository repository;

  setUp(() => repository = FakeTimerRepository());

  Future<void> pumpPage(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final container = ProviderContainer(
      overrides: [
        timerRepositoryProvider.overrideWithValue(repository),
        alarmSchedulerProvider.overrideWithValue(FakeAlarmScheduler()),
        clockProvider.overrideWithValue(() => fixedNow),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: HistoryPage()),
      ),
    );
    await tester.pumpAndSettle();
  }

  group('HistoryPage', () {
    testWidgets('mostra o título, a lista e o botão Limpar', (tester) async {
      await pumpPage(tester);

      expect(find.text('Histórico'), findsOneWidget);
      expect(find.byType(HistoryList), findsOneWidget);
      expect(find.widgetWithText(TextButton, 'Limpar'), findsOneWidget);
    });

    testWidgets('limpar o histórico esvazia a lista na tela', (tester) async {
      await repository.insert(
        TimerEntity(
          name: 'Macarrão',
          soundId: 'default',
          color: 0xFF000000,
          durationSeconds: 600,
          remainingSeconds: 600,
          notificationId: 1,
          createdAt: fixedNow,
          finishedAt: fixedNow,
          status: TimerStatus.finished,
        ),
      );
      await pumpPage(tester);
      expect(find.text('Macarrão'), findsOneWidget);

      await tester.tap(find.widgetWithText(TextButton, 'Limpar'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Limpar'));
      await tester.pumpAndSettle();

      expect(find.text('Macarrão'), findsNothing);
      expect(find.text('Nenhum timer no histórico'), findsOneWidget);
    });
  });
}
