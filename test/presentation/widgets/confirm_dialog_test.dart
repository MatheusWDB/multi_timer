import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multi_timer/presentation/widgets/confirm_dialog.dart';

void main() {
  bool? result;

  setUp(() => result = null);

  // Monta uma tela com um botão que abre o diálogo e guarda o resultado.
  Future<void> openDialog(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                result = await showConfirmDialog(
                  context,
                  title: 'Excluir timer',
                  message: 'Tem certeza?',
                  confirmLabel: 'Excluir',
                );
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

  group('showConfirmDialog - conteúdo', () {
    testWidgets('mostra título, mensagem e os dois botões', (tester) async {
      await openDialog(tester);

      expect(find.text('Excluir timer'), findsOneWidget);
      expect(find.text('Tem certeza?'), findsOneWidget);
      expect(find.text('Cancelar'), findsOneWidget);
      expect(find.text('Excluir'), findsOneWidget);
    });
  });

  group('showConfirmDialog - resultado', () {
    testWidgets('confirmar devolve true e fecha o diálogo', (tester) async {
      await openDialog(tester);

      await tester.tap(find.text('Excluir'));
      await tester.pumpAndSettle();

      expect(result, isTrue);
      expect(find.byType(AlertDialog), findsNothing);
    });

    testWidgets('cancelar devolve false e fecha o diálogo', (tester) async {
      await openDialog(tester);

      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();

      expect(result, isFalse);
      expect(find.byType(AlertDialog), findsNothing);
    });

    testWidgets('tocar fora do diálogo devolve false', (tester) async {
      await openDialog(tester);

      // Canto da tela: fica na área escura, fora do diálogo.
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();

      expect(result, isFalse);
      expect(find.byType(AlertDialog), findsNothing);
    });
  });
}
