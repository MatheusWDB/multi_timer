import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multi_timer/domain/entities/timer.dart';
import 'package:multi_timer/presentation/providers/active_timers_provider.dart';
import 'package:multi_timer/presentation/providers/alarm_timer_provider.dart';
import 'package:multi_timer/presentation/providers/dependency_providers.dart';
import 'package:multi_timer/presentation/utils/error_message.dart';
import 'package:multi_timer/presentation/widgets/empty_state.dart';

class AlarmRingingContent extends ConsumerStatefulWidget {
  final int timerId;

  const AlarmRingingContent({required this.timerId, super.key});

  @override
  ConsumerState<AlarmRingingContent> createState() =>
      _AlarmRingingContentState();
}

class _AlarmRingingContentState extends ConsumerState<AlarmRingingContent> {
  @override
  Widget build(BuildContext context) {
    return ref
        .watch(alarmTimerProvider(widget.timerId))
        .when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) =>
              const Center(child: Text('Não foi possível carregar o timer.')),
          data: (data) {
            if (data == null) {
              return EmptyState(
                icon: Icons.alarm,
                message: 'Timer não encontrado',
              );
            }

            return PopScope(
              canPop: false,
              onPopInvokedWithResult: (didPop, _) {
                if (!didPop) _stop(data);
              },
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Column(
                    spacing: 8.0,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.alarm, color: Color(data.color), size: 72.0),
                      Text(
                        data.name,
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      Text('O tempo acabou'),
                      Row(
                        spacing: 8.0,
                        children: [
                          Expanded(
                            child: FilledButton(
                              style: FilledButton.styleFrom(
                                minimumSize: Size.fromHeight(56.0),
                              ),
                              onPressed: () => _stop(data),
                              child: Text('Parar'),
                            ),
                          ),
                          Expanded(
                            child: FilledButton.tonal(
                              style: FilledButton.styleFrom(
                                minimumSize: Size.fromHeight(56.0),
                              ),
                              onPressed: () => _run(
                                notificationId: data.notificationId,
                                action: () => ref
                                    .read(activeTimersProvider.notifier)
                                    .addMinute(data.id!),
                              ),
                              child: Text('+1 min'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
  }

  Future<void> _run({
    required int notificationId,
    required Future<void> Function() action,
  }) async {
    try {
      await ref.read(alarmSchedulerProvider).cancelAlarm(notificationId);

      await action();

      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(errorMessage(e))));
    }
  }

  Future<void> _stop(TimerEntity timer) {
    return _run(
      notificationId: timer.notificationId,
      action: () => ref.read(activeTimersProvider.notifier).finish(timer.id!),
    );
  }
}
