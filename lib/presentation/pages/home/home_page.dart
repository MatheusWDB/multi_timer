import 'package:material_ui/material_ui.dart';
import 'package:multi_timer/presentation/pages/home/widgets/home_timers_list.dart';
import 'package:multi_timer/presentation/sheets/new_timer_sheet.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Timers')),
      body: const HomeTimersList(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showNewTimerSheet(context),
        icon: const Icon(Icons.add),
        label: const Text('Novo timer'),
      ),
    );
  }
}
