import 'dart:math' as math;

import 'package:flutter/material.dart';

class AuthForestBackground extends StatelessWidget {
  const AuthForestBackground({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFF062016),
                Color(0xFF04130D),
                Color(0xFF020806),
              ],
            ),
          ),
        ),
        Positioned(
          top: -150,
          left: -100,
          child: _Glow(color: const Color(0xFF0DAE4D).withValues(alpha: .22)),
        ),
        Positioned(
          top: 100,
          right: -120,
          child: _Glow(color: const Color(0xFF38F26E).withValues(alpha: .11)),
        ),
        const Positioned.fill(
          child: CustomPaint(painter: _ForestLandscapePainter()),
        ),
        const Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0x22000805),
                  Color(0x00000805),
                  Color(0xBB000805),
                ],
                stops: [0, .48, 1],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Glow extends StatelessWidget {
  const _Glow({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: 360,
        height: 360,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [color, color.withValues(alpha: 0)],
          ),
        ),
      ),
    );
  }
}

class _ForestLandscapePainter extends CustomPainter {
  const _ForestLandscapePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final width = size.width;
    final height = size.height;

    final moonCenter = Offset(width * .78, height * .25);
    final moonRadius = math.min(width * .13, 58.0);
    canvas.drawCircle(
      moonCenter,
      moonRadius * 1.8,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFF83FF91).withValues(alpha: .25),
            const Color(0xFF83FF91).withValues(alpha: 0),
          ],
        ).createShader(
          Rect.fromCircle(center: moonCenter, radius: moonRadius * 1.8),
        ),
    );
    canvas.drawCircle(
      moonCenter,
      moonRadius,
      Paint()..color = const Color(0xFF8CFFA2).withValues(alpha: .86),
    );
    canvas.drawCircle(
      moonCenter.translate(-moonRadius * .12, -moonRadius * .14),
      moonRadius * .78,
      Paint()..color = const Color(0xFFD8FFD2).withValues(alpha: .3),
    );

    _drawMountain(
      canvas,
      width,
      height,
      const Color(0xFF0D3928),
      [.0, .25, .39, .53, .68, .84, 1],
      [.37, .31, .40, .27, .39, .32, .43],
    );
    _drawMountain(
      canvas,
      width,
      height,
      const Color(0xFF08291D),
      [.0, .16, .33, .47, .61, .8, 1],
      [.51, .42, .50, .40, .52, .43, .5],
    );
    _drawMountain(
      canvas,
      width,
      height,
      const Color(0xFF061B13),
      [.0, .17, .3, .46, .62, .76, .9, 1],
      [.68, .58, .66, .55, .65, .57, .67, .6],
    );

    final treePaint = Paint()..style = PaintingStyle.fill;
    for (var index = -1; index < width / 30 + 1; index++) {
      final x = index * 30.0 + ((index * 17) % 13);
      final variation = ((index * 19) % 11).abs() / 11;
      final treeHeight = height * (.13 + variation * .11);
      final baseY = height * (.78 + ((index * 7) % 9).abs() * .012);
      treePaint.color =
          index.isEven ? const Color(0xFF03130D) : const Color(0xFF052117);
      _drawPine(canvas, x, baseY, treeHeight, treePaint);
    }

    final foregroundPaint = Paint()
      ..color = const Color(0xFF020B07)
      ..style = PaintingStyle.fill;
    final foreground = Path()
      ..moveTo(0, height * .94)
      ..quadraticBezierTo(width * .22, height * .82, width * .48, height * .93)
      ..quadraticBezierTo(width * .75, height * 1.02, width, height * .89)
      ..lineTo(width, height)
      ..lineTo(0, height)
      ..close();
    canvas.drawPath(foreground, foregroundPaint);
  }

  void _drawMountain(
    Canvas canvas,
    double width,
    double height,
    Color color,
    List<double> xPositions,
    List<double> yPositions,
  ) {
    final path = Path()..moveTo(0, height);
    for (var i = 0; i < xPositions.length; i++) {
      path.lineTo(width * xPositions[i], height * yPositions[i]);
    }
    path
      ..lineTo(width, height)
      ..close();
    canvas.drawPath(path, Paint()..color = color);

    final ridge = Path()
      ..moveTo(width * xPositions.first, height * yPositions.first);
    for (var i = 1; i < xPositions.length; i++) {
      ridge.lineTo(width * xPositions[i], height * yPositions[i]);
    }
    canvas.drawPath(
      ridge,
      Paint()
        ..color = const Color(0xFF55D77A).withValues(alpha: .12)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
  }

  void _drawPine(
      Canvas canvas, double x, double baseY, double treeHeight, Paint paint) {
    final trunkWidth = treeHeight * .1;
    canvas.drawRect(
      Rect.fromLTWH(x - trunkWidth / 2, baseY - treeHeight * .24, trunkWidth,
          treeHeight * .24),
      paint,
    );
    for (var tier = 0; tier < 4; tier++) {
      final top = baseY - treeHeight * (.35 + tier * .16);
      final halfWidth = treeHeight * (.12 + tier * .045);
      final path = Path()
        ..moveTo(x, top)
        ..lineTo(x - halfWidth, baseY - treeHeight * (.2 + tier * .12))
        ..lineTo(x + halfWidth, baseY - treeHeight * (.2 + tier * .12))
        ..close();
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _ForestLandscapePainter oldDelegate) => false;
}
