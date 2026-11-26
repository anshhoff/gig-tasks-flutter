import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/prefs/app_prefs.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/phone_frame.dart';
import 'features/auth/presentation/app_gate.dart';

class TaskManagerApp extends ConsumerWidget {
  const TaskManagerApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      title: 'Gig Tasks',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ref.watch(themeModeProvider),
      builder: (_, child) => PhoneFrame(child: child!),
      home: const AppGate(),
    );
  }
}
