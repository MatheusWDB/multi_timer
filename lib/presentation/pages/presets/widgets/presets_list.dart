import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multi_timer/core/utils/time_formatter.dart';
import 'package:multi_timer/domain/entities/preset.dart';
import 'package:multi_timer/presentation/providers/active_timers_provider.dart';
import 'package:multi_timer/presentation/providers/presets_provider.dart';
import 'package:multi_timer/presentation/sheets/preset_sheet.dart';
import 'package:multi_timer/presentation/utils/error_message.dart';
import 'package:multi_timer/presentation/widgets/async_list_body.dart';
import 'package:multi_timer/presentation/widgets/color_dot_tile.dart';
import 'package:multi_timer/presentation/widgets/empty_state.dart';

class PresetsList extends ConsumerWidget {
  const PresetsList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final presets = ref.watch(presetsProvider);

    return AsyncListBody<PresetEntity>(
      empty: EmptyState(
        message: "Nenhum preset ainda",
        hint: "Toque em Novo preset para criar o primeiro",
        icon: Icons.timer_outlined,
      ),
      builder: (data) => ReorderableListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
        itemCount: data.length,
        onReorderItem: (oldIndex, newIndex) =>
            _reorder(ref, data, oldIndex, newIndex),
        itemBuilder: (context, index) {
          final preset = data[index];

          return ColorDotTile(
            key: ValueKey(preset.id),
            color: preset.color,
            title: preset.name,
            subtitle: 'Toque para editar',
            trailingText: TimeFormatter.formatDuration(preset.durationSeconds),
            actionIcon: Icons.play_arrow,
            actionTooltip: 'Iniciar timer',
            onAction: () => _start(ref, context, preset),
            onTap: () => showPresetSheet(context, preset: preset),
          );
        },
      ),
      value: presets,
    );
  }

  Future<void> _start(
    WidgetRef ref,
    BuildContext context,
    PresetEntity preset,
  ) async {
    try {
      await ref
          .read(activeTimersProvider.notifier)
          .start(
            durationSeconds: preset.durationSeconds,
            color: preset.color,
            soundId: preset.soundId,
            name: preset.name,
            presetId: preset.id!,
          );

      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Timer iniciado')));
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(errorMessage(e))));
      }
    }
  }

  void _reorder(
    WidgetRef ref,
    List<PresetEntity> presets,
    int oldIndex,
    int newIndex,
  ) {
    final newList = List.of(presets);
    final item = newList.removeAt(oldIndex);
    newList.insert(newIndex, item);
    ref.read(presetsProvider.notifier).reorder(newList);
  }
}
