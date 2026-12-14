import 'package:flutter/widgets.dart';

import '../theme/raveno_theme.dart';

enum RIconType {
  home,
  collection,
  bookmark,
  concierge,
  profile,
  search,
  rows,
  grid,
  sliders,
  back,
  forward,
  close,
}

/// Thin line icons matching the design, drawn on a 24 x 24 grid.
class RIcon extends StatelessWidget {
  const RIcon(
    this.type, {
    super.key,
    this.size = 22,
    this.color = RavenoColors.ivory,
    this.filled = false,
  });

  final RIconType type;
  final double size;
  final Color color;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _RIconPainter(type, color, filled),
    );
  }
}

class _RIconPainter extends CustomPainter {
  const _RIconPainter(this.type, this.color, this.filled);

  final RIconType type;
  final Color color;
  final bool filled;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24);
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final path = Path();

    switch (type) {
      case RIconType.home:
        path
          ..moveTo(3, 11)
          ..lineTo(12, 3)
          ..lineTo(21, 11)
          ..moveTo(5, 9.5)
          ..lineTo(5, 21)
          ..lineTo(10, 21)
          ..lineTo(10, 15)
          ..lineTo(14, 15)
          ..lineTo(14, 21)
          ..lineTo(19, 21)
          ..lineTo(19, 9.5);
      case RIconType.collection:
        path
          ..addRRect(RRect.fromLTRBR(3, 3, 10, 21, const Radius.circular(1.5)))
          ..addRRect(
            RRect.fromLTRBR(14, 3, 21, 21, const Radius.circular(1.5)),
          );
      case RIconType.bookmark:
        path
          ..moveTo(6, 3)
          ..lineTo(18, 3)
          ..lineTo(18, 21)
          ..lineTo(12, 16.5)
          ..lineTo(6, 21)
          ..close();
        if (filled) canvas.drawPath(path, Paint()..color = color);
      case RIconType.concierge:
        path
          ..moveTo(4, 17)
          ..lineTo(4, 11)
          ..arcToPoint(const Offset(20, 11), radius: const Radius.circular(8))
          ..lineTo(20, 17)
          ..addRRect(RRect.fromLTRBR(4, 13, 8, 20, const Radius.circular(1.5)))
          ..addRRect(
            RRect.fromLTRBR(16, 13, 20, 20, const Radius.circular(1.5)),
          );
      case RIconType.profile:
        path
          ..addOval(Rect.fromCircle(center: const Offset(12, 7.5), radius: 4.2))
          ..moveTo(4, 21)
          ..cubicTo(4, 12.5, 20, 12.5, 20, 21);
      case RIconType.search:
        path
          ..addOval(
            Rect.fromCircle(center: const Offset(10.5, 10.5), radius: 6.5),
          )
          ..moveTo(15.5, 15.5)
          ..lineTo(21, 21);
      case RIconType.rows:
        path
          ..addRRect(RRect.fromLTRBR(3, 4, 21, 10, const Radius.circular(1)))
          ..addRRect(RRect.fromLTRBR(3, 14, 21, 20, const Radius.circular(1)));
      case RIconType.grid:
        path
          ..addRRect(
            RRect.fromLTRBR(3, 3, 10.5, 10.5, const Radius.circular(1)),
          )
          ..addRRect(
            RRect.fromLTRBR(13.5, 3, 21, 10.5, const Radius.circular(1)),
          )
          ..addRRect(
            RRect.fromLTRBR(3, 13.5, 10.5, 21, const Radius.circular(1)),
          )
          ..addRRect(
            RRect.fromLTRBR(13.5, 13.5, 21, 21, const Radius.circular(1)),
          );
      case RIconType.sliders:
        path
          ..moveTo(3, 7)
          ..lineTo(21, 7)
          ..moveTo(3, 17)
          ..lineTo(21, 17)
          ..moveTo(15, 4)
          ..lineTo(15, 10)
          ..moveTo(9, 14)
          ..lineTo(9, 20);
      case RIconType.back:
        path
          ..moveTo(15, 5)
          ..lineTo(8, 12)
          ..lineTo(15, 19);
      case RIconType.forward:
        path
          ..moveTo(9, 5)
          ..lineTo(16, 12)
          ..lineTo(9, 19);
      case RIconType.close:
        path
          ..moveTo(8, 8)
          ..lineTo(16, 16)
          ..moveTo(16, 8)
          ..lineTo(8, 16);
    }
    canvas.drawPath(path, stroke);
  }

  @override
  bool shouldRepaint(_RIconPainter old) =>
      old.type != type || old.color != color || old.filled != filled;
}
