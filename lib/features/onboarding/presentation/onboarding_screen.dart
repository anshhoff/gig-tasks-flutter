import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/brand_mark.dart';

/// One brand screen, shown once. Ink background in both themes.
class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key, required this.onDone});

  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    const brand = AppPalette.light;
    final paper = brand.background;
    final line = AppText.body(context)
        .copyWith(color: paper.withValues(alpha: 0.82));

    Widget point(IconData icon, String text) => Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: brand.accent.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 20, color: brand.accent),
          ),
          const SizedBox(width: 14),
          Expanded(child: Text(text, style: line)),
        ],
      ),
    );

    return Scaffold(
      backgroundColor: brand.ink,
      body: SafeArea(
        // Scrolls only when the content cannot fit (small phone, large text).
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: IntrinsicHeight(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const BrandMark(size: 72),
                      const Spacer(),
                      Text(
                        'Get things done.',
                        style: AppText.headline(
                          context,
                        ).copyWith(color: paper, fontSize: 40, height: 44 / 40),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'A task list for work on the move.',
                        style: AppText.body(context)
                            .copyWith(color: paper.withValues(alpha: 0.66)),
                      ),
                      const SizedBox(height: 28),
                      point(Icons.bolt_rounded, 'Add a task in three taps'),
                      point(
                        Icons.today_rounded,
                        "See what's left today at a glance",
                      ),
                      point(
                        Icons.cloud_off_rounded,
                        "Works offline, syncs when you're back",
                      ),
                      const Spacer(),
                      FilledButton(
                        key: const ValueKey('onboarding-next'),
                        onPressed: onDone,
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text('Get started'),
                            SizedBox(width: 8),
                            Icon(Icons.arrow_forward_rounded, size: 20),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
