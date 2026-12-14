import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multi_timer/presentation/providers/dependency_providers.dart';
import 'package:multi_timer/presentation/providers/permissions_status_provider.dart';

import '../../domain/fakes/fake_permission_service.dart';

void main() {
  late FakePermissionService permissions;
  late ProviderContainer container;

  setUp(() {
    permissions = FakePermissionService();
    container = ProviderContainer(
      overrides: [permissionServiceProvider.overrideWithValue(permissions)],
    );
    addTearDown(container.dispose);
  });

  group('permissionsStatusProvider', () {
    test('devolve o estado atual das três permissões', () async {
      permissions.exactAlarmsGranted = false;

      final status = await container.read(permissionsStatusProvider.future);

      expect(status.notifications, isTrue);
      expect(status.exactAlarms, isFalse);
      expect(status.batteryUnrestricted, isTrue);
    });

    test('invalidar consulta de novo e traz o valor atualizado', () async {
      permissions.batteryUnrestrictedGranted = false;
      container.listen(permissionsStatusProvider, (previous, next) {});
      final before = await container.read(permissionsStatusProvider.future);
      expect(before.batteryUnrestricted, isFalse);

      permissions.batteryUnrestrictedGranted = true;
      container.invalidate(permissionsStatusProvider);
      final after = await container.read(permissionsStatusProvider.future);

      expect(after.batteryUnrestricted, isTrue);
      expect(permissions.checkStatusCalls, 2);
    });
  });
}
