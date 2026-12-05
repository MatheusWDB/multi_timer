import 'package:material_ui/material_ui.dart';

class ColorDotTile extends StatelessWidget {
  final int color;
  final String title;
  final String subtitle;
  final String trailingText;
  final IconData actionIcon;
  final String actionTooltip;
  final VoidCallback onAction;
  final VoidCallback? onTap;
  final double? progress;

  const ColorDotTile({
    super.key,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.trailingText,
    required this.actionIcon,
    required this.actionTooltip,
    required this.onAction,
    this.onTap,
    this.progress,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      margin: EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            spacing: 8,
            children: [
              Row(
                spacing: 12,
                children: [
                  Container(
                    width: 16,
                    height: 16,
                    decoration: BoxDecoration(
                      color: Color(color),
                      shape: BoxShape.circle,
                    ),
                  ),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: Theme.of(context).textTheme.titleMedium,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),

                        Text(
                          subtitle,
                          style: Theme.of(context).textTheme.bodySmall!
                              .copyWith(
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSurfaceVariant,
                              ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    trailingText,
                    style: Theme.of(context).textTheme.titleLarge!.copyWith(
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),

                  IconButton.filledTonal(
                    icon: Icon(actionIcon),
                    tooltip: actionTooltip,
                    onPressed: onAction,
                  ),
                ],
              ),
              
              if (progress != null) ...[
                LinearProgressIndicator(
                  value: progress,
                  minHeight: 4,
                  color: Color(color),
                  backgroundColor: Color(color).withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(4),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
