import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/time/date_labels.dart';
import '../../domain/task.dart';
import '../task_actions.dart';
import '../task_editor_sheet.dart';
import 'priority_chip.dart';

/// "Due today", "Due tomorrow", "3 days late", or the date ("Fri 4 Dec").
String dueLabel(Task task, DateTime now) {
  final days = DateTime.utc(
    task.dueDate.year,
    task.dueDate.month,
    task.dueDate.day,
  ).difference(DateTime.utc(now.year, now.month, now.day)).inDays;
  if (days == 0) return 'Due today';
  if (days == 1) return 'Due tomorrow';
  if (days < 0 && !task.isCompleted) {
    return days == -1 ? '1 day late' : '${-days} days late';
  }
  return shortDate(task.dueDate);
}

bool _isLate(Task task, DateTime now) =>
    !task.isCompleted && task.dueDate.isBefore(Task.dateOnly(now));

Duration _motion(BuildContext context, int ms) =>
    MediaQuery.disableAnimationsOf(context)
    ? Duration.zero
    : Duration(milliseconds: ms);

/// Deletes with an Undo snackbar. Ids are created on the client, so undo is
/// simply saving the same task again.
void deleteWithUndo(BuildContext context, TaskActions actions, Task task) {
  final messenger = ScaffoldMessenger.of(context);
  HapticFeedback.lightImpact();
  actions.delete(task.id);
  messenger
    ..clearSnackBars()
    ..showSnackBar(
      SnackBar(
        content: Text('"${task.title}" deleted'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => actions.save(task),
        ),
      ),
    );
}

class TaskTile extends ConsumerWidget {
  const TaskTile({super.key, required this.task, required this.now});

  final Task task;
  final DateTime now;

  void _toggle(WidgetRef ref) {
    HapticFeedback.lightImpact();
    ref
        .read(taskActionsProvider)
        .setCompleted(task.id, completed: !task.isCompleted);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final late = _isLate(task, now);
    final title = AppText.bodyStrong(context);
    final metaColor = late ? p.highText : p.muted;

    return Slidable(
      key: ValueKey('task-tile-${task.id}'),
      groupTag: 'tasks',
      startActionPane: ActionPane(
        motion: const BehindMotion(),
        extentRatio: 0.24,
        children: [
          CustomSlidableAction(
            key: ValueKey('task-complete-${task.id}'),
            onPressed: (_) => _toggle(ref),
            backgroundColor: Colors.transparent,
            padding: const EdgeInsets.only(right: 12),
            child: _RoundAction(
              color: p.accent,
              icon: task.isCompleted ? Icons.undo_rounded : Icons.check_rounded,
              iconColor: p.onAccent,
              label: task.isCompleted
                  ? 'Mark ${task.title} not done'
                  : 'Mark ${task.title} complete',
            ),
          ),
        ],
      ),
      endActionPane: ActionPane(
        motion: const BehindMotion(),
        extentRatio: 0.24,
        children: [
          CustomSlidableAction(
            key: ValueKey('task-delete-${task.id}'),
            onPressed: (_) =>
                deleteWithUndo(context, ref.read(taskActionsProvider), task),
            backgroundColor: Colors.transparent,
            padding: const EdgeInsets.only(left: 12),
            child: _RoundAction(
              color: p.high,
              icon: Icons.delete_outline_rounded,
              iconColor: p.surface,
              label: 'Delete ${task.title}',
            ),
          ),
        ],
      ),
      // Done = paper background, faded rail, struck-through muted title and
      // the lime check. No whole-card opacity: it would push the text below
      // 4.5:1 contrast.
      child: Material(
        color: task.isCompleted ? p.background : p.surface,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: p.hairline),
        ),
        child: InkWell(
          onTap: () => TaskEditorSheet.show(context, task: task),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AnimatedContainer(
                  duration: _motion(context, 200),
                  width: 4,
                  color: p
                      .priorityColor(task.priority)
                      .withValues(alpha: task.isCompleted ? 0.35 : 1),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        AnimatedDefaultTextStyle(
                          duration: _motion(context, 200),
                          curve: Curves.easeOutCubic,
                          style: task.isCompleted
                              ? title.copyWith(
                                  color: p.muted,
                                  decoration: TextDecoration.lineThrough,
                                  decorationColor: p.muted,
                                )
                              : title,
                          child: Text(
                            task.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (task.description.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            task.description,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.meta(context),
                          ),
                        ],
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 12,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  late
                                      ? Icons.schedule_rounded
                                      : Icons.event_rounded,
                                  size: 14,
                                  color: metaColor,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  dueLabel(task, now),
                                  style: AppText.meta(context)
                                      .copyWith(color: metaColor),
                                ),
                              ],
                            ),
                            PriorityChip(task.priority),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                _CheckButton(task: task, onTap: () => _toggle(ref)),
                const SizedBox(width: 6),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CheckButton extends StatelessWidget {
  const _CheckButton({required this.task, required this.onTap});

  final Task task;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final done = task.isCompleted;
    return Semantics(
      button: true,
      checked: done,
      label: done
          ? 'Mark ${task.title} not done'
          : 'Mark ${task.title} complete',
      excludeSemantics: true,
      child: InkResponse(
        key: ValueKey('task-check-${task.id}'),
        onTap: onTap,
        radius: 24,
        child: SizedBox.square(
          dimension: 48,
          child: Center(
            child: AnimatedContainer(
              duration: _motion(context, 200),
              curve: Curves.easeOutCubic,
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: done ? p.accent : Colors.transparent,
                border: Border.all(color: done ? p.accent : p.ink, width: 2),
              ),
              child: AnimatedSwitcher(
                duration: _motion(context, 150),
                transitionBuilder: (child, animation) =>
                    ScaleTransition(scale: animation, child: child),
                child: done
                    ? Icon(
                        Icons.check_rounded,
                        key: const ValueKey('done'),
                        size: 20,
                        color: p.onAccent,
                      )
                    : const SizedBox.shrink(key: ValueKey('open')),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RoundAction extends StatelessWidget {
  const _RoundAction({
    required this.color,
    required this.icon,
    required this.iconColor,
    required this.label,
  });

  final Color color;
  final IconData icon;
  final Color iconColor;
  final String label;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    excludeSemantics: true,
    child: Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      child: Icon(icon, color: iconColor),
    ),
  );
}
