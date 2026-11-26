import 'package:material_ui/material_ui.dart';

/// Stand-in until Task 7 builds the real list.
class TaskListScreen extends StatelessWidget {
  const TaskListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        key: const ValueKey('add-task-fab'),
        onPressed: () {},
        child: const Icon(Icons.add_rounded),
      ),
    );
  }
}
