import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multi_timer/domain/entities/timer.dart';
import 'package:multi_timer/domain/entities/timer_status.dart';
import 'package:multi_timer/presentation/pages/history/widgets/clear_history_button.dart';
import 'package:multi_timer/presentation/providers/dependency_providers.dart';

import '../../../../domain/fakes/fake_timer_repository.dart';

void main() {
  final fixedNow = DateTime(2026, 1, 1, 12, 0, 0);

  late FakeTimerRepository repository;

  setUp(() => repository = FakeTimerRepository());

  Future<void> insertTimer(TimerStatus status) {
    final isClosed =
        status == TimerStatus.finished || status == TimerStatus.stopped;

    return repository.insert(
      TimerEntity(
        name: 'Timer',
        soundId: 'default',
        color: 0xFF000000,
        durationSeconds: 60,
        remainingSeconds: 60,
        notificationId: 1,
        createdAt: fixedNow,
        status: status,
        endsAt: status == TimerStatus.running
            ? fixedNow.add(const Duration(minutes: 5))
            : null,
        finishedAt: isClosed ? fixedNow : null,
      ),
    );
  }

  Future<void> pumpButton(WidgetTester tester) async {
    final container = ProviderContainer(
      overrides: [timerRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          home: Scaffold(appBar: AppBar(actions: const [ClearHistoryButton()])),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  VoidCallback? onPressed(WidgetTester tester) {
    return tester
        .widget<TextButton>(find.widgetWithText(TextButton, 'Limpar'))
        .onPressed;
  }

  Future<void> openConfirmation(WidgetTester tester) async {
    await tester.tap(find.widgetWithText(TextButton, 'Limpar'));
    await tester.pumpAndSettle();
  }

  group('ClearHistoryButton - estado', () {
    testWidgets('sem histórico o botão fica desabilitado', (tester) async {
      await pumpButton(tester);

      expect(onPressed(tester), isNull);
    });

    testWidgets('só com timers ativos o botão continua desabilitado', (
      tester,
    ) async {
      await insertTimer(TimerStatus.running);
      await pumpButton(tester);

      expect(onPressed(tester), isNull);
    });

    testWidgets('com histórico o botão fica habilitado', (tester) async {
      await insertTimer(TimerStatus.finished);
      await pumpButton(tester);

      expect(onPressed(tester), isNotNull);
    });
  });

  group('ClearHistoryButton - limpar', () {
    testWidgets('tocar pede confirmação', (tester) async {
      await insertTimer(TimerStatus.finished);
      await pumpButton(tester);

      await openConfirmation(tester);

      expect(find.text('Limpar histórico'), findsOneWidget);
      expect(
        find.text('Tem certeza que deseja limpar o histórico?'),
        findsOneWidget,
      );
    });

    testWidgets('confirmar apaga o histórico e mantém os timers ativos', (
      tester,
    ) async {
      await insertTimer(TimerStatus.finished);
      await insertTimer(TimerStatus.stopped);
      await insertTimer(TimerStatus.running);
      await pumpButton(tester);

      await openConfirmation(tester);
      await tester.tap(find.widgetWithText(FilledButton, 'Limpar'));
      await tester.pumpAndSettle();

      expect(repository.timers, hasLength(1));
      expect(repository.timers.single.status, TimerStatus.running);
      expect(onPressed(tester), isNull);
    });

    testWidgets('cancelar mantém o histórico', (tester) async {
      await insertTimer(TimerStatus.finished);
      await pumpButton(tester);

      await openConfirmation(tester);
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();

      expect(repository.timers, hasLength(1));
      expect(onPressed(tester), isNotNull);
    });
  });
}
