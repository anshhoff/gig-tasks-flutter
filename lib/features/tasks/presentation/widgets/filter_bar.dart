import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/task.dart';
import '../../domain/usecases/filter_tasks.dart';
import '../task_providers.dart';
import 'priority_chip.dart';

/// Status chips, a divider, then priority chips, each with a live count.
class FilterBar extends ConsumerWidget {
  const FilterBar({super.key});

  static const _statusLabels = {
    StatusFilter.all: 'All',
    StatusFilter.active: 'Active',
    StatusFilter.done: 'Done',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(taskFilterProvider);
    final counts = ref.watch(taskCountsProvider);
    final notifier = ref.read(taskFilterProvider.notifier);
    final statusCounts = {
      StatusFilter.all: counts.all,
      StatusFilter.active: counts.active,
      StatusFilter.done: counts.done,
    };

    return SizedBox(
      height: 48,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        children: [
          for (final status in StatusFilter.values) ...[
            FilterPill(
              key: ValueKey('filter-status-${status.name}'),
              selected: filter.status == status,
              label: _statusLabels[status]!,
              count: statusCounts[status],
              onTap: () => notifier.setStatus(status),
            ),
            const SizedBox(width: 8),
          ],
          Center(
            child: Container(
              width: 1,
              height: 20,
              margin: const EdgeInsets.only(right: 8),
              color: context.palette.hairline,
            ),
          ),
          for (final priority in TaskPriority.values.reversed) ...[
            FilterPill(
              key: ValueKey('filter-priority-${priority.name}'),
              selected: filter.priority == priority,
              leading: PriorityDot(priority),
              label: priority.label,
              count: counts.byPriority[priority],
              onTap: () => notifier.setPriority(
                filter.priority == priority ? null : priority,
              ),
            ),
            if (priority != TaskPriority.low) const SizedBox(width: 8),
          ],
        ],
      ),
    );
  }
}

/// The pill used by the home filters and the editor's due / priority
/// choices. Selected = ink fill with paper text (lime is kept for actions).
class FilterPill extends StatelessWidget {
  const FilterPill({
    super.key,
    required this.selected,
    required this.label,
    required this.onTap,
    this.leading,
    this.count,
  });

  final bool selected;
  final String label;
  final VoidCallback onTap;
  final Widget? leading;
  final int? count;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final fg = selected ? p.background : p.ink;
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 150);

    return Semantics(
      button: true,
      selected: selected,
      label: count == null ? label : '$label, $count',
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        // 40 px pill inside a 48 px tap target.
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: AnimatedContainer(
            duration: duration,
            curve: Curves.easeOutCubic,
            height: 40,
            constraints: const BoxConstraints(minWidth: 48),
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: ShapeDecoration(
              color: selected ? p.ink : p.surface,
              shape: StadiumBorder(
                side: BorderSide(color: selected ? p.ink : p.hairline),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (leading != null) ...[leading!, const SizedBox(width: 6)],
                Text(label, style: AppText.label(context).copyWith(color: fg)),
                if (count != null) ...[
                  const SizedBox(width: 6),
                  Text(
                    '$count',
                    style: AppText.meta(context)
                        .copyWith(color: fg.withValues(alpha: 0.72)),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
