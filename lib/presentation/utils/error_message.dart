import 'package:multi_timer/domain/exceptions/timer_exceptions.dart';

String errorMessage(Object error) {
  return switch (error) {
    InvalidDurationException e => e.message,
    TooManyTimersException e => e.message,
    TimerNotFoundException e => e.message,
    InvalidTimerStateException e => e.message,
    _ => 'Algo deu errado. Tente novamente.',
  };
}
