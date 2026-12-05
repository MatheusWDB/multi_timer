import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multi_timer/presentation/widgets/color_dot_tile.dart';

void main() {
  late int actionCalls;
  late int tapCalls;

  setUp(() {
    actionCalls = 0;
    tapCalls = 0;
  });

  Future<void> pumpTile(
    WidgetTester tester, {
    String title = 'Arroz',
    double? progress,
    bool withOnTap = true,
    double width = 400,
  }) {
    return tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: width,
              child: ColorDotTile(
                color: 0xFFE4572E,
                title: title,
                subtitle: 'de 20:00',
                trailingText: '12:41',
                actionIcon: Icons.pause,
                actionTooltip: 'Pausar timer',
                onAction: () => actionCalls++,
                onTap: withOnTap ? () => tapCalls++ : null,
                progress: progress,
              ),
            ),
          ),
        ),
      ),
    );
  }

  group('ColorDotTile - exibição', () {
    testWidgets('mostra título, subtítulo e texto da direita', (tester) async {
      await pumpTile(tester);

      expect(find.text('Arroz'), findsOneWidget);
      expect(find.text('de 20:00'), findsOneWidget);
      expect(find.text('12:41'), findsOneWidget);
    });

    testWidgets('mostra o botão de ação com ícone e tooltip', (tester) async {
      await pumpTile(tester);

      expect(find.byIcon(Icons.pause), findsOneWidget);
      expect(find.byTooltip('Pausar timer'), findsOneWidget);
    });

    testWidgets('nome muito longo não estoura a linha', (tester) async {
      await pumpTile(
        tester,
        title: 'Nome de timer muito grande ' * 5,
        width: 300,
      );

      expect(tester.takeException(), isNull);
    });
  });

  group('ColorDotTile - barra de progresso', () {
    testWidgets('sem progress não mostra a barra', (tester) async {
      await pumpTile(tester);

      expect(find.byType(LinearProgressIndicator), findsNothing);
    });

    testWidgets('com progress mostra a barra com o valor informado', (
      tester,
    ) async {
      await pumpTile(tester, progress: 0.5);

      final bar = tester.widget<LinearProgressIndicator>(
        find.byType(LinearProgressIndicator),
      );
      expect(bar.value, 0.5);
    });
  });

  group('ColorDotTile - toques', () {
    testWidgets('tocar no botão chama onAction e não chama onTap', (
      tester,
    ) async {
      await pumpTile(tester);

      await tester.tap(find.byIcon(Icons.pause));
      await tester.pump();

      expect(actionCalls, 1);
      expect(tapCalls, 0);
    });

    testWidgets('tocar no card chama onTap e não chama onAction', (
      tester,
    ) async {
      await pumpTile(tester);

      await tester.tap(find.text('Arroz'));
      await tester.pump();

      expect(tapCalls, 1);
      expect(actionCalls, 0);
    });

    testWidgets('sem onTap o card não reage ao toque', (tester) async {
      await pumpTile(tester, withOnTap: false);

      final cardInkWell = tester.widget<InkWell>(
        find.ancestor(of: find.text('Arroz'), matching: find.byType(InkWell)),
      );
      expect(cardInkWell.onTap, isNull);
    });
  });
}
