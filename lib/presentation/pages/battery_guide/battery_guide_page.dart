import 'package:material_ui/material_ui.dart';
import 'package:multi_timer/presentation/pages/battery_guide/widgets/battery_guide_content.dart';

class BatteryGuidePage extends StatelessWidget {
  const BatteryGuidePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Alarmes e bateria")),
      body: BatteryGuideContent(),
    );
  }
}
