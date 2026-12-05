import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multi_timer/presentation/widgets/empty_state.dart';

void main() {
  Future<void> pumpEmptyState(WidgetTester tester, {String? hint}) {
    return tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: EmptyState(
            icon: Icons.timer_outlined,
            message: 'Nenhum timer em andamento',
            hint: hint,
          ),
        ),
      ),
    );
  }

  group('EmptyState', () {
    testWidgets('mostra o ícone e a mensagem', (tester) async {
      await pumpEmptyState(tester);

      expect(find.byIcon(Icons.timer_outlined), findsOneWidget);
      expect(find.text('Nenhum timer em andamento'), findsOneWidget);
    });

    testWidgets('sem dica mostra só a mensagem', (tester) async {
      await pumpEmptyState(tester);

      expect(find.byType(Text), findsOneWidget);
    });

    testWidgets('com dica mostra a mensagem e a dica', (tester) async {
      await pumpEmptyState(tester, hint: 'Toque em Novo timer para começar');

      expect(find.text('Toque em Novo timer para começar'), findsOneWidget);
      expect(find.byType(Text), findsNWidgets(2));
    });
  });
}
