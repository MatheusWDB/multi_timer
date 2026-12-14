import 'package:material_ui/material_ui.dart';
import 'package:multi_timer/presentation/pages/alarm/widgets/alarm_ringing_content.dart';

class AlarmRingingPage extends StatelessWidget {
  final int timerId;

  const AlarmRingingPage({super.key, required this.timerId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(body: AlarmRingingContent(timerId: timerId));
  }
}
