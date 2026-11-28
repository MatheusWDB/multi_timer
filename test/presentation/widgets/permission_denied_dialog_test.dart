import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multi_timer/presentation/widgets/permission_denied_dialog.dart';

void main() {
  late int openSettingsCalls;

  setUp(() => openSettingsCalls = 0);

  Future<void> openDialog(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showPermissionDeniedDialog(
                context,
                message: 'Libere as notificações para o alarme tocar.',
                onOpenSettings: () => openSettingsCalls++,
              ),
              child: const Text('Abrir'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Abrir'));
    await tester.pumpAndSettle();
  }

  group('showPermissionDeniedDialog - conteúdo', () {
    testWidgets('mostra título, mensagem e os dois botões', (tester) async {
      await openDialog(tester);

      expect(find.text('Permissão necessária'), findsOneWidget);
      expect(
        find.text('Libere as notificações para o alarme tocar.'),
        findsOneWidget,
      );
      expect(find.text('Agora não'), findsOneWidget);
      expect(find.text('Abrir ajustes'), findsOneWidget);
    });
  });

  group('showPermissionDeniedDialog - ações', () {
    testWidgets('"Abrir ajustes" chama o callback uma vez e fecha', (
      tester,
    ) async {
      await openDialog(tester);

      await tester.tap(find.text('Abrir ajustes'));
      await tester.pumpAndSettle();

      expect(openSettingsCalls, 1);
      expect(find.byType(AlertDialog), findsNothing);
    });

    testWidgets('"Agora não" fecha sem chamar o callback', (tester) async {
      await openDialog(tester);

      await tester.tap(find.text('Agora não'));
      await tester.pumpAndSettle();

      expect(openSettingsCalls, 0);
      expect(find.byType(AlertDialog), findsNothing);
    });
  });
}
