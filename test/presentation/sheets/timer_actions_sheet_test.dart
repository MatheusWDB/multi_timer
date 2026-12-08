import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multi_timer/domain/entities/timer.dart';
import 'package:multi_timer/domain/entities/timer_status.dart';
import 'package:multi_timer/presentation/sheets/timer_actions_sheet.dart';

void main() {
  TimerAction? result;
  late bool closed;

  setUp(() {
    result = null;
    closed = false;
  });

  final timer = TimerEntity(
    name: 'Macarrão',
    soundId: 'default',
    color: 0xFFE4572E,
    durationSeconds: 600,
    remainingSeconds: 600,
    notificationId: 1,
    createdAt: DateTime(2026, 1, 1, 12),
    status: TimerStatus.paused,
  );

  // Abre o sheet por um botão e guarda o que ele devolver.
  Future<void> openSheet(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                result = await showTimerActionsSheet(context, timer: timer);
                closed = true;
              },
              child: const Text('Abrir'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Abrir'));
    await tester.pumpAndSettle();
  }

  group('TimerActionsSheet - conteúdo', () {
    testWidgets('mostra o nome do timer e as quatro ações', (tester) async {
      await openSheet(tester);

      expect(find.text('Macarrão'), findsOneWidget);
      expect(find.text('Adicionar 1 minuto'), findsOneWidget);
      expect(find.text('Reiniciar'), findsOneWidget);
      expect(find.text('Parar'), findsOneWidget);
      expect(find.text('Excluir'), findsOneWidget);
    });
  });

  group('TimerActionsSheet - escolha', () {
    final options = {
      'Adicionar 1 minuto': TimerAction.addMinute,
      'Reiniciar': TimerAction.restart,
      'Parar': TimerAction.stop,
      'Excluir': TimerAction.delete,
    };

    for (final option in options.entries) {
      testWidgets('"${option.key}" devolve ${option.value.name} e fecha', (
        tester,
      ) async {
        await openSheet(tester);

        await tester.tap(find.text(option.key));
        await tester.pumpAndSettle();

        expect(result, option.value);
        expect(find.byType(BottomSheet), findsNothing);
      });
    }

    testWidgets('fechar sem escolher devolve null', (tester) async {
      await openSheet(tester);

      // Canto da tela: fica na área escura, fora do sheet.
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();

      expect(closed, isTrue);
      expect(result, isNull);
      expect(find.byType(BottomSheet), findsNothing);
    });
  });
}
