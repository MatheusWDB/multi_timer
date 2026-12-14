import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multi_timer/presentation/providers/alarm_request_provider.dart';

void main() {
  late ProviderContainer container;

  setUp(() {
    container = ProviderContainer();
    addTearDown(container.dispose);
  });

  AlarmRequest notifier() => container.read(alarmRequestProvider.notifier);

  group('AlarmRequest', () {
    test('começa sem nenhum pedido', () {
      expect(container.read(alarmRequestProvider), isNull);
    });

    test('show guarda o id do timer', () {
      notifier().show(7);

      expect(container.read(alarmRequestProvider), 7);
    });

    test('um novo show substitui o anterior', () {
      notifier().show(7);
      notifier().show(9);

      expect(container.read(alarmRequestProvider), 9);
    });

    test('clear volta para nulo', () {
      notifier().show(7);

      notifier().clear();

      expect(container.read(alarmRequestProvider), isNull);
    });
  });
}
