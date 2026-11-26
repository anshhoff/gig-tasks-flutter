import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/time/clock.dart';
import '../../../../core/time/date_labels.dart';
import '../../../auth/presentation/auth_providers.dart';
import '../account_sheet.dart';
import '../task_providers.dart';

/// Answers "what is left today?" first: date, headline, progress, search.
class TodayHeader extends ConsumerWidget {
  const TodayHeader({super.key, required this.search, this.showSearch = true});

  final TextEditingController search;
  final bool showSearch;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final now = ref.watch(clockProvider)();
    final summary = ref.watch(todaySummaryProvider);
    final email = ref.watch(authStateProvider).asData?.value?.email ?? '';
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final motion = reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 250);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      shortDate(now).toUpperCase(),
                      style: AppText.section(context),
                    ),
                    const SizedBox(height: 6),
                    AnimatedSwitcher(
                      duration: motion,
                      switchInCurve: Curves.easeOutCubic,
                      layoutBuilder: (current, previous) => Stack(
                        alignment: Alignment.centerLeft,
                        children: [...previous, ?current],
                      ),
                      child: Semantics(
                        key: ValueKey(summary.headline),
                        header: true,
                        liveRegion: true,
                        child: Text(
                          summary.headline,
                          style: AppText.headline(context).copyWith(
                            color: summary.hasOverdue ? p.highText : p.ink,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              _Avatar(email: email),
            ],
          ),
          AnimatedSize(
            duration: motion,
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: summary.dueToday == 0
                ? const SizedBox(width: double.infinity)
                : Padding(
                    padding: const EdgeInsets.only(top: 14),
                    child: Row(
                      children: [
                        Expanded(
                          child: _ProgressBar(
                            value: summary.progress,
                            duration: motion,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          '${summary.doneToday} of ${summary.dueToday} done',
                          style: AppText.meta(context),
                        ),
                      ],
                    ),
                  ),
          ),
          if (showSearch) ...[
            const SizedBox(height: 16),
            _SearchField(controller: search),
          ],
        ],
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.email});

  final String email;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final initial = email.isEmpty ? '?' : email[0].toUpperCase();
    return Semantics(
      button: true,
      label: 'Account',
      excludeSemantics: true,
      child: InkResponse(
        key: const ValueKey('menu-button'),
        onTap: () => AccountSheet.show(context),
        radius: 26,
        child: SizedBox.square(
          dimension: 48,
          child: Center(
            child: Container(
              width: 44,
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: p.surface,
                shape: BoxShape.circle,
                border: Border.all(color: p.hairline),
              ),
              child: Text(initial, style: AppText.bodyStrong(context)),
            ),
          ),
        ),
      ),
    );
  }
}

class _ProgressBar extends StatelessWidget {
  const _ProgressBar({required this.value, required this.duration});

  final double value;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Semantics(
      label: "Today's progress",
      value: '${(value * 100).round()} percent',
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: value),
        duration: duration,
        curve: Curves.easeOutCubic,
        builder: (context, v, _) => Container(
          height: 6,
          decoration: BoxDecoration(
            color: p.hairline,
            borderRadius: BorderRadius.circular(3),
          ),
          alignment: Alignment.centerLeft,
          child: FractionallySizedBox(
            widthFactor: v.clamp(0, 1),
            child: Container(
              decoration: BoxDecoration(
                color: p.accent,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SearchField extends ConsumerWidget {
  const _SearchField({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pill = OutlineInputBorder(
      borderRadius: BorderRadius.circular(28),
      borderSide: BorderSide(color: context.palette.hairline),
    );
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) => TextField(
        key: const ValueKey('task-search'),
        controller: controller,
        textInputAction: TextInputAction.search,
        style: AppText.body(context),
        onChanged: ref.read(taskFilterProvider.notifier).setQuery,
        decoration: InputDecoration(
          hintText: 'Search tasks',
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(vertical: 14),
          prefixIcon: const Icon(Icons.search_rounded),
          suffixIcon: value.text.isEmpty
              ? null
              : IconButton(
                  tooltip: 'Clear search',
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () {
                    controller.clear();
                    ref.read(taskFilterProvider.notifier).setQuery('');
                  },
                ),
          border: pill,
          enabledBorder: pill,
          focusedBorder: pill.copyWith(
            borderSide: BorderSide(color: context.palette.ink, width: 1.5),
          ),
        ),
      ),
    );
  }
}
