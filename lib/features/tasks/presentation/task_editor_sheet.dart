import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/time/clock.dart';
import '../../../core/time/date_labels.dart';
import '../domain/task.dart';
import 'task_actions.dart';
import 'widgets/filter_bar.dart';
import 'widgets/priority_chip.dart';
import 'widgets/task_tile.dart';

/// Create (task == null) or edit a task in a bottom sheet. Three-tap capture:
/// New task, type the title, Add. Due date defaults to today.
class TaskEditorSheet extends ConsumerStatefulWidget {
  const TaskEditorSheet({super.key, this.task});

  final Task? task;

  static Future<void> show(BuildContext context, {Task? task}) =>
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        showDragHandle: true,
        builder: (sheetContext) => Padding(
          // Lifts the sheet above the keyboard.
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
          ),
          child: TaskEditorSheet(task: task),
        ),
      );

  @override
  ConsumerState<TaskEditorSheet> createState() => _TaskEditorSheetState();
}

class _TaskEditorSheetState extends ConsumerState<TaskEditorSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _description;
  late DateTime _due;
  late TaskPriority _priority;
  late bool _completed;
  late final DateTime _today;

  bool get _isEdit => widget.task != null;

  @override
  void initState() {
    super.initState();
    final task = widget.task;
    _today = Task.dateOnly(ref.read(clockProvider)());
    _title = TextEditingController(text: task?.title ?? '');
    _description = TextEditingController(text: task?.description ?? '');
    _due = task?.dueDate ?? _today;
    _priority = task?.priority ?? TaskPriority.medium;
    _completed = task?.isCompleted ?? false;
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  DateTime get _tomorrow => DateTime(_today.year, _today.month, _today.day + 1);

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      initialDate: _due,
    );
    // Past dates are allowed: a worker may log something already late.
    if (picked != null) setState(() => _due = Task.dateOnly(picked));
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final actions = ref.read(taskActionsProvider);
    actions.save(
      Task(
        id: widget.task?.id ?? actions.newId(),
        title: _title.text.trim(),
        description: _description.text.trim(),
        dueDate: _due,
        priority: _priority,
        isCompleted: _completed,
      ),
    );
    // Not awaited: works offline, the list updates from the local cache.
    Navigator.of(context).maybePop();
  }

  void _delete() {
    deleteWithUndo(context, ref.read(taskActionsProvider), widget.task!);
    Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(taskActionsProvider); // keeps the signed-in user loaded
    final p = context.palette;
    final isToday = _due == _today;
    final isTomorrow = _due == _tomorrow;
    final isOther = !isToday && !isTomorrow;
    const borderless = InputDecoration(
      border: InputBorder.none,
      enabledBorder: InputBorder.none,
      focusedBorder: InputBorder.none,
      errorBorder: InputBorder.none,
      focusedErrorBorder: InputBorder.none,
      filled: false,
      isDense: true,
      contentPadding: EdgeInsets.symmetric(vertical: 8),
      counterText: '',
    );

    return Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          _isEdit ? 'Edit task' : 'New task',
                          style: AppText.section(context),
                        ),
                      ),
                      if (_isEdit)
                        IconButton(
                          key: const ValueKey('form-delete'),
                          tooltip: 'Delete task',
                          onPressed: _delete,
                          icon: Icon(
                            Icons.delete_outline_rounded,
                            color: p.highText,
                          ),
                        ),
                    ],
                  ),
                  TextFormField(
                    key: const ValueKey('form-title'),
                    controller: _title,
                    autofocus: !_isEdit,
                    minLines: 1,
                    maxLines: 3,
                    keyboardType: TextInputType.text,
                    maxLength: Task.maxTitleLength,
                    textCapitalization: TextCapitalization.sentences,
                    textInputAction: TextInputAction.next,
                    validator: Task.validateTitle,
                    style: AppText.title(context),
                    decoration: borderless.copyWith(
                      hintText: 'What needs doing?',
                      hintStyle: AppText.title(context)
                          .copyWith(color: p.muted),
                    ),
                  ),
                  TextFormField(
                    key: const ValueKey('form-description'),
                    controller: _description,
                    minLines: 1,
                    maxLines: 4,
                    maxLength: Task.maxDescriptionLength,
                    textCapitalization: TextCapitalization.sentences,
                    style: AppText.body(context),
                    decoration: borderless.copyWith(
                      hintText: 'Add details',
                      hintStyle: AppText.body(context).copyWith(color: p.muted),
                    ),
                  ),
                  Divider(color: p.hairline, height: 24),
                  Text('DUE', style: AppText.section(context)),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 8,
                    children: [
                      FilterPill(
                        key: const ValueKey('form-due-today'),
                        selected: isToday,
                        label: 'Today',
                        onTap: () => setState(() => _due = _today),
                      ),
                      FilterPill(
                        key: const ValueKey('form-due-tomorrow'),
                        selected: isTomorrow,
                        label: 'Tomorrow',
                        onTap: () => setState(() => _due = _tomorrow),
                      ),
                      FilterPill(
                        key: const ValueKey('form-due-pick'),
                        selected: isOther,
                        leading: Icon(
                          Icons.calendar_today_rounded,
                          size: 16,
                          color: isOther ? p.background : p.ink,
                        ),
                        label: isOther ? shortDate(_due) : 'Pick date',
                        onTap: _pickDate,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text('PRIORITY', style: AppText.section(context)),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final priority in TaskPriority.values)
                        FilterPill(
                          key: ValueKey('form-priority-${priority.name}'),
                          selected: _priority == priority,
                          leading: PriorityDot(priority),
                          label: priority.label,
                          onTap: () => setState(() => _priority = priority),
                        ),
                    ],
                  ),
                  if (_isEdit) ...[
                    const SizedBox(height: 8),
                    SwitchListTile(
                      key: const ValueKey('form-completed'),
                      contentPadding: EdgeInsets.zero,
                      title: Text('Completed', style: AppText.body(context)),
                      value: _completed,
                      onChanged: (v) => setState(() => _completed = v),
                    ),
                  ],
                ],
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: FilledButton(
                key: const ValueKey('form-save'),
                onPressed: _save,
                child: Text(_isEdit ? 'Save changes' : 'Add task'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
