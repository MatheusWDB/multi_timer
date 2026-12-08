import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multi_timer/core/utils/remaining_time.dart';
import 'package:multi_timer/core/utils/time_formatter.dart';
import 'package:multi_timer/domain/entities/timer.dart';
import 'package:multi_timer/domain/entities/timer_status.dart';
import 'package:multi_timer/domain/services/screen_wakelock.dart';
import 'package:multi_timer/presentation/providers/active_timers_provider.dart';
import 'package:multi_timer/presentation/providers/dependency_providers.dart';
import 'package:multi_timer/presentation/providers/settings_provider.dart';
import 'package:multi_timer/presentation/providers/ticker_provider.dart';
import 'package:multi_timer/presentation/sheets/timer_actions_sheet.dart';
import 'package:multi_timer/presentation/utils/error_message.dart';
import 'package:multi_timer/presentation/widgets/async_list_body.dart';
import 'package:multi_timer/presentation/widgets/color_dot_tile.dart';
import 'package:multi_timer/presentation/widgets/confirm_dialog.dart';
import 'package:multi_timer/presentation/widgets/empty_state.dart';

class HomeTimersList extends ConsumerStatefulWidget {
  const HomeTimersList({super.key});

  @override
  ConsumerState<HomeTimersList> createState() => _HomeTimersListState();
}

class _HomeTimersListState extends ConsumerState<HomeTimersList> {
  final _finishing = <int>{};
  late final ScreenWakelock _screenWakelock;

  @override
  void initState() {
    super.initState();

    _screenWakelock = ref.read(screenWakelockProvider);
    _applyWakelock(ref.read(settingsProvider).value?.keepScreenOn ?? false);
  }

  @override
  void dispose() {
    _screenWakelock.disable();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(settingsProvider, (previous, next) {
      if (next.value != null) _applyWakelock(next.value!.keepScreenOn);
    });

    ref.listen(tickerProvider, (previous, next) {
      if (next.value != null) _finishExpired(next.value!);
    });

    ref.watch(tickerProvider);

    final timers = ref.watch(activeTimersProvider);
    final now = ref.read(clockProvider)();
    final formatDuration = TimeFormatter.formatDuration;

    return AsyncListBody<TimerEntity>(
      empty: EmptyState(
        message: "Nenhum timer em andamento",
        hint: "Toque em Novo timer para começar",
        icon: Icons.timer_outlined,
      ),
      builder: (data) => ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
        itemCount: data.length,
        itemBuilder: (context, index) {
          final timer = data[index];
          final remaining = remainingSeconds(timer, now);
          final progress = (remaining / timer.durationSeconds).clamp(0.0, 1.0);

          return ColorDotTile(
            color: timer.color,
            title: timer.name,
            subtitle: timer.status == TimerStatus.running
                ? 'de ${formatDuration(timer.durationSeconds)}'
                : 'Pausado · de ${formatDuration(timer.durationSeconds)}',
            trailingText: formatDuration(remaining),
            progress: progress,
            actionIcon: timer.status == TimerStatus.running
                ? Icons.pause
                : Icons.play_arrow,
            actionTooltip: timer.status == TimerStatus.running
                ? 'Pausar timer'
                : 'Retomar timer',
            onAction: () => _onPauseResume(timer),
            onTap: () => _openActions(timer),
          );
        },
      ),
      value: timers,
    );
  }

  void _applyWakelock(bool value) =>
      value ? _screenWakelock.enable() : _screenWakelock.disable();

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

  Future<void> _run(Future<void> Function() action) async {
    try {
      await action();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(errorMessage(e))));
    }
  }

  void _onPauseResume(TimerEntity timer) {
    _run(() {
      return timer.status == TimerStatus.running
          ? ref.read(activeTimersProvider.notifier).pause(timer.id!)
          : ref.read(activeTimersProvider.notifier).resume(timer.id!);
    });
  }

  Future<void> _openActions(TimerEntity timer) async {
    final action = await showTimerActionsSheet(context, timer: timer);
    if (!mounted || action == null) return;

    switch (action) {
      case TimerAction.addMinute:
        _run(
          () => ref.read(activeTimersProvider.notifier).addMinute(timer.id!),
        );
      case TimerAction.restart:
        _run(() => ref.read(activeTimersProvider.notifier).restart(timer.id!));
      case TimerAction.stop:
        _run(() => ref.read(activeTimersProvider.notifier).stop(timer.id!));
      case TimerAction.delete:
        final confirm = await showConfirmDialog(
          context,
          title: 'Excluir timer',
          message: 'Tem certeza que deseja excluir o timer "${timer.name}"?',
          confirmLabel: 'Excluir',
        );
        if (!mounted || !confirm) return;
        _run(() => ref.read(activeTimersProvider.notifier).remove(timer.id!));
    }
  }
}
