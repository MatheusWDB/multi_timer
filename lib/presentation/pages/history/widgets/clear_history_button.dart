import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multi_timer/presentation/providers/history_provider.dart';
import 'package:multi_timer/presentation/widgets/confirm_dialog.dart';

class ClearHistoryButton extends ConsumerWidget {
  const ClearHistoryButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = ref.watch(historyProvider);

    return TextButton(
      onPressed: history.value?.isNotEmpty ?? false
          ? () async {
              final confirm = await showConfirmDialog(
                context,
                title: 'Limpar histórico',
                message: 'Tem certeza que deseja limpar o histórico?',
                confirmLabel: 'Limpar',
              );
              if (!confirm) return;
              await ref.read(historyProvider.notifier).clear();
            }
          : null,
      child: const Text('Limpar'),
    );
  }
}
