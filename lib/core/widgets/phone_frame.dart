import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// On phones this is invisible. On a wide screen (the web demo) the app sits
/// in a centred phone-width column on an ink backdrop.
class PhoneFrame extends StatelessWidget {
  const PhoneFrame({super.key, required this.child});

  final Widget child;

  static const maxWidth = 480.0;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppPalette.light.ink,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: maxWidth),
          child: ClipRect(child: child),
        ),
      ),
    );
  }
}
