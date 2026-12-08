import 'package:material_ui/material_ui.dart';
import 'package:multi_timer/domain/entities/timer.dart';

enum TimerAction { addMinute, restart, stop, delete }

Future<TimerAction?> showTimerActionsSheet(
  BuildContext context, {
  required TimerEntity timer,
}) {
  return showModalBottomSheet<TimerAction>(
    context: context,
    useSafeArea: true,
    builder: (sheetContext) {
      return ListView(
        shrinkWrap: true,
        children: [
          ListTile(
            leading: CircleAvatar(backgroundColor: Color(timer.color)),
            title: Text(timer.name),
          ),
          ListTile(
            leading: const Icon(Icons.add),
            title: const Text('Adicionar 1 minuto'),
            onTap: () => Navigator.pop(sheetContext, TimerAction.addMinute),
          ),
          ListTile(
            leading: const Icon(Icons.replay),
            title: const Text('Reiniciar'),
            onTap: () => Navigator.pop(sheetContext, TimerAction.restart),
          ),
          ListTile(
            leading: const Icon(Icons.stop_circle_outlined),
            title: const Text('Parar'),
            onTap: () => Navigator.pop(sheetContext, TimerAction.stop),
          ),
          ListTile(
            leading: Icon(
              Icons.delete_outline,
              color: Theme.of(sheetContext).colorScheme.error,
            ),
            title: Text(
              'Excluir',
              style: TextStyle(color: Theme.of(sheetContext).colorScheme.error),
            ),
            onTap: () => Navigator.pop(sheetContext, TimerAction.delete),
          ),
        ],
      );
    },
  );
}
