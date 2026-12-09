import 'package:material_ui/material_ui.dart';
import 'package:multi_timer/presentation/pages/presets/widgets/presets_list.dart';
import 'package:multi_timer/presentation/sheets/preset_sheet.dart';

class PresetsPage extends StatelessWidget {
  const PresetsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Presets')),
      body: const PresetsList(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showPresetSheet(context),
        label: const Text('Novo preset'),
        icon: const Icon(Icons.add),
      ),
    );
  }
}
