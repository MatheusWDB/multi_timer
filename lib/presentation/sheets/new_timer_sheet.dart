import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multi_timer/core/constants/app_colors.dart';
import 'package:multi_timer/core/constants/app_limits.dart';
import 'package:multi_timer/core/constants/app_sounds.dart';
import 'package:multi_timer/presentation/providers/active_timers_provider.dart';
import 'package:multi_timer/presentation/providers/settings_provider.dart';
import 'package:multi_timer/presentation/utils/error_message.dart';
import 'package:multi_timer/presentation/widgets/color_picker_row.dart';
import 'package:multi_timer/presentation/widgets/duration_input.dart';
import 'package:multi_timer/presentation/widgets/sound_tile.dart';

Future<void> showNewTimerSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => const NewTimerSheet(),
  );
}

class NewTimerSheet extends ConsumerStatefulWidget {
  const NewTimerSheet({super.key});

  @override
  ConsumerState<NewTimerSheet> createState() => _NewTimerSheetState();
}

class _NewTimerSheetState extends ConsumerState<NewTimerSheet> {
  final TextEditingController _nameController = TextEditingController();
  int _durationSeconds = 0;
  int _color = AppColors.timerColors.first;
  late String _soundId;
  String? _error;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _soundId =
        ref.read(settingsProvider).value?.defaultSoundId ?? AppSounds.defaultId;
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
            Text('Novo timer', style: Theme.of(context).textTheme.titleLarge),
            TextField(
              controller: _nameController,
              decoration: InputDecoration(labelText: 'Nome (opcional)'),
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
              child: Text('Iniciar'),
            ),
          ],
        ),
      ),
    );
  }

  bool get _isDurationValid =>
      _durationSeconds >= AppLimits.minDurationSeconds &&
      _durationSeconds <= AppLimits.maxDurationSeconds;

  bool get _canSubmit => _isDurationValid && !_saving;

  Future<void> _submit() async {
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref
          .read(activeTimersProvider.notifier)
          .start(
            durationSeconds: _durationSeconds,
            color: _color,
            soundId: _soundId,
            name: _nameController.text,
          );
      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = errorMessage(e));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _update(VoidCallback assign) => setState(assign);
}
