import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multi_timer/core/constants/app_colors.dart';
import 'package:multi_timer/core/constants/app_limits.dart';
import 'package:multi_timer/core/constants/app_sounds.dart';
import 'package:multi_timer/domain/entities/preset.dart';
import 'package:multi_timer/presentation/providers/presets_provider.dart';
import 'package:multi_timer/presentation/providers/settings_provider.dart';
import 'package:multi_timer/presentation/utils/error_message.dart';
import 'package:multi_timer/presentation/widgets/color_picker_row.dart';
import 'package:multi_timer/presentation/widgets/confirm_dialog.dart';
import 'package:multi_timer/presentation/widgets/duration_input.dart';
import 'package:multi_timer/presentation/widgets/sound_tile.dart';

Future<void> showPresetSheet(BuildContext context, {PresetEntity? preset}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => PresetSheet(preset: preset),
  );
}

class PresetSheet extends ConsumerStatefulWidget {
  final PresetEntity? preset;

  const PresetSheet({super.key, this.preset});

  @override
  ConsumerState<PresetSheet> createState() => _PresetSheetState();
}

class _PresetSheetState extends ConsumerState<PresetSheet> {
  final TextEditingController _nameController = TextEditingController();
  late int _durationSeconds;
  late int _color;
  late String _soundId;
  String? _error;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final preset = widget.preset;
    if (preset != null) {
      _nameController.text = preset.name;
      _durationSeconds = preset.durationSeconds;
      _color = preset.color;
      _soundId = preset.soundId;
    } else {
      _durationSeconds = 0;
      _color = AppColors.timerColors.first;
      _soundId =
          ref.read(settingsProvider).value?.defaultSoundId ??
          AppSounds.defaultId;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          16,
          16,
          16,
          16 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16,
          children: [
            Text(
              widget.preset != null ? 'Editar modelo' : 'Novo modelo',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            TextField(
              controller: _nameController,
              decoration: InputDecoration(labelText: 'Nome'),
              onChanged: (_) => _update(() {}),
            ),
            DurationInput(
              initialSeconds: _durationSeconds,
              onChanged: (value) => _update(() => _durationSeconds = value),
            ),
            ColorPickerRow(
              selected: _color,
              onSelected: (value) => _update(() => _color = value),
            ),
            SoundTile(
              soundId: _soundId,
              onChanged: (value) => _update(() => _soundId = value),
            ),
            if (_error != null)
              Text(
                _error!,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.error,
                ),
              ),
            FilledButton(
              onPressed: _canSubmit ? _submit : null,
              child: Text('Salvar'),
            ),
            if (_isEditing)
              TextButton(
                onPressed: _delete,
                style: TextButton.styleFrom(
                  foregroundColor: Theme.of(context).colorScheme.error,
                ),
                child: Text('Excluir modelo'),
              ),
          ],
        ),
      ),
    );
  }

  bool get _isEditing => widget.preset != null;

  bool get _isDurationValid =>
      _durationSeconds >= AppLimits.minDurationSeconds &&
      _durationSeconds <= AppLimits.maxDurationSeconds;

  bool get _canSubmit =>
      _isDurationValid && _nameController.text.trim().isNotEmpty && !_saving;

  Future<void> _submit() async {
    setState(() {
      _saving = true;
      _error = null;
    });

    try {
      final name = _nameController.text.trim();
      if (_isEditing) {
        final preset = widget.preset!;
        await ref
            .read(presetsProvider.notifier)
            .edit(
              preset.copyWith(
                name: name,
                durationSeconds: _durationSeconds,
                color: _color,
                soundId: _soundId,
              ),
            );
      } else {
        await ref
            .read(presetsProvider.notifier)
            .add(
              name: name,
              durationSeconds: _durationSeconds,
              color: _color,
              soundId: _soundId,
            );
      }
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = errorMessage(e);
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _saving = false;
        });
      }
    }
  }

  Future<void> _delete() async {
    final preset = widget.preset!;

    final confirmed = await showConfirmDialog(
      context,
      title: 'Excluir modelo',
      message: 'Tem certeza que deseja excluir o modelo "${preset.name}"?',
      confirmLabel: 'Excluir',
    );

    if (!confirmed || !mounted) return;

    try {
      await ref.read(presetsProvider.notifier).remove(preset.id!);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = errorMessage(e);
        });
      }
    }
  }

  void _update(VoidCallback assign) => setState(assign);
}
