import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multi_timer/core/utils/time_formatter.dart';
import 'package:multi_timer/domain/entities/timer.dart';
import 'package:multi_timer/domain/entities/timer_status.dart';
import 'package:multi_timer/presentation/providers/active_timers_provider.dart';
import 'package:multi_timer/presentation/providers/dependency_providers.dart';
import 'package:multi_timer/presentation/providers/history_provider.dart';
import 'package:multi_timer/presentation/utils/error_message.dart';
import 'package:multi_timer/presentation/utils/relative_day_formatter.dart';
import 'package:multi_timer/presentation/widgets/async_list_body.dart';
import 'package:multi_timer/presentation/widgets/color_dot_tile.dart';
import 'package:multi_timer/presentation/widgets/empty_state.dart';

class HistoryList extends ConsumerWidget {
  const HistoryList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = ref.watch(historyProvider);
    final now = ref.watch(clockProvider)();

    return AsyncListBody<TimerEntity>(
      empty: EmptyState(
        message: 'Nenhum timer no histórico',
        icon: Icons.history,
      ),
      builder: (data) => ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        itemCount: data.length,
        itemBuilder: (context, index) {
          final timer = data[index];

          return ColorDotTile(
            color: timer.color,
            title: timer.name,
            subtitle: timer.status == TimerStatus.finished
                ? 'Concluído ${formatRelativeDay(timer.finishedAt!, now)}'
                : 'Parado ${formatRelativeDay(timer.finishedAt!, now)}',
            trailingText: TimeFormatter.formatDuration(timer.durationSeconds),
            actionIcon: Icons.replay,
            actionTooltip: 'Repetir timer',
            onAction: () => _repeat(ref, context, timer),
            onTap: null,
          );
        },
      ),
      value: history,
    );
  }

  Future<void> _repeat(
    WidgetRef ref,
    BuildContext context,
    TimerEntity timer,
  ) async {
    try {
      await ref
          .read(activeTimersProvider.notifier)
          .start(
            durationSeconds: timer.durationSeconds,
            color: timer.color,
            soundId: timer.soundId,
            name: timer.name,
            presetId: timer.presetId,
          );

      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Timer iniciado')));
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(errorMessage(e))));
      }
    }
  }
}
