import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multi_timer/presentation/widgets/async_list_body.dart';

void main() {
  late int builderCalls;

  setUp(() => builderCalls = 0);

  Future<void> pumpBody(WidgetTester tester, AsyncValue<List<String>> value) {
    return tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AsyncListBody<String>(
            value: value,
            empty: const Text('Lista vazia'),
            builder: (items) {
              builderCalls++;
              return Column(children: items.map(Text.new).toList());
            },
          ),
        ),
      ),
    );
  }

  group('AsyncListBody', () {
    testWidgets('carregando mostra o indicador de progresso', (tester) async {
      await pumpBody(tester, const AsyncLoading<List<String>>());

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(builderCalls, 0);
    });

    testWidgets('erro mostra a mensagem de falha', (tester) async {
      await pumpBody(
        tester,
        AsyncError<List<String>>(Exception('falha'), StackTrace.empty),
      );

      expect(find.text('Não foi possível carregar os dados.'), findsOneWidget);
      expect(builderCalls, 0);
    });

    testWidgets('lista vazia mostra o widget de vazio sem chamar o builder', (
      tester,
    ) async {
      await pumpBody(tester, const AsyncData<List<String>>([]));

      expect(find.text('Lista vazia'), findsOneWidget);
      expect(builderCalls, 0);
    });

    testWidgets('lista com itens chama o builder e mostra os itens', (
      tester,
    ) async {
      await pumpBody(tester, const AsyncData<List<String>>(['A', 'B']));

      expect(find.text('A'), findsOneWidget);
      expect(find.text('B'), findsOneWidget);
      expect(find.text('Lista vazia'), findsNothing);
      expect(builderCalls, 1);
    });
  });
}
