import 'package:flutter_test/flutter_test.dart';
import 'package:multi_timer/presentation/utils/relative_day_formatter.dart';

void main() {
  final now = DateTime(2026, 12, 8, 15, 30);

  group('formatRelativeDay - hoje', () {
    test('mesmo dia devolve "hoje" com a hora', () {
      expect(
        formatRelativeDay(DateTime(2026, 12, 8, 12, 30), now),
        'hoje, 12:30',
      );
    });

    test('hora e minuto sempre com dois dígitos', () {
      expect(
        formatRelativeDay(DateTime(2026, 12, 8, 0, 5), now),
        'hoje, 00:05',
      );
    });

    test('meia-noite exata de hoje ainda é hoje', () {
      expect(formatRelativeDay(DateTime(2026, 12, 8), now), 'hoje, 00:00');
    });
  });

  group('formatRelativeDay - ontem', () {
    test('dia anterior devolve "ontem" com a hora', () {
      expect(
        formatRelativeDay(DateTime(2026, 12, 7, 8, 12), now),
        'ontem, 08:12',
      );
    });

    test('23:59 do dia anterior ainda é ontem', () {
      expect(
        formatRelativeDay(DateTime(2026, 12, 7, 23, 59), now),
        'ontem, 23:59',
      );
    });

    test('funciona na virada de mês', () {
      final firstOfMonth = DateTime(2026, 3, 1, 10, 0);

      expect(
        formatRelativeDay(DateTime(2026, 2, 28, 20, 0), firstOfMonth),
        'ontem, 20:00',
      );
    });

    test('funciona na virada de ano', () {
      final newYear = DateTime(2027, 1, 1, 9, 0);

      expect(
        formatRelativeDay(DateTime(2026, 12, 31, 22, 45), newYear),
        'ontem, 22:45',
      );
    });
  });

  group('formatRelativeDay - dias anteriores', () {
    test('antes de ontem mostra dia e mês', () {
      expect(
        formatRelativeDay(DateTime(2026, 12, 6, 9, 5), now),
        '06/12, 09:05',
      );
    });

    test('dia e mês sempre com dois dígitos', () {
      expect(
        formatRelativeDay(DateTime(2026, 1, 5, 14, 0), now),
        '05/01, 14:00',
      );
    });

    test('de outro ano também mostra só dia e mês', () {
      expect(
        formatRelativeDay(DateTime(2025, 11, 28, 7, 30), now),
        '28/11, 07:30',
      );
    });
  });
}
