import 'package:material_ui/material_ui.dart';
import 'package:multi_timer/core/constants/app_sounds.dart';

Future<String?> showSoundPickerSheet(
  BuildContext context, {
  required String selectedId,
}) {
  return showModalBottomSheet<String>(
    context: context,
    useSafeArea: true,
    builder: (sheetContext) => ListView(
      shrinkWrap: true,
      children: [
        ...AppSounds.all.map(
          (sound) => ListTile(
            title: Text(sound.label),
            trailing: selectedId == sound.id ? Icon(Icons.check) : null,
            onTap: () => Navigator.pop(sheetContext, sound.id),
          ),
        ),
      ],
    ),
  );
}
