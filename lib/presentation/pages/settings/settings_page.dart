import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multi_timer/domain/entities/app_theme_mode.dart';
import 'package:multi_timer/domain/entities/settings_entity.dart';
import 'package:multi_timer/presentation/pages/battery_guide/battery_guide_page.dart';
import 'package:multi_timer/presentation/providers/app_version_provider.dart';
import 'package:multi_timer/presentation/providers/settings_provider.dart';
import 'package:multi_timer/presentation/widgets/sound_tile.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ajustes')),
      body: ref
          .watch(settingsProvider)
          .when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stackTrace) => const Center(
              child: Text('Não foi possível carregar os ajustes.'),
            ),
            data: (settings) {
              final historyRetentionDays = settings.historyRetentionDays;
              final List<int> retentionDaysOptions = [7, 30, 90, 365];

              if (!retentionDaysOptions.contains(historyRetentionDays)) {
                retentionDaysOptions.add(historyRetentionDays);
                retentionDaysOptions.sort();
              }

              final version = ref.watch(appVersionProvider).value;

              return ListView(
                children: [
                  SoundTile(
                    soundId: settings.defaultSoundId,
                    onChanged: (value) =>
                        _save(ref, settings.copyWith(defaultSoundId: value)),
                  ),
                  SwitchListTile(
                    title: const Text('Vibrar'),
                    value: settings.vibrate,
                    onChanged: (value) =>
                        _save(ref, settings.copyWith(vibrate: value)),
                  ),
                  SwitchListTile(
                    title: const Text('Manter tela ligada'),
                    subtitle: const Text(
                      'Só enquanto a tela de timers estiver aberta',
                    ),
                    value: settings.keepScreenOn,
                    onChanged: (value) =>
                        _save(ref, settings.copyWith(keepScreenOn: value)),
                  ),
                  ListTile(
                    title: const Text('Tema'),
                    subtitle: SegmentedButton<AppThemeMode>(
                      segments: const [
                        ButtonSegment(
                          value: AppThemeMode.system,
                          label: Text('Sistema'),
                        ),
                        ButtonSegment(
                          value: AppThemeMode.light,
                          label: Text('Claro'),
                        ),
                        ButtonSegment(
                          value: AppThemeMode.dark,
                          label: Text('Escuro'),
                        ),
                      ],
                      selected: {settings.themeMode},
                      onSelectionChanged: (newSelection) {
                        final newTheme = newSelection.first;
                        _save(ref, settings.copyWith(themeMode: newTheme));
                      },
                    ),
                  ),
                  ListTile(
                    title: const Text('Manter o histórico por (dias)'),
                    subtitle: DropdownMenu<int>(
                      initialSelection: historyRetentionDays,
                      dropdownMenuEntries: retentionDaysOptions
                          .map(
                            (days) =>
                                DropdownMenuEntry(value: days, label: '$days'),
                          )
                          .toList(),
                      onSelected: (value) => _save(
                        ref,
                        settings.copyWith(historyRetentionDays: value),
                      ),
                    ),
                  ),
                  ListTile(
                    title: Text("Alarmes e bateria"),
                    subtitle: Text(
                      "Garanta que o alarme toque com o app fechado",
                    ),
                    leading: Icon(Icons.battery_alert),
                    trailing: Icon(Icons.keyboard_arrow_right),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => BatteryGuidePage(),
                        ),
                      );
                    },
                  ),
                  if (version != null) ...[
                    Padding(
                      padding: EdgeInsetsGeometry.all(18),
                      child: Text(
                        'Versão $version',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodySmall!.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ],
              );
            },
          ),
    );
  }

  void _save(WidgetRef ref, SettingsEntity newSettings) {
    ref.read(settingsProvider.notifier).save(newSettings);
  }
}
