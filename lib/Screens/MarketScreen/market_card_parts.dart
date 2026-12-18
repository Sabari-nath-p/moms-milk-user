import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Price tab cut into the bottom-left corner of a listing image. It is painted
/// in the page colour ([background]) with a curved corner above and beside it.
class PriceTab extends StatelessWidget {
  final String price;
  final bool muted;
  final Color background;

  const PriceTab({
    super.key,
    required this.price,
    required this.background,
    this.muted = false,
  });

  @override
  Widget build(BuildContext context) {
    final double r = 11.r;
    Widget curve() =>
        CustomPaint(size: Size(r, r), painter: _CurvePainter(background));
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            curve(),
            Container(
              padding: EdgeInsets.fromLTRB(0, 5.h, 10.w, 0),
              decoration: BoxDecoration(
                color: background,
                borderRadius: BorderRadius.only(topRight: Radius.circular(r)),
              ),
              child: Text(
                price,
                style: TextStyle(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w800,
                  color: muted
                      ? const Color(0xFF6F6366)
                      : const Color(0xFF231B1D),
                ),
              ),
            ),
          ],
        ),
        curve(),
      ],
    );
  }
}

/// Fills the bottom-left corner of its box, leaving a concave quarter circle.
class _CurvePainter extends CustomPainter {
  final Color color;
  const _CurvePainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(0, size.height)
      ..lineTo(size.width, size.height)
      ..arcToPoint(Offset.zero, radius: Radius.circular(size.width))
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_CurvePainter old) => old.color != color;
}
