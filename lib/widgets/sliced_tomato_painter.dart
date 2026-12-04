import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Custom painter that draws a detailed cross-section of a sliced tomato
/// surrounded by a golden/amber progress ring.
class SlicedTomatoPainter extends CustomPainter {
  const SlicedTomatoPainter({
    required this.progress,
    this.showProgressRing = true,
  });

  /// Remaining time ratio in `[0.0, 1.0]`.
  final double progress;

  /// Whether to render the outer golden/amber progress ring.
  final bool showProgressRing;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final shortest = size.shortestSide;

    // 1. Golden/amber progress ring around the outer edge.
    if (showProgressRing) {
      _drawProgressRing(canvas, center, shortest);
    }

    // 2. Outer dark-red skin.
    final skinRadius = shortest * 0.415;
    _drawSkin(canvas, center, skinRadius);

    // 3. Vibrant red inner flesh.
    final fleshRadius = skinRadius * 0.90;
    _drawFlesh(canvas, center, fleshRadius);

    // 4. Five symmetrical gelatinous locules with radially oriented seeds.
    _drawLoculesAndSeeds(canvas, center, fleshRadius);

    // 5. Central pinkish-coral core and radial septa.
    _drawCore(canvas, center, fleshRadius);
  }

  void _drawProgressRing(Canvas canvas, Offset center, double shortest) {
    final ringRadius = shortest * 0.468;
    final strokeWidth = shortest * 0.032;
    final rect = Rect.fromCircle(center: center, radius: ringRadius);

    // Subtle track behind the active progress arc.
    final trackPaint = Paint()
      ..color = const Color(0x38FFB300)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawCircle(center, ringRadius, trackPaint);

    final clamped = progress.clamp(0.0, 1.0);
    if (clamped <= 0) return;

    const startAngle = -math.pi / 2;
    final sweepAngle = 2 * math.pi * clamped;

    // Soft outer glow.
    final glowPaint = Paint()
      ..color = const Color(0x55FFC107)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth * 1.9
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    canvas.drawArc(rect, startAngle, sweepAngle, false, glowPaint);

    // Crisp golden/amber arc.
    final ringPaint = Paint()
      ..shader = const SweepGradient(
        startAngle: 0,
        endAngle: 2 * math.pi,
        colors: [
          Color(0xFFFFCA28),
          Color(0xFFFFA000),
          Color(0xFFFFD54F),
          Color(0xFFFFCA28),
        ],
      ).createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, startAngle, sweepAngle, false, ringPaint);
  }

  Path _buildLobedCirclePath(Offset center, double baseRadius,
      {double lobeAmplitude = 0.024}) {
    const steps = 120;
    final path = Path();
    for (int i = 0; i <= steps; i++) {
      final theta = (i / steps) * 2 * math.pi;
      // Offset by -pi/2 so lobes align symmetrically with the 5 locules.
      final r = baseRadius *
          (1.0 + lobeAmplitude * math.cos(5 * (theta + math.pi / 2)));
      final x = center.dx + r * math.cos(theta);
      final y = center.dy + r * math.sin(theta);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    return path;
  }

  void _drawSkin(Canvas canvas, Offset center, double skinRadius) {
    final skinPath = _buildLobedCirclePath(center, skinRadius);

    // Subtle drop shadow for depth.
    final shadowPaint = Paint()
      ..color = const Color(0x55000000)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    canvas.drawPath(skinPath.shift(const Offset(0, 2)), shadowPaint);

    final skinPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.25, -0.25),
        radius: 1.0,
        colors: const [
          Color(0xFFB71C1C),
          Color(0xFF8E0000),
          Color(0xFF5D0000),
        ],
        stops: const [0.0, 0.72, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: skinRadius));

    canvas.drawPath(skinPath, skinPaint);
  }

  void _drawFlesh(Canvas canvas, Offset center, double fleshRadius) {
    final fleshPath = _buildLobedCirclePath(
      center,
      fleshRadius,
      lobeAmplitude: 0.020,
    );

    final fleshPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.15, -0.15),
        radius: 0.95,
        colors: const [
          Color(0xFFFF5252),
          Color(0xFFE53935),
          Color(0xFFC62828),
        ],
        stops: const [0.0, 0.6, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: fleshRadius));

    canvas.drawPath(fleshPath, fleshPaint);

    // Subtle inner rim highlight between skin and flesh.
    final rimPaint = Paint()
      ..color = const Color(0x33FF8A80)
      ..style = PaintingStyle.stroke
      ..strokeWidth = fleshRadius * 0.025;
    canvas.drawPath(fleshPath, rimPaint);
  }

  void _drawLoculesAndSeeds(
    Canvas canvas,
    Offset center,
    double fleshRadius,
  ) {
    const loculeCount = 5;
    final innerR = fleshRadius * 0.27;
    final outerR = fleshRadius * 0.78;
    const halfSweep = (2 * math.pi / loculeCount) * 0.30;

    for (int i = 0; i < loculeCount; i++) {
      final angle = -math.pi / 2 + i * (2 * math.pi / loculeCount);

      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(angle);

      // Build a smooth kidney/sector pocket pointing along +X after rotation.
      final loculePath = Path();
      final pInnerTop = Offset(
        innerR * math.cos(-halfSweep * 0.55),
        innerR * math.sin(-halfSweep * 0.55),
      );
      final pOuterTop = Offset(
        outerR * math.cos(-halfSweep),
        outerR * math.sin(-halfSweep),
      );
      final pOuterMid = Offset(outerR * 1.05, 0);
      final pOuterBot = Offset(
        outerR * math.cos(halfSweep),
        outerR * math.sin(halfSweep),
      );
      final pInnerBot = Offset(
        innerR * math.cos(halfSweep * 0.55),
        innerR * math.sin(halfSweep * 0.55),
      );
      final pInnerMid = Offset(innerR * 0.92, 0);

      loculePath.moveTo(pInnerTop.dx, pInnerTop.dy);
      loculePath.quadraticBezierTo(
        (pInnerTop.dx + pOuterTop.dx) * 0.5,
        pOuterTop.dy * 0.92,
        pOuterTop.dx,
        pOuterTop.dy,
      );
      loculePath.quadraticBezierTo(
        pOuterMid.dx,
        pOuterTop.dy * 0.55,
        pOuterMid.dx,
        pOuterMid.dy,
      );
      loculePath.quadraticBezierTo(
        pOuterMid.dx,
        pOuterBot.dy * 0.55,
        pOuterBot.dx,
        pOuterBot.dy,
      );
      loculePath.quadraticBezierTo(
        (pInnerBot.dx + pOuterBot.dx) * 0.5,
        pOuterBot.dy * 0.92,
        pInnerBot.dx,
        pInnerBot.dy,
      );
      loculePath.quadraticBezierTo(
        pInnerMid.dx,
        0,
        pInnerTop.dx,
        pInnerTop.dy,
      );
      loculePath.close();

      // Gelatinous cavity fill.
      final gelPaint = Paint()
        ..shader = RadialGradient(
          center: const Alignment(0.1, 0.0),
          radius: 0.9,
          colors: const [
            Color(0xFFB71C1C),
            Color(0xFF880E16),
          ],
        ).createShader(
          Rect.fromLTRB(innerR * 0.8, -outerR * 0.6, outerR * 1.1, outerR * 0.6),
        );
      canvas.drawPath(loculePath, gelPaint);

      // Subtle glossy highlight inside the cavity.
      final cavityBorder = Paint()
        ..color = const Color(0x44FFCDD2)
        ..style = PaintingStyle.stroke
        ..strokeWidth = fleshRadius * 0.015;
      canvas.drawPath(loculePath, cavityBorder);

      // Radially oriented yellowish seeds inside the cavity.
      _drawSeedsInLocule(canvas, fleshRadius);

      canvas.restore();
    }
  }

  void _drawSeedsInLocule(Canvas canvas, double fleshRadius) {
    final seedDist = fleshRadius * 0.54;
    final seedLength = fleshRadius * 0.115;
    final seedWidth = fleshRadius * 0.058;

    const seedAngles = [-0.30, -0.10, 0.10, 0.30];
    const radialOffsets = [0.95, 1.05, 1.05, 0.95];

    final seedFill = Paint()..color = const Color(0xFFFFE082);
    final seedHighlight = Paint()..color = const Color(0xFFFFF8E1);
    final seedBorder = Paint()
      ..color = const Color(0xAAD49B1A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = fleshRadius * 0.008;

    for (int s = 0; s < seedAngles.length; s++) {
      final a = seedAngles[s];
      final r = seedDist * radialOffsets[s];

      canvas.save();
      canvas.translate(r * math.cos(a), r * math.sin(a));
      canvas.rotate(a);

      // Teardrop seed pointing radially outward (+X).
      final seedPath = Path()
        ..moveTo(seedLength * 0.55, 0)
        ..quadraticBezierTo(0, seedWidth, -seedLength * 0.55, 0)
        ..quadraticBezierTo(0, -seedWidth, seedLength * 0.55, 0)
        ..close();

      canvas.drawPath(seedPath, seedFill);
      canvas.drawPath(seedPath, seedBorder);

      // Tiny specular dot on each seed.
      canvas.drawCircle(
        Offset(-seedLength * 0.1, -seedWidth * 0.22),
        seedWidth * 0.22,
        seedHighlight,
      );

      canvas.restore();
    }
  }

  void _drawCore(Canvas canvas, Offset center, double fleshRadius) {
    final coreRadius = fleshRadius * 0.23;

    // 5 subtle radial ribs extending between the locules.
    final ribPaint = Paint()
      ..color = const Color(0x66FFAB91)
      ..strokeWidth = fleshRadius * 0.036
      ..strokeCap = StrokeCap.round;

    for (int i = 0; i < 5; i++) {
      // Halfway between locules.
      final ribAngle = -math.pi / 2 + (i + 0.5) * (2 * math.pi / 5);
      final end = Offset(
        center.dx + fleshRadius * 0.72 * math.cos(ribAngle),
        center.dy + fleshRadius * 0.72 * math.sin(ribAngle),
      );
      canvas.drawLine(center, end, ribPaint);
    }

    // Pinkish-coral central core.
    final corePaint = Paint()
      ..shader = RadialGradient(
        colors: const [
          Color(0xFFFFCCBC),
          Color(0xFFFF8A80),
          Color(0xFFE55353),
        ],
        stops: const [0.0, 0.55, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: coreRadius));

    canvas.drawCircle(center, coreRadius, corePaint);

    // Small inner pith highlight.
    final pithPaint = Paint()..color = const Color(0xAAFFE0B2);
    canvas.drawCircle(center, coreRadius * 0.28, pithPaint);
  }

  @override
  bool shouldRepaint(covariant SlicedTomatoPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.showProgressRing != showProgressRing;
  }
}
