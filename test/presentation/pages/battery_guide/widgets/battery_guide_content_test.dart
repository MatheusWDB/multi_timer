import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multi_timer/presentation/pages/battery_guide/widgets/battery_guide_content.dart';
import 'package:multi_timer/presentation/providers/dependency_providers.dart';

import '../../../../domain/fakes/fake_permission_service.dart';

void main() {
  const dialogTitle = 'Permissão necessária';

  late FakePermissionService permissions;

  setUp(() => permissions = FakePermissionService());

  Future<void> pumpContent(WidgetTester tester) async {
    // Tela alta, para a lista inteira ser construída sem rolar.
    tester.view.physicalSize = const Size(800, 3000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [permissionServiceProvider.overrideWithValue(permissions)],
        child: const MaterialApp(home: Scaffold(body: BatteryGuideContent())),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder row(String title) => find.widgetWithText(ListTile, title);

  Finder statusIcon(String title, IconData icon) {
    return find.descendant(of: row(title), matching: find.byIcon(icon));
  }

  Future<void> tapRow(WidgetTester tester, String title) async {
    await tester.tap(row(title));
    await tester.pumpAndSettle();
  }

  // Simula ir para segundo plano e voltar.
  Future<void> backgroundAndResume(WidgetTester tester) async {
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
  }

  group('BatteryGuideContent - exibição', () {
    testWidgets('mostra as quatro permissões e a seção do HyperOS', (
      tester,
    ) async {
      await pumpContent(tester);

      expect(find.text('Permissões'), findsOneWidget);
      expect(row('Notificações'), findsOneWidget);
      expect(row('Alarmes e lembretes'), findsOneWidget);
      expect(row('Bateria sem restrições'), findsOneWidget);
      expect(row('Alarme em tela cheia'), findsOneWidget);
      expect(find.text('Ajustes extras no HyperOS/MIUI'), findsOneWidget);
      expect(find.text('Início automático'), findsOneWidget);
      expect(find.text('Abrir ajustes do app'), findsOneWidget);
    });

    testWidgets('tudo concedido mostra só ícones de check', (tester) async {
      await pumpContent(tester);

      expect(find.byIcon(Icons.check_circle), findsNWidgets(3));
      expect(find.byIcon(Icons.warning_amber), findsNothing);
    });

    testWidgets('só a permissão negada mostra o aviso', (tester) async {
      permissions.exactAlarmsGranted = false;

      await pumpContent(tester);

      expect(statusIcon('Alarmes e lembretes', Icons.warning_amber), findsOne);
      expect(statusIcon('Notificações', Icons.check_circle), findsOneWidget);
      expect(
        statusIcon('Bateria sem restrições', Icons.check_circle),
        findsOneWidget,
      );
    });

    testWidgets('a linha de tela cheia não tem ícone de estado', (
      tester,
    ) async {
      await pumpContent(tester);

      expect(
        statusIcon('Alarme em tela cheia', Icons.check_circle),
        findsNothing,
      );
      expect(
        statusIcon('Alarme em tela cheia', Icons.warning_amber),
        findsNothing,
      );
    });
  });

  group('BatteryGuideContent - ações', () {
    testWidgets('tocar em "Alarmes e lembretes" pede a permissão', (
      tester,
    ) async {
      permissions.exactAlarmsGranted = false;
      await pumpContent(tester);

      await tapRow(tester, 'Alarmes e lembretes');

      expect(permissions.requestExactAlarmsCalls, 1);
    });

    testWidgets('tocar em "Bateria sem restrições" pede e atualiza o ícone', (
      tester,
    ) async {
      permissions.batteryUnrestrictedGranted = false;
      permissions.grantsOnRequest = true;
      await pumpContent(tester);
      expect(
        statusIcon('Bateria sem restrições', Icons.warning_amber),
        findsOneWidget,
      );

      await tapRow(tester, 'Bateria sem restrições');

      expect(permissions.requestBatteryUnrestrictedCalls, 1);
      expect(
        statusIcon('Bateria sem restrições', Icons.check_circle),
        findsOneWidget,
      );
    });

    testWidgets('tocar em "Alarme em tela cheia" pede a permissão', (
      tester,
    ) async {
      await pumpContent(tester);

      await tapRow(tester, 'Alarme em tela cheia');

      expect(permissions.requestFullScreenIntentCalls, 1);
    });

    testWidgets('"Abrir ajustes do app" abre os ajustes', (tester) async {
      await pumpContent(tester);

      await tester.tap(find.text('Abrir ajustes do app'));
      await tester.pumpAndSettle();

      expect(permissions.openSettingsCalls, 1);
    });

    testWidgets('a lista não some enquanto o status recarrega', (tester) async {
      await pumpContent(tester);

      await tester.tap(row('Alarmes e lembretes'));
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(row('Alarmes e lembretes'), findsOneWidget);

      await tester.pumpAndSettle();
    });
  });

  group('BatteryGuideContent - notificações negadas', () {
    testWidgets('pedir e continuar negada mostra o diálogo', (tester) async {
      permissions.notificationsGranted = false;
      await pumpContent(tester);

      await tapRow(tester, 'Notificações');

      expect(permissions.requestNotificationsCalls, 1);
      expect(find.text(dialogTitle), findsOneWidget);
    });

    testWidgets('"Abrir ajustes" do diálogo abre os ajustes e fecha', (
      tester,
    ) async {
      permissions.notificationsGranted = false;
      await pumpContent(tester);
      await tapRow(tester, 'Notificações');

      await tester.tap(find.text('Abrir ajustes'));
      await tester.pumpAndSettle();

      expect(permissions.openSettingsCalls, 1);
      expect(find.text(dialogTitle), findsNothing);
    });

    testWidgets('se o usuário aceitar, não mostra o diálogo', (tester) async {
      permissions.notificationsGranted = false;
      permissions.grantsOnRequest = true;
      await pumpContent(tester);

      await tapRow(tester, 'Notificações');

      expect(find.text(dialogTitle), findsNothing);
      expect(statusIcon('Notificações', Icons.check_circle), findsOneWidget);
    });
  });

  group('BatteryGuideContent - voltar do segundo plano', () {
    testWidgets('consulta de novo e atualiza os ícones', (tester) async {
      permissions.batteryUnrestrictedGranted = false;
      await pumpContent(tester);
      expect(permissions.checkStatusCalls, 1);
      expect(
        statusIcon('Bateria sem restrições', Icons.warning_amber),
        findsOneWidget,
      );

      // O usuário liberou nos ajustes do sistema e voltou ao app.
      permissions.batteryUnrestrictedGranted = true;
      await backgroundAndResume(tester);

      expect(permissions.checkStatusCalls, 2);
      expect(
        statusIcon('Bateria sem restrições', Icons.check_circle),
        findsOneWidget,
      );
    });
  });
}
