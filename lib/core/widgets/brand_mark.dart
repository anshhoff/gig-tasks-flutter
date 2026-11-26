import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// The logo: a lime rounded square with a bold ink check. Pure widgets, so
/// the same drawing is used in the app and rendered for the launcher icon.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 96});

  final double size;

  @override
  Widget build(BuildContext context) {
    final palette =
        Theme.of(context).extension<AppPalette>() ?? AppPalette.light;
    return Semantics(
      label: 'Gig Tasks',
      image: true,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: palette.accent,
          borderRadius: BorderRadius.circular(size * 0.26),
        ),
        child: CustomPaint(painter: _CheckPainter(palette.onAccent)),
      ),
    );
  }
}

class _CheckPainter extends CustomPainter {
  const _CheckPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.10
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final path = Path()
      ..moveTo(w * 0.28, w * 0.52)
      ..lineTo(w * 0.44, w * 0.67)
      ..lineTo(w * 0.73, w * 0.36);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_CheckPainter old) => old.color != color;
}
