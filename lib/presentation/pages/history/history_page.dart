import 'package:material_ui/material_ui.dart';
import 'package:multi_timer/presentation/pages/history/widgets/clear_history_button.dart';
import 'package:multi_timer/presentation/pages/history/widgets/history_list.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Histórico'),
        actions: const [ClearHistoryButton()],
      ),
      body: const HistoryList(),
    );
  }
}
