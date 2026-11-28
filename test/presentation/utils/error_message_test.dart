import 'package:flutter_test/flutter_test.dart';
import 'package:multi_timer/domain/exceptions/timer_exceptions.dart';
import 'package:multi_timer/presentation/utils/error_message.dart';

void main() {
  const fallback = 'Algo deu errado. Tente novamente.';

  group('errorMessage - exceções do domínio', () {
    test('InvalidDurationException devolve a própria mensagem', () {
      const error = InvalidDurationException('Duração inválida.');

      expect(errorMessage(error), 'Duração inválida.');
    });

    test('TooManyTimersException devolve a própria mensagem', () {
      const error = TooManyTimersException('Limite atingido.');

      expect(errorMessage(error), 'Limite atingido.');
    });

    test('TimerNotFoundException devolve a própria mensagem', () {
      const error = TimerNotFoundException('Timer não encontrado.');

      expect(errorMessage(error), 'Timer não encontrado.');
    });

    test('InvalidTimerStateException devolve a própria mensagem', () {
      const error = InvalidTimerStateException('Estado inválido.');

      expect(errorMessage(error), 'Estado inválido.');
    });
  });

  group('errorMessage - outros erros', () {
    test('Exception genérica devolve o texto padrão', () {
      expect(errorMessage(Exception('qualquer coisa')), fallback);
    });

    test('StateError devolve o texto padrão', () {
      expect(errorMessage(StateError('falha do banco')), fallback);
    });

    test('um objeto que não é erro também devolve o texto padrão', () {
      expect(errorMessage('texto solto'), fallback);
    });
  });
}
