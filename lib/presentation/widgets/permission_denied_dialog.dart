import 'package:material_ui/material_ui.dart';

Future<void> showPermissionDeniedDialog(
  BuildContext context, {
  required String message,
  required VoidCallback onOpenSettings,
}) async {
  await showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text('Permissão necessária'),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: Text('Agora não'),
        ),
        FilledButton(
          onPressed: () {
            onOpenSettings();
            Navigator.pop(dialogContext);
          },
          child: Text('Abrir ajustes'),
        ),
      ],
    ),
  );
}
