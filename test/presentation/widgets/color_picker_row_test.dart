import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multi_timer/core/constants/app_colors.dart';
import 'package:multi_timer/presentation/widgets/color_picker_row.dart';

void main() {
  Future<void> pumpPicker(
    WidgetTester tester, {
    required int selected,
    required ValueChanged<int> onSelected,
  }) {
    return tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ColorPickerRow(selected: selected, onSelected: onSelected),
        ),
      ),
    );
  }

  group('ColorPickerRow - exibição', () {
    testWidgets('mostra uma bolinha para cada cor da paleta', (tester) async {
      await pumpPicker(
        tester,
        selected: AppColors.timerColors.first,
        onSelected: (_) {},
      );

      expect(find.byType(Ink), findsNWidgets(AppColors.timerColors.length));
    });

    testWidgets('só a cor selecionada mostra o check', (tester) async {
      await pumpPicker(
        tester,
        selected: AppColors.timerColors[2],
        onSelected: (_) {},
      );

      expect(find.byIcon(Icons.check), findsOneWidget);
    });

    testWidgets('cada cor tem o rótulo de acessibilidade "Cor N"', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();

      await pumpPicker(
        tester,
        selected: AppColors.timerColors.first,
        onSelected: (_) {},
      );

      for (var i = 1; i <= AppColors.timerColors.length; i++) {
        expect(find.bySemanticsLabel('Cor $i'), findsOneWidget);
      }
      
      handle.dispose();
    });
  });

  group('ColorPickerRow - seleção', () {
    testWidgets('tocar em uma cor chama onSelected com o valor dela', (
      tester,
    ) async {
      int? picked;
      await pumpPicker(
        tester,
        selected: AppColors.timerColors.first,
        onSelected: (color) => picked = color,
      );

      await tester.tap(find.byType(Ink).at(1));
      await tester.pump();

      expect(picked, AppColors.timerColors[1]);
    });

    testWidgets('tocar na cor já selecionada também notifica', (tester) async {
      int? picked;
      await pumpPicker(
        tester,
        selected: AppColors.timerColors.first,
        onSelected: (color) => picked = color,
      );

      await tester.tap(find.byType(Ink).first);
      await tester.pump();

      expect(picked, AppColors.timerColors.first);
    });
  });
}
