import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/prefs/app_prefs.dart';
import '../../../core/widgets/brand_mark.dart';
import '../../onboarding/presentation/onboarding_screen.dart';
import '../../tasks/presentation/task_list_screen.dart';
import 'auth_providers.dart';
import 'auth_screen.dart';

/// Picks the first screen: onboarding once, then auth or the task list,
/// driven by the auth stream (no manual navigation after sign-in).
class AppGate extends ConsumerStatefulWidget {
  const AppGate({super.key});

  @override
  ConsumerState<AppGate> createState() => _AppGateState();
}

class _AppGateState extends ConsumerState<AppGate> {
  late bool _onboardingSeen;

  @override
  void initState() {
    super.initState();
    _onboardingSeen = ref.read(appPrefsProvider).onboardingSeen;
  }

  @override
  Widget build(BuildContext context) {
    if (!_onboardingSeen) {
      return OnboardingScreen(
        onDone: () {
          ref.read(appPrefsProvider).setOnboardingSeen();
          setState(() => _onboardingSeen = true);
        },
      );
    }
    return ref
        .watch(authStateProvider)
        .when(
          data: (user) =>
              user == null ? const AuthScreen() : const TaskListScreen(),
          loading: () => const Scaffold(body: Center(child: BrandMark())),
          error: (_, _) => const AuthScreen(),
        );
  }
}
