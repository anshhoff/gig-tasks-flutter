import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/prefs/app_prefs.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../auth/presentation/auth_providers.dart';
import 'task_providers.dart';

/// Signed-in email, the dark-mode switch and sign out.
class AccountSheet extends ConsumerWidget {
  const AccountSheet({super.key});

  static Future<void> show(BuildContext context) => showModalBottomSheet<void>(
    context: context,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => const AccountSheet(),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final email = ref.watch(authStateProvider).asData?.value?.email ?? '';
    final dark = Theme.of(context).brightness == Brightness.dark;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('SIGNED IN AS', style: AppText.section(context)),
            const SizedBox(height: 6),
            Text(
              email,
              style: AppText.bodyStrong(context),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 12),
            Divider(color: p.hairline, height: 1),
            SwitchListTile(
              key: const ValueKey('menu-theme'),
              contentPadding: EdgeInsets.zero,
              secondary: Icon(Icons.dark_mode_outlined, color: p.ink),
              title: Text('Dark mode', style: AppText.body(context)),
              value: dark,
              onChanged: ref.read(themeModeProvider.notifier).setDark,
            ),
            Divider(color: p.hairline, height: 1),
            ListTile(
              key: const ValueKey('menu-sign-out'),
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.logout_rounded, color: p.ink),
              title: Text('Sign out', style: AppText.body(context)),
              onTap: () {
                final auth = ref.read(authControllerProvider.notifier);
                ref.invalidate(taskFilterProvider);
                Navigator.of(context).popUntil((route) => route.isFirst);
                auth.signOut();
              },
            ),
          ],
        ),
      ),
    );
  }
}
