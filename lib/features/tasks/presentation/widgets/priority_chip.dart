import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/task.dart';

extension PriorityColors on AppPalette {
  /// The fill colour: rails and dots.
  Color priorityColor(TaskPriority p) => switch (p) {
    TaskPriority.high => high,
    TaskPriority.medium => medium,
    TaskPriority.low => low,
  };

  /// The readable text colour for the same priority.
  Color priorityText(TaskPriority p) => switch (p) {
    TaskPriority.high => highText,
    TaskPriority.medium => mediumText,
    TaskPriority.low => lowText,
  };
}

class PriorityDot extends StatelessWidget {
  const PriorityDot(this.priority, {super.key, this.size = 8});

  final TaskPriority priority;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: context.palette.priorityColor(priority),
      shape: BoxShape.circle,
    ),
  );
}

/// A dot plus the word: priority is never shown by colour alone.
class PriorityChip extends StatelessWidget {
  const PriorityChip(this.priority, {super.key});

  final TaskPriority priority;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      PriorityDot(priority),
      const SizedBox(width: 6),
      Text(
        priority.label,
        style: AppText.meta(context)
            .copyWith(color: context.palette.priorityText(priority)),
      ),
    ],
  );
}
