import 'package:material_ui/material_ui.dart';
import 'package:multi_timer/core/constants/app_colors.dart';

class ColorPickerRow extends StatelessWidget {
  final int selected;
  final ValueChanged<int> onSelected;

  const ColorPickerRow({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: AppColors.timerColors.indexed.map((entry) {
        final (index, color) = entry;
        return Semantics(
          label: 'Cor ${index + 1}',
          selected: color == selected,
          button: true,
          child: Material(
            type: MaterialType.transparency,
            child: Ink(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Color(color),
              ),
              child: InkWell(
                customBorder: CircleBorder(),
                onTap: () => onSelected(color),
                child: color == selected
                    ? Center(child: Icon(Icons.check, color: Colors.white))
                    : null,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
