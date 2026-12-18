import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multi_timer/core/constants/app_sounds.dart';
import 'package:multi_timer/presentation/providers/sound_catalog_provider.dart';
import 'package:multi_timer/presentation/sheets/sound_picker_sheet.dart';

class SoundTile extends ConsumerWidget {
  final String soundId;
  final ValueChanged<String> onChanged;

  const SoundTile({super.key, required this.soundId, required this.onChanged});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalog = ref.watch(soundCatalogProvider).value ?? [];

    return ListTile(
      title: Text('Som'),
      subtitle: Text(AppSounds.labelOf(soundId, extra: catalog)),
      leading: Icon(Icons.music_note),
      trailing: Icon(Icons.chevron_right),
      onTap: () async {
        final String? id = await showSoundPickerSheet(
          context,
          selectedId: soundId,
        );

        if (id != null) onChanged(id);
      },
    );
  }
}
