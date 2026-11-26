import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/error/app_failure.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/time/clock.dart';
import '../domain/task.dart';
import '../domain/usecases/group_tasks_by_due.dart';
import 'sample_tasks.dart';
import 'task_actions.dart';
import 'task_editor_sheet.dart';
import 'task_providers.dart';
import 'widgets/empty_state.dart';
import 'widgets/filter_bar.dart';
import 'widgets/task_tile.dart';
import 'widgets/today_header.dart';

/// The "today board": headline, filters and the sectioned task list.
class TaskListScreen extends ConsumerStatefulWidget {
  const TaskListScreen({super.key});

  @override
  ConsumerState<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends ConsumerState<TaskListScreen> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final noTasksYet =
        ref.watch(tasksStreamProvider).asData?.value.isEmpty ?? false;

    // Keep the search box in step when filters are cleared elsewhere.
    ref.listen(taskFilterProvider, (_, filter) {
      if (filter.query.isEmpty && _search.text.isNotEmpty) _search.clear();
    });
    // Writes are not awaited; a rejected one surfaces here.
    ref.listen<AppFailure?>(taskWriteErrorProvider, (_, failure) {
      if (failure == null) return;
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(SnackBar(content: Text(failure.message)));
      ref.read(taskWriteErrorProvider.notifier).clear();
    });

    return Scaffold(
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: FloatingActionButton.extended(
        key: const ValueKey('add-task-fab'),
        onPressed: () => TaskEditorSheet.show(context),
        backgroundColor: p.accent,
        foregroundColor: p.onAccent,
        elevation: 3,
        highlightElevation: 5,
        shape: const StadiumBorder(),
        icon: const Icon(Icons.add_rounded),
        label: Text('New task', style: AppText.button()),
      ),
      body: SafeArea(
        bottom: false,
        child: SlidableAutoCloseBehavior(
          child: CustomScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            slivers: [
              SliverToBoxAdapter(
                child: TodayHeader(search: _search, showSearch: !noTasksYet),
              ),
              // Nothing to filter yet: no dead controls.
              if (!noTasksYet) ...[
                const SliverToBoxAdapter(child: FilterBar()),
                const SliverToBoxAdapter(child: SizedBox(height: 8)),
              ],
              ..._content(context),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _content(BuildContext context) {
    final grouped = ref.watch(groupedTasksProvider);
    return grouped.when(
      skipLoadingOnReload: true,
      loading: () => [const _Skeletons()],
      error: (error, _) => [
        SliverFillRemaining(
          hasScrollBody: false,
          child: EmptyState(
            icon: Icons.cloud_off_rounded,
            title: "Couldn't load your tasks",
            message: error is AppFailure
                ? error.message
                : const UnknownFailure().message,
            actions: [
              FilledButton.tonal(
                onPressed: () => ref.invalidate(tasksStreamProvider),
                child: const Text('Try again'),
              ),
            ],
          ),
        ),
      ],
      data: (groups) {
        if (groups.isEmpty) return [_empty(context)];
        final now = ref.watch(clockProvider)();
        return [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 120),
            sliver: SliverList.list(
              children: [
                for (final entry in groups.entries) ...[
                  _SectionHeader(section: entry.key, tasks: entry.value),
                  for (final task in entry.value) ...[
                    TaskTile(task: task, now: now),
                    const SizedBox(height: 12),
                  ],
                ],
              ],
            ),
          ),
        ];
      },
    );
  }

  Widget _empty(BuildContext context) {
    final hasAnyTasks = ref.watch(taskCountsProvider).all > 0;
    final Widget child;
    if (hasAnyTasks) {
      child = EmptyState(
        icon: Icons.filter_alt_off_outlined,
        title: 'No tasks match your filters',
        message: 'Try another filter, or clear them to see everything.',
        actions: [
          TextButton(
            key: const ValueKey('filter-clear'),
            onPressed: () {
              _search.clear();
              ref.read(taskFilterProvider.notifier).clear();
            },
            child: const Text('Clear filters'),
          ),
        ],
      );
    } else {
      child = EmptyState(
        key: const ValueKey('empty-state'),
        icon: Icons.inbox_outlined,
        title: 'Nothing on your plate',
        // The "New task" pill below is the add action, so it is not repeated
        // here (on small phones a second button would sit under the pill).
        message:
            'Tap New task to add your first one, or load a few samples '
            'to look around.',
        actions: [
          OutlinedButton.icon(
            key: const ValueKey('add-samples'),
            onPressed: _loadSamples,
            icon: const Icon(Icons.auto_awesome_outlined, size: 20),
            label: const Text('Load sample tasks'),
          ),
        ],
      );
    }
    return SliverFillRemaining(hasScrollBody: false, child: child);
  }

  void _loadSamples() {
    final actions = ref.read(taskActionsProvider);
    final now = ref.read(clockProvider)();
    for (final task in sampleTasks(now, actions.newId)) {
      actions.save(task);
    }
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.section, required this.tasks});

  final DueSection section;
  final List<Task> tasks;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final overdue =
        section == DueSection.earlier && tasks.any((t) => !t.isCompleted);
    final style = AppText.section(context)
        .copyWith(color: overdue ? p.highText : p.muted);
    return Padding(
      padding: const EdgeInsets.fromLTRB(2, 12, 2, 10),
      child: Semantics(
        header: true,
        child: Row(
          children: [
            Expanded(
              child: Text(overdue ? 'Overdue' : section.label, style: style),
            ),
            Text('${tasks.length}', style: style),
          ],
        ),
      ),
    );
  }
}

class _Skeletons extends StatelessWidget {
  const _Skeletons();

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(20, 34, 20, 0),
      sliver: SliverList.list(
        children: [
          for (var i = 0; i < 3; i++)
            Container(
              height: 76,
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: p.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: p.hairline),
              ),
            ),
        ],
      ),
    );
  }
}
