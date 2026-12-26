import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multi_timer/core/constants/app_sounds.dart';
import 'package:multi_timer/domain/services/sound_previewer.dart';
import 'package:multi_timer/presentation/providers/dependency_providers.dart';
import 'package:multi_timer/presentation/providers/sound_catalog_provider.dart';

Future<String?> showSoundPickerSheet(
  BuildContext context, {
  required String selectedId,
}) {
  return showModalBottomSheet<String>(
    context: context,
    useSafeArea: true,
    builder: (sheetContext) => _SoundPickerList(selectedId: selectedId),
  );
}

class _SoundPickerList extends ConsumerStatefulWidget {
  final String selectedId;

  const _SoundPickerList({required this.selectedId});

  @override
  ConsumerState<_SoundPickerList> createState() => _SoundPickerListState();
}

class _SoundPickerListState extends ConsumerState<_SoundPickerList> {
  String? _playingId;
  StreamSubscription<void>? _completionSubscription;

  @override
  void initState() {
    super.initState();

    _completionSubscription = ref
        .read(soundPreviewerProvider)
        .onCompleted
        .listen((_) {
          if (!mounted) return;

          setState(() {
            _playingId = null;
          });
        });
  }

  @override
  void dispose() {
    _completionSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final previewer = ref.watch(soundPreviewerProvider);

    final soundsSystem = (ref.watch(soundCatalogProvider).value ?? [])
        .where((sound) => AppSounds.isSystem(sound.id))
        .toList();

    return ListView(
      shrinkWrap: true,
      children: [
        ...[
          AppSounds.defaultOption,
          ...AppSounds.all,
        ].map((sound) => _builderSoundTile(sound, previewer)),
        if (soundsSystem.isNotEmpty) ...[
          /** 
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              'Sons do sistema',
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
          */
          ...soundsSystem.map((sound) => _builderSoundTile(sound, previewer)),
        ],
      ],
    );
  }

  Widget _builderSoundTile(SoundOption sound, SoundPreviewer previewer) {
    final selected = AppSounds.resolve(widget.selectedId) == sound.id;
    final playing = _playingId == sound.id;

    return ListTile(
      title: Text(sound.label),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            onPressed: () async {
              if (playing) {
                setState(() => _playingId = null);
                await previewer.stop();
              } else {
                setState(() => _playingId = sound.id);
                await previewer.play(sound.id);
              }
            },
            icon: Icon(playing ? Icons.stop : Icons.play_arrow),
            tooltip: playing ? 'Parar' : 'Ouvir',
          ),
          if (selected) const Icon(Icons.check),
        ],
      ),
      onTap: () => Navigator.pop(context, sound.id),
    );
  }
}
