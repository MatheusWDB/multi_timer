import 'package:material_ui/material_ui.dart';
import 'package:multi_timer/core/constants/app_limits.dart';
import 'package:multi_timer/core/utils/time_formatter.dart';

class DurationInput extends StatefulWidget {
  final int initialSeconds;
  final ValueChanged<int> onChanged;

  const DurationInput({
    super.key,
    required this.initialSeconds,
    required this.onChanged,
  });

  @override
  State<DurationInput> createState() => _DurationInputState();
}

class _DurationInputState extends State<DurationInput> {
  late final FixedExtentScrollController _hoursController;
  late final FixedExtentScrollController _minutesController;
  late final FixedExtentScrollController _secondsController;
  late int _hours;
  late int _minutes;
  late int _seconds;

  @override
  void initState() {
    super.initState();
    _hours = widget.initialSeconds ~/ 3600;
    _minutes = (widget.initialSeconds % 3600) ~/ 60;
    _seconds = widget.initialSeconds % 60;
    _hoursController = FixedExtentScrollController(initialItem: _hours);
    _minutesController = FixedExtentScrollController(initialItem: _minutes);
    _secondsController = FixedExtentScrollController(initialItem: _seconds);
  }

  @override
  void dispose() {
    _hoursController.dispose();
    _minutesController.dispose();
    _secondsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final total = TimeFormatter.toTotalSeconds(
      hours: _hours,
      minutes: _minutes,
      seconds: _seconds,
    );

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Row(
          spacing: 8,
          children: [
            _wheel(
              'h',
              'Horas',
              _hours.toString(),
              100,
              _hoursController,
              (value) => _update(() => _hours = value),
            ),
            _wheel(
              'min',
              'Minutos',
              _minutes.toString(),
              60,
              _minutesController,
              (value) => _update(() => _minutes = value),
            ),
            _wheel(
              's',
              'Segundos',
              _seconds.toString(),
              60,
              _secondsController,
              (value) => _update(() => _seconds = value),
            ),
          ],
        ),

        if (total < AppLimits.minDurationSeconds)
          Text(
            'Informe pelo menos 1 segundo',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.error,
            ),
          ),
      ],
    );
  }

  Widget _wheel(
    String label,
    String labelSemantics,
    String valueSemantics,
    int itemCount,
    FixedExtentScrollController controller,
    ValueChanged<int> onChanged,
  ) {
    final itemExtent = MediaQuery.textScalerOf(context).scale(48);

    return Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 4,
        children: [
          Text(label, style: Theme.of(context).textTheme.labelMedium),
          Semantics(
            label: labelSemantics,
            value: valueSemantics,
            child: SizedBox(
              height: itemExtent * 3,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    height: itemExtent,
                    margin: EdgeInsets.symmetric(horizontal: 20),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      color: Theme.of(
                        context,
                      ).colorScheme.surfaceContainerHighest,
                    ),
                  ),
                  ExcludeSemantics(
                    child: ListWheelScrollView.useDelegate(
                      controller: controller,
                      itemExtent: itemExtent,
                      physics: const FixedExtentScrollPhysics(),
                      overAndUnderCenterOpacity: 0.4,
                      onSelectedItemChanged: (index) {
                        onChanged(index % itemCount);
                      },
                      childDelegate: ListWheelChildLoopingListDelegate(
                        children: List.generate(itemCount, (index) {
                          return Center(
                            child: Text(
                              index.toString().padLeft(2, '0'),
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                          );
                        }),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _notify() {
    final total = TimeFormatter.toTotalSeconds(
      hours: _hours,
      minutes: _minutes,
      seconds: _seconds,
    );
    widget.onChanged(total);
  }

  void _update(VoidCallback assign) {
    setState(assign);
    _notify();
  }
}
