import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multi_timer/presentation/pages/battery_guide/battery_guide_page.dart';
import 'package:multi_timer/presentation/pages/battery_guide/widgets/battery_guide_content.dart';
import 'package:multi_timer/presentation/providers/dependency_providers.dart';

import '../../../domain/fakes/fake_permission_service.dart';

void main() {
  group('BatteryGuidePage', () {
    testWidgets('mostra o título e o conteúdo da orientação', (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            permissionServiceProvider.overrideWithValue(
              FakePermissionService(),
            ),
          ],
          child: const MaterialApp(home: BatteryGuidePage()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Alarmes e bateria'), findsOneWidget);
      expect(find.byType(BatteryGuideContent), findsOneWidget);
      expect(find.text('Permissões'), findsOneWidget);
    });
  });
}
