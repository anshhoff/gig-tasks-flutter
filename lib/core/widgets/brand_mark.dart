import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// The logo: a lime rounded square with an ink check. Pure widgets.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 96});

  final double size;

  @override
  Widget build(BuildContext context) {
    final palette =
        Theme.of(context).extension<AppPalette>() ?? AppPalette.light;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: palette.accent,
        borderRadius: BorderRadius.circular(size * 0.26),
      ),
      child: Icon(
        Icons.check_rounded,
        size: size * 0.58,
        color: palette.onAccent,
        semanticLabel: 'Gig Tasks',
      ),
    );
  }
}
