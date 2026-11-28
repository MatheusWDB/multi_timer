import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multi_timer/presentation/widgets/duration_input.dart';

void main() {
  // Com a escala de fonte padrão (1.0), cada item da roda mede 48.
  const itemExtent = 48.0;
  const warning = 'Informe pelo menos 1 segundo';

  late List<int> changes;

  setUp(() => changes = []);

  Future<void> pumpInput(WidgetTester tester, {required int initial}) {
    return tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: DurationInput(
              initialSeconds: initial,
              onChanged: changes.add,
            ),
          ),
        ),
      ),
    );
  }

  // Arrasta uma roda para cima o número de itens informado.
  // Índices das rodas: 0 = horas, 1 = minutos, 2 = segundos.
  Future<void> spinWheel(WidgetTester tester, int wheel, int items) async {
    await tester.drag(
      find.byType(ListWheelScrollView).at(wheel),
      Offset(0, -itemExtent * items),
    );
    await tester.pumpAndSettle();
  }

  group('DurationInput - exibição', () {
    testWidgets('mostra os rótulos das três rodas', (tester) async {
      await pumpInput(tester, initial: 60);

      expect(find.text('h'), findsOneWidget);
      expect(find.text('min'), findsOneWidget);
      expect(find.text('s'), findsOneWidget);
      expect(find.byType(ListWheelScrollView), findsNWidgets(3));
    });

    testWidgets('separa a duração inicial em horas, minutos e segundos', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();

      await pumpInput(tester, initial: 3725); // 1h 02min 05s

      expect(tester.getSemantics(find.bySemanticsLabel('Horas')).value, '1');
      expect(tester.getSemantics(find.bySemanticsLabel('Minutos')).value, '2');
      expect(tester.getSemantics(find.bySemanticsLabel('Segundos')).value, '5');

      handle.dispose();
    });

    testWidgets('não chama onChanged ao abrir', (tester) async {
      await pumpInput(tester, initial: 90);

      expect(changes, isEmpty);
    });
  });

  group('DurationInput - aviso de duração mínima', () {
    testWidgets('duração inicial zero mostra o aviso', (tester) async {
      await pumpInput(tester, initial: 0);

      expect(find.text(warning), findsOneWidget);
    });

    testWidgets('duração inicial válida não mostra o aviso', (tester) async {
      await pumpInput(tester, initial: 65);

      expect(find.text(warning), findsNothing);
    });

    testWidgets('o aviso some quando uma roda sai do zero', (tester) async {
      await pumpInput(tester, initial: 0);
      expect(find.text(warning), findsOneWidget);

      await spinWheel(tester, 2, 1);

      expect(find.text(warning), findsNothing);
    });
  });

  group('DurationInput - giro das rodas', () {
    testWidgets('roda de minutos devolve o total em segundos', (tester) async {
      await pumpInput(tester, initial: 0);

      await spinWheel(tester, 1, 3);

      expect(changes.last, 180);
    });

    testWidgets('roda de segundos devolve o total em segundos', (tester) async {
      await pumpInput(tester, initial: 0);

      await spinWheel(tester, 2, 5);

      expect(changes.last, 5);
    });

    testWidgets('roda de horas devolve o total em segundos', (tester) async {
      await pumpInput(tester, initial: 0);

      await spinWheel(tester, 0, 2);

      expect(changes.last, 7200);
    });

    testWidgets('girar soma ao valor inicial sem perder as outras rodas', (
      tester,
    ) async {
      await pumpInput(tester, initial: 65); // 1min 05s

      await spinWheel(tester, 2, 5); // segundos: 05 -> 10

      expect(changes.last, 70);
    });
  });
}
