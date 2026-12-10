import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multi_timer/domain/entities/timer_status.dart';
import 'package:multi_timer/presentation/providers/active_timers_provider.dart';
import 'package:multi_timer/presentation/providers/ticker_provider.dart';

class ExpiredTimersWatcher extends ConsumerStatefulWidget {
  final Widget child;

  const ExpiredTimersWatcher({super.key, required this.child});

  @override
  ConsumerState<ExpiredTimersWatcher> createState() =>
      _ExpiredTimersWatcherState();
}

class _ExpiredTimersWatcherState extends ConsumerState<ExpiredTimersWatcher> {
  final _finishing = <int>{};

  @override
  Widget build(BuildContext context) {
    ref.listen(tickerProvider, (previous, next) {
      if (next.value != null) _finishExpired(next.value!);
    });

    return widget.child;
  }

  void _finishExpired(DateTime now) {
    final timers = ref.read(activeTimersProvider).value ?? [];

    for (final timer in timers) {
      if (timer.status == TimerStatus.running &&
          timer.endsAt != null &&
          !timer.endsAt!.isAfter(now) &&
          !_finishing.contains(timer.id)) {
        _finish(timer.id!);
      }
    }
  }

  Future<void> _finish(int id) async {
    _finishing.add(id);

    try {
      await ref.read(activeTimersProvider.notifier).finish(id);
    } catch (_) {
      // Falhas no encerramento automático são ignoradas.
    } finally {
      _finishing.remove(id);
    }
  }
}
