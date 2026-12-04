import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/fruit_type.dart';

/// Custom painter that renders one of 5 detailed sliced fruit cross-sections
/// surrounded by an adaptive progress ring.
class SlicedFruitPainter extends CustomPainter {
  const SlicedFruitPainter({
    required this.fruit,
    required this.progress,
    this.showProgressRing = true,
    this.ringColorOverride,
    this.ringPulse = 0.0,
  });

  final FruitType fruit;

  /// Remaining time ratio in `[0.0, 1.0]`.
  final double progress;

  /// Whether to render the outer progress ring.
  final bool showProgressRing;

  /// Optional relaxing color override used during break sessions.
  final Color? ringColorOverride;

  /// Smooth pulse factor in `[0.0, 1.0]` used in the final 10 seconds.
  final double ringPulse;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final shortest = size.shortestSide;

    if (showProgressRing) {
      _drawProgressRing(canvas, center, shortest);
    }

    final radius = shortest * 0.415;
    switch (fruit) {
      case FruitType.tomato:
        _drawTomato(canvas, center, radius);
      case FruitType.orange:
        _drawCitrus(
          canvas,
          center,
          radius,
          peelColors: const [Color(0xFFFFB74D), Color(0xFFF57C00), Color(0xFFE65100)],
          pulpColors: const [Color(0xFFFFCC80), Color(0xFFFF9800), Color(0xFFEF6C00)],
          albedoColor: const Color(0xFFFFF8E1),
        );
      case FruitType.strawberry:
        _drawStrawberry(canvas, center, radius);
      case FruitType.kiwi:
        _drawKiwi(canvas, center, radius);
      case FruitType.lime:
        _drawCitrus(
          canvas,
          center,
          radius,
          peelColors: const [Color(0xFF81C784), Color(0xFF43A047), Color(0xFF2E7D32)],
          pulpColors: const [Color(0xFFF1F8E9), Color(0xFFC5E1A5), Color(0xFF8BC34A)],
          albedoColor: const Color(0xFFF9FBE7),
        );
      case FruitType.watermelon:
        _drawWatermelon(canvas, center, radius);
      case FruitType.dragonFruit:
        _drawDragonFruit(canvas, center, radius);
      case FruitType.starfruit:
        _drawStarfruit(canvas, center, radius);
      case FruitType.passionFruit:
        _drawPassionFruit(canvas, center, radius);
      case FruitType.pineapple:
        _drawPineapple(canvas, center, radius);
      case FruitType.fig:
        _drawFig(canvas, center, radius);
      case FruitType.cucumber:
        _drawCucumber(canvas, center, radius);
    }
  }

  void _drawProgressRing(Canvas canvas, Offset center, double shortest) {
    final pulse = ringPulse.clamp(0.0, 1.0);
    final ringRadius = shortest * (0.466 + 0.008 * pulse);
    final strokeWidth = shortest * (0.032 + 0.014 * pulse);
    final rect = Rect.fromCircle(center: center, radius: ringRadius);

    final ringColors = ringColorOverride != null
        ? [
            ringColorOverride!,
            ringColorOverride!.withValues(alpha: 0.78),
            ringColorOverride!,
          ]
        : fruit.ringColors;
    final trackColor = ringColorOverride != null
        ? ringColorOverride!.withValues(alpha: 0.22)
        : fruit.trackColor;

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawCircle(center, ringRadius, trackPaint);

    final clamped = progress.clamp(0.0, 1.0);
    if (clamped <= 0) return;

    const startAngle = -math.pi / 2;
    final sweepAngle = 2 * math.pi * clamped;

    final glowPaint = Paint()
      ..color = ringColors.first.withValues(alpha: 0.32 + 0.45 * pulse)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth * (1.9 + 0.7 * pulse)
      ..strokeCap = StrokeCap.round
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, 4 + 4 * pulse);
    canvas.drawArc(rect, startAngle, sweepAngle, false, glowPaint);

    final ringPaint = Paint()
      ..shader = SweepGradient(
        startAngle: 0,
        endAngle: 2 * math.pi,
        colors: ringColors,
      ).createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, startAngle, sweepAngle, false, ringPaint);
  }

  void _drawDropShadow(Canvas canvas, Path path) {
    final shadowPaint = Paint()
      ..color = const Color(0x55000000)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    canvas.drawPath(path.shift(const Offset(0, 2)), shadowPaint);
  }

  // ---------------------------------------------------------------------------
  // 1. TOMATO
  // ---------------------------------------------------------------------------
  void _drawTomato(Canvas canvas, Offset center, double skinRadius) {
    final skinPath = _buildLobedPath(center, skinRadius, lobes: 5, amplitude: 0.024);
    _drawDropShadow(canvas, skinPath);

    final skinPaint = Paint()
      ..shader = const RadialGradient(
        center: Alignment(-0.25, -0.25),
        radius: 1.0,
        colors: [Color(0xFFB71C1C), Color(0xFF8E0000), Color(0xFF5D0000)],
        stops: [0.0, 0.72, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: skinRadius));
    canvas.drawPath(skinPath, skinPaint);

    final fleshRadius = skinRadius * 0.90;
    final fleshPath = _buildLobedPath(center, fleshRadius, lobes: 5, amplitude: 0.020);
    final fleshPaint = Paint()
      ..shader = const RadialGradient(
        center: Alignment(-0.15, -0.15),
        radius: 0.95,
        colors: [Color(0xFFFF5252), Color(0xFFE53935), Color(0xFFC62828)],
        stops: [0.0, 0.6, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: fleshRadius));
    canvas.drawPath(fleshPath, fleshPaint);

    final rimPaint = Paint()
      ..color = const Color(0x33FF8A80)
      ..style = PaintingStyle.stroke
      ..strokeWidth = fleshRadius * 0.025;
    canvas.drawPath(fleshPath, rimPaint);

    _drawTomatoLocules(canvas, center, fleshRadius);
    _drawTomatoCore(canvas, center, fleshRadius);
  }

  Path _buildLobedPath(
    Offset center,
    double baseRadius, {
    required int lobes,
    required double amplitude,
  }) {
    const steps = 120;
    final path = Path();
    for (int i = 0; i <= steps; i++) {
      final theta = (i / steps) * 2 * math.pi;
      final r = baseRadius * (1.0 + amplitude * math.cos(lobes * (theta + math.pi / 2)));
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

  void _drawTomatoLocules(Canvas canvas, Offset center, double fleshRadius) {
    const loculeCount = 5;
    final innerR = fleshRadius * 0.27;
    final outerR = fleshRadius * 0.78;
    const halfSweep = (2 * math.pi / loculeCount) * 0.30;

    for (int i = 0; i < loculeCount; i++) {
      final angle = -math.pi / 2 + i * (2 * math.pi / loculeCount);

      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(angle);

      final loculePath = Path();
      final pInnerTop = Offset(innerR * math.cos(-halfSweep * 0.55), innerR * math.sin(-halfSweep * 0.55));
      final pOuterTop = Offset(outerR * math.cos(-halfSweep), outerR * math.sin(-halfSweep));
      final pOuterMid = Offset(outerR * 1.05, 0);
      final pOuterBot = Offset(outerR * math.cos(halfSweep), outerR * math.sin(halfSweep));
      final pInnerBot = Offset(innerR * math.cos(halfSweep * 0.55), innerR * math.sin(halfSweep * 0.55));
      final pInnerMid = Offset(innerR * 0.92, 0);

      loculePath.moveTo(pInnerTop.dx, pInnerTop.dy);
      loculePath.quadraticBezierTo((pInnerTop.dx + pOuterTop.dx) * 0.5, pOuterTop.dy * 0.92, pOuterTop.dx, pOuterTop.dy);
      loculePath.quadraticBezierTo(pOuterMid.dx, pOuterTop.dy * 0.55, pOuterMid.dx, pOuterMid.dy);
      loculePath.quadraticBezierTo(pOuterMid.dx, pOuterBot.dy * 0.55, pOuterBot.dx, pOuterBot.dy);
      loculePath.quadraticBezierTo((pInnerBot.dx + pOuterBot.dx) * 0.5, pOuterBot.dy * 0.92, pInnerBot.dx, pInnerBot.dy);
      loculePath.quadraticBezierTo(pInnerMid.dx, 0, pInnerTop.dx, pInnerTop.dy);
      loculePath.close();

      final gelPaint = Paint()
        ..shader = const RadialGradient(
          center: Alignment(0.1, 0.0),
          radius: 0.9,
          colors: [Color(0xFFB71C1C), Color(0xFF880E16)],
        ).createShader(Rect.fromLTRB(innerR * 0.8, -outerR * 0.6, outerR * 1.1, outerR * 0.6));
      canvas.drawPath(loculePath, gelPaint);

      final cavityBorder = Paint()
        ..color = const Color(0x44FFCDD2)
        ..style = PaintingStyle.stroke
        ..strokeWidth = fleshRadius * 0.015;
      canvas.drawPath(loculePath, cavityBorder);

      _drawTomatoSeeds(canvas, fleshRadius);
      canvas.restore();
    }
  }

  void _drawTomatoSeeds(Canvas canvas, double fleshRadius) {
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

      final seedPath = Path()
        ..moveTo(seedLength * 0.55, 0)
        ..quadraticBezierTo(0, seedWidth, -seedLength * 0.55, 0)
        ..quadraticBezierTo(0, -seedWidth, seedLength * 0.55, 0)
        ..close();

      canvas.drawPath(seedPath, seedFill);
      canvas.drawPath(seedPath, seedBorder);
      canvas.drawCircle(
        Offset(-seedLength * 0.1, -seedWidth * 0.22),
        seedWidth * 0.22,
        seedHighlight,
      );
      canvas.restore();
    }
  }

  void _drawTomatoCore(Canvas canvas, Offset center, double fleshRadius) {
    final coreRadius = fleshRadius * 0.23;
    final ribPaint = Paint()
      ..color = const Color(0x66FFAB91)
      ..strokeWidth = fleshRadius * 0.036
      ..strokeCap = StrokeCap.round;

    for (int i = 0; i < 5; i++) {
      final ribAngle = -math.pi / 2 + (i + 0.5) * (2 * math.pi / 5);
      canvas.drawLine(
        center,
        Offset(
          center.dx + fleshRadius * 0.72 * math.cos(ribAngle),
          center.dy + fleshRadius * 0.72 * math.sin(ribAngle),
        ),
        ribPaint,
      );
    }

    final corePaint = Paint()
      ..shader = const RadialGradient(
        colors: [Color(0xFFFFCCBC), Color(0xFFFF8A80), Color(0xFFE55353)],
        stops: [0.0, 0.55, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: coreRadius));
    canvas.drawCircle(center, coreRadius, corePaint);

    canvas.drawCircle(center, coreRadius * 0.28, Paint()..color = const Color(0xAAFFE0B2));
  }

  // ---------------------------------------------------------------------------
  // 2 & 5. CITRUS (ORANGE & LIME)
  // ---------------------------------------------------------------------------
  void _drawCitrus(
    Canvas canvas,
    Offset center,
    double radius, {
    required List<Color> peelColors,
    required List<Color> pulpColors,
    required Color albedoColor,
  }) {
    final peelPath = Path()..addOval(Rect.fromCircle(center: center, radius: radius));
    _drawDropShadow(canvas, peelPath);

    // Outer peel.
    final peelPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.25, -0.25),
        radius: 1.0,
        colors: peelColors,
        stops: const [0.0, 0.7, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, peelPaint);

    // Subtle peel dimples around the outer edge.
    final dimplePaint = Paint()..color = const Color(0x28000000);
    const dimpleCount = 24;
    for (int i = 0; i < dimpleCount; i++) {
      final a = i * (2 * math.pi / dimpleCount);
      final r = radius * 0.94;
      canvas.drawCircle(
        Offset(center.dx + r * math.cos(a), center.dy + r * math.sin(a)),
        radius * 0.015,
        dimplePaint,
      );
    }

    // White albedo layer.
    final albedoRadius = radius * 0.88;
    canvas.drawCircle(center, albedoRadius, Paint()..color = albedoColor);

    // 9 juicy triangular segments.
    const segmentCount = 9;
    final innerR = albedoRadius * 0.14;
    final outerR = albedoRadius * 0.91;
    const gapAngle = 0.055;
    final segmentSweep = (2 * math.pi / segmentCount) - gapAngle;

    final pulpPaint = Paint()
      ..shader = RadialGradient(
        colors: pulpColors,
        stops: const [0.0, 0.65, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: outerR));

    final highlightPaint = Paint()
      ..color = const Color(0x33FFFFFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = radius * 0.014;

    for (int i = 0; i < segmentCount; i++) {
      final midAngle = -math.pi / 2 + i * (2 * math.pi / segmentCount);
      final startA = midAngle - segmentSweep / 2;
      final endA = midAngle + segmentSweep / 2;

      final segPath = Path()
        ..moveTo(center.dx + innerR * math.cos(startA), center.dy + innerR * math.sin(startA))
        ..lineTo(center.dx + outerR * 0.96 * math.cos(startA), center.dy + outerR * 0.96 * math.sin(startA))
        ..quadraticBezierTo(
          center.dx + outerR * 1.05 * math.cos(midAngle),
          center.dy + outerR * 1.05 * math.sin(midAngle),
          center.dx + outerR * 0.96 * math.cos(endA),
          center.dy + outerR * 0.96 * math.sin(endA),
        )
        ..lineTo(center.dx + innerR * math.cos(endA), center.dy + innerR * math.sin(endA))
        ..close();

      canvas.drawPath(segPath, pulpPaint);
      canvas.drawPath(segPath, highlightPaint);
    }

    // Central white pith core.
    canvas.drawCircle(center, innerR * 0.85, Paint()..color = albedoColor);
  }

  // ---------------------------------------------------------------------------
  // 3. STRAWBERRY
  // ---------------------------------------------------------------------------
  void _drawStrawberry(Canvas canvas, Offset center, double radius) {
    final outerPath = _buildStrawberrySlicePath(center, radius);
    _drawDropShadow(canvas, outerPath);

    // Deep crimson outer edge.
    final rimPaint = Paint()
      ..shader = const RadialGradient(
        center: Alignment(-0.2, -0.2),
        radius: 1.0,
        colors: [Color(0xFFE53935), Color(0xFFC62828), Color(0xFF8E0000)],
        stops: [0.0, 0.72, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawPath(outerPath, rimPaint);

    // Pinkish-red inner flesh.
    final fleshPath = _buildStrawberrySlicePath(center, radius * 0.84);
    final fleshPaint = Paint()
      ..shader = const RadialGradient(
        colors: [Color(0xFFFFCDD2), Color(0xFFFF6B7A), Color(0xFFE53935)],
        stops: [0.0, 0.55, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: radius * 0.84));
    canvas.drawPath(fleshPath, fleshPaint);

    // White star-shaped core in the center.
    final starPath = Path();
    const starPoints = 5;
    final starOuter = radius * 0.30;
    final starInner = radius * 0.13;
    for (int i = 0; i < starPoints * 2; i++) {
      final a = -math.pi / 2 + i * (math.pi / starPoints);
      final r = i.isEven ? starOuter : starInner;
      final pt = Offset(center.dx + r * math.cos(a), center.dy + r * math.sin(a));
      if (i == 0) {
        starPath.moveTo(pt.dx, pt.dy);
      } else {
        starPath.lineTo(pt.dx, pt.dy);
      }
    }
    starPath.close();
    canvas.drawPath(starPath, Paint()..color = const Color(0xFFFCE4EC));
    canvas.drawCircle(center, radius * 0.08, Paint()..color = Colors.white);

    // Yellow seed dots along the outer rim.
    const seedCount = 18;
    final seedPaint = Paint()..color = const Color(0xFFFFE082);
    for (int i = 0; i < seedCount; i++) {
      final theta = (i / seedCount) * 2 * math.pi;
      final r = _strawberryRadiusAt(radius * 0.86, theta);
      canvas.drawCircle(
        Offset(center.dx + r * math.cos(theta), center.dy + r * math.sin(theta)),
        radius * 0.024,
        seedPaint,
      );
    }
  }

  double _strawberryRadiusAt(double baseRadius, double theta) {
    // Rounded triangular berry slice (pointier at the bottom).
    return baseRadius *
        (0.94 + 0.08 * math.sin(3 * theta) + 0.03 * math.cos(6 * theta));
  }

  Path _buildStrawberrySlicePath(Offset center, double baseRadius) {
    const steps = 120;
    final path = Path();
    for (int i = 0; i <= steps; i++) {
      final theta = (i / steps) * 2 * math.pi;
      final r = _strawberryRadiusAt(baseRadius, theta);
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

  // ---------------------------------------------------------------------------
  // 4. KIWI
  // ---------------------------------------------------------------------------
  void _drawKiwi(Canvas canvas, Offset center, double radius) {
    final skinPath = Path()..addOval(Rect.fromCircle(center: center, radius: radius));
    _drawDropShadow(canvas, skinPath);

    // Thin brown fuzzy skin.
    final skinPaint = Paint()
      ..shader = const RadialGradient(
        center: Alignment(-0.2, -0.2),
        radius: 1.0,
        colors: [Color(0xFF8D6E63), Color(0xFF6D4C41), Color(0xFF4E342E)],
        stops: [0.0, 0.78, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, skinPaint);

    // Vibrant translucent green flesh.
    final fleshRadius = radius * 0.91;
    final fleshPaint = Paint()
      ..shader = const RadialGradient(
        colors: [Color(0xFFC5E1A5), Color(0xFF8BC34A), Color(0xFF558B2F)],
        stops: [0.15, 0.65, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: fleshRadius));
    canvas.drawCircle(center, fleshRadius, fleshPaint);

    // Subtle radial pulp rays.
    final rayPaint = Paint()
      ..color = const Color(0x28FFFFFF)
      ..strokeWidth = radius * 0.015;
    const rayCount = 24;
    for (int i = 0; i < rayCount; i++) {
      final a = i * (2 * math.pi / rayCount);
      canvas.drawLine(
        Offset(center.dx + fleshRadius * 0.25 * math.cos(a), center.dy + fleshRadius * 0.25 * math.sin(a)),
        Offset(center.dx + fleshRadius * 0.88 * math.cos(a), center.dy + fleshRadius * 0.88 * math.sin(a)),
        rayPaint,
      );
    }

    // Creamy-white oval central core.
    final coreRect = Rect.fromCenter(
      center: center,
      width: fleshRadius * 0.44,
      height: fleshRadius * 0.34,
    );
    canvas.drawOval(coreRect, Paint()..color = const Color(0xFFF9FBE7));

    // Radial ring of dozens of tiny black seeds around the core.
    const seedCount = 28;
    final seedPaint = Paint()..color = const Color(0xFF1A1A1A);
    for (int i = 0; i < seedCount; i++) {
      final a = i * (2 * math.pi / seedCount);
      final ringR = fleshRadius * (i.isEven ? 0.36 : 0.43);
      final sx = center.dx + ringR * math.cos(a);
      final sy = center.dy + ringR * math.sin(a);

      canvas.save();
      canvas.translate(sx, sy);
      canvas.rotate(a);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset.zero,
          width: radius * 0.045,
          height: radius * 0.025,
        ),
        seedPaint,
      );
      canvas.restore();
    }
  }

  // ---------------------------------------------------------------------------
  // 6. WATERMELON
  // ---------------------------------------------------------------------------
  void _drawWatermelon(Canvas canvas, Offset center, double radius) {
    final outerPath = Path()..addOval(Rect.fromCircle(center: center, radius: radius));
    _drawDropShadow(canvas, outerPath);

    // Dark green outer rind.
    final rindPaint = Paint()
      ..shader = const RadialGradient(
        colors: [Color(0xFF2E7D32), Color(0xFF1B5E20), Color(0xFF0D3B14)],
        stops: [0.0, 0.85, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, rindPaint);

    // Subtle dark-green rind markings around the rim.
    final stripePaint = Paint()
      ..color = const Color(0xFF0A2E10)
      ..strokeWidth = radius * 0.04
      ..strokeCap = StrokeCap.round;
    const stripeCount = 10;
    for (int i = 0; i < stripeCount; i++) {
      final a = i * (2 * math.pi / stripeCount);
      canvas.drawLine(
        Offset(center.dx + radius * 0.90 * math.cos(a), center.dy + radius * 0.90 * math.sin(a)),
        Offset(center.dx + radius * 0.99 * math.cos(a), center.dy + radius * 0.99 * math.sin(a)),
        stripePaint,
      );
    }

    // Greenish-white inner rind.
    canvas.drawCircle(center, radius * 0.89, Paint()..color = const Color(0xFFDCEDC8));

    // Vivid red flesh.
    final fleshRadius = radius * 0.82;
    final fleshPaint = Paint()
      ..shader = const RadialGradient(
        center: Alignment(-0.15, -0.15),
        radius: 0.95,
        colors: [Color(0xFFFF5252), Color(0xFFFF1744), Color(0xFFD50000)],
        stops: [0.0, 0.6, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: fleshRadius));
    canvas.drawCircle(center, fleshRadius, fleshPaint);

    // Black teardrop seeds arranged radially in two rings.
    final seedPaint = Paint()..color = const Color(0xFF1A1A1A);
    final seedHighlight = Paint()..color = const Color(0x55FFFFFF);
    const outerSeeds = 10;
    for (int i = 0; i < outerSeeds; i++) {
      final a = i * (2 * math.pi / outerSeeds);
      _drawTeardropSeed(
        canvas,
        center,
        distance: fleshRadius * 0.62,
        angle: a,
        length: radius * 0.095,
        width: radius * 0.048,
        fill: seedPaint,
        highlight: seedHighlight,
      );
    }
    const innerSeeds = 5;
    for (int i = 0; i < innerSeeds; i++) {
      final a = (i + 0.5) * (2 * math.pi / innerSeeds);
      _drawTeardropSeed(
        canvas,
        center,
        distance: fleshRadius * 0.34,
        angle: a,
        length: radius * 0.08,
        width: radius * 0.04,
        fill: seedPaint,
        highlight: seedHighlight,
      );
    }
  }

  void _drawTeardropSeed(
    Canvas canvas,
    Offset center, {
    required double distance,
    required double angle,
    required double length,
    required double width,
    required Paint fill,
    required Paint highlight,
  }) {
    canvas.save();
    canvas.translate(
      center.dx + distance * math.cos(angle),
      center.dy + distance * math.sin(angle),
    );
    canvas.rotate(angle);
    final path = Path()
      ..moveTo(length * 0.55, 0)
      ..quadraticBezierTo(0, width, -length * 0.55, 0)
      ..quadraticBezierTo(0, -width, length * 0.55, 0)
      ..close();
    canvas.drawPath(path, fill);
    canvas.drawCircle(Offset(-length * 0.12, -width * 0.2), width * 0.22, highlight);
    canvas.restore();
  }

  // ---------------------------------------------------------------------------
  // 7. DRAGON FRUIT (PITAIA)
  // ---------------------------------------------------------------------------
  void _drawDragonFruit(Canvas canvas, Offset center, double radius) {
    final outerPath = Path()..addOval(Rect.fromCircle(center: center, radius: radius));
    _drawDropShadow(canvas, outerPath);

    // Subtle green-tipped outer scale fins.
    final finPaint = Paint()..color = const Color(0xFF7CB342);
    const finCount = 8;
    for (int i = 0; i < finCount; i++) {
      final a = i * (2 * math.pi / finCount);
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(a);
      final finPath = Path()
        ..moveTo(radius * 0.90, -radius * 0.08)
        ..quadraticBezierTo(radius * 1.07, 0, radius * 0.90, radius * 0.08)
        ..close();
      canvas.drawPath(finPath, finPaint);
      canvas.restore();
    }

    // Vibrant magenta-pink skin.
    final skinPaint = Paint()
      ..shader = const RadialGradient(
        colors: [Color(0xFFF48FB1), Color(0xFFEC407A), Color(0xFFAD1457)],
        stops: [0.0, 0.8, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius * 0.96, skinPaint);

    // Pure white flesh.
    final fleshRadius = radius * 0.84;
    final fleshPaint = Paint()
      ..shader = const RadialGradient(
        colors: [Color(0xFFFFFFFF), Color(0xFFF5F5F5), Color(0xFFFCE4EC)],
        stops: [0.0, 0.85, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: fleshRadius));
    canvas.drawCircle(center, fleshRadius, fleshPaint);

    // Dozens of tiny black seeds scattered organically using golden-angle spiral.
    const seedCount = 46;
    const goldenAngle = 2.399963229728653;
    final seedPaint = Paint()..color = const Color(0xFF1C1C1C);
    for (int i = 1; i <= seedCount; i++) {
      final r = fleshRadius * 0.86 * math.sqrt(i / seedCount);
      final theta = i * goldenAngle;
      canvas.drawCircle(
        Offset(center.dx + r * math.cos(theta), center.dy + r * math.sin(theta)),
        radius * 0.020,
        seedPaint,
      );
    }
  }

  // ---------------------------------------------------------------------------
  // 8. STARFRUIT (CARAMBOLA)
  // ---------------------------------------------------------------------------
  void _drawStarfruit(Canvas canvas, Offset center, double radius) {
    final starPath = _buildStarfruitPath(center, radius * 1.02);
    _drawDropShadow(canvas, starPath);

    // Thin golden-lime outer rim.
    final rimPaint = Paint()
      ..shader = const RadialGradient(
        colors: [Color(0xFFFFD54F), Color(0xFFFBC02D), Color(0xFFAFB42B)],
        stops: [0.0, 0.78, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawPath(starPath, rimPaint);

    // Juicy golden-yellow inner flesh.
    final fleshPath = _buildStarfruitPath(center, radius * 0.90);
    final fleshPaint = Paint()
      ..shader = const RadialGradient(
        colors: [Color(0xFFFFF59D), Color(0xFFFFD54F), Color(0xFFFFB300)],
        stops: [0.0, 0.55, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: radius * 0.9));
    canvas.drawPath(fleshPath, fleshPaint);

    // Subtle radial ridge lines toward each of the 5 star points.
    final ridgePaint = Paint()
      ..color = const Color(0x55FFFDE7)
      ..strokeWidth = radius * 0.025
      ..strokeCap = StrokeCap.round;
    for (int i = 0; i < 5; i++) {
      final a = -math.pi / 2 + i * (2 * math.pi / 5);
      canvas.drawLine(
        center,
        Offset(
          center.dx + radius * 0.72 * math.cos(a),
          center.dy + radius * 0.72 * math.sin(a),
        ),
        ridgePaint,
      );
    }

    // Small central seeds.
    final seedPaint = Paint()..color = const Color(0xFF795548);
    for (int i = 0; i < 5; i++) {
      final a = -math.pi / 2 + i * (2 * math.pi / 5);
      canvas.save();
      canvas.translate(
        center.dx + radius * 0.20 * math.cos(a),
        center.dy + radius * 0.20 * math.sin(a),
      );
      canvas.rotate(a);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset.zero,
          width: radius * 0.09,
          height: radius * 0.045,
        ),
        seedPaint,
      );
      canvas.restore();
    }
  }

  Path _buildStarfruitPath(Offset center, double outerRadius) {
    const steps = 150;
    final path = Path();
    for (int i = 0; i <= steps; i++) {
      final theta = (i / steps) * 2 * math.pi;
      // Smooth 5-pointed star contour.
      final wave = math.cos(5 * (theta + math.pi / 2));
      final r = outerRadius * (0.72 + 0.26 * wave + 0.04 * (wave * wave));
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

  // ---------------------------------------------------------------------------
  // 9. PASSION FRUIT (MARACUJÁ)
  // ---------------------------------------------------------------------------
  void _drawPassionFruit(Canvas canvas, Offset center, double radius) {
    final outerPath = Path()..addOval(Rect.fromCircle(center: center, radius: radius));
    _drawDropShadow(canvas, outerPath);

    // Bright yellow outer rind.
    final rindPaint = Paint()
      ..shader = const RadialGradient(
        colors: [Color(0xFFFFEE58), Color(0xFFFDD835), Color(0xFFF9A825)],
        stops: [0.0, 0.85, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, rindPaint);

    // Thick white pith layer.
    canvas.drawCircle(center, radius * 0.88, Paint()..color = const Color(0xFFFFFDE7));

    // Deep orange central cavity.
    final cavityRadius = radius * 0.70;
    final cavityPaint = Paint()
      ..shader = const RadialGradient(
        colors: [Color(0xFFFFB300), Color(0xFFFF8F00), Color(0xFFE65100)],
        stops: [0.0, 0.65, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: cavityRadius));
    canvas.drawCircle(center, cavityRadius, cavityPaint);

    // Translucent orange pulp sacs + dark seeds.
    const seedCount = 20;
    const goldenAngle = 2.399963229728653;
    final sacPaint = Paint()..color = const Color(0x55FFE082);
    final seedPaint = Paint()..color = const Color(0xFF212121);
    for (int i = 1; i <= seedCount; i++) {
      final r = cavityRadius * 0.82 * math.sqrt(i / seedCount);
      final theta = i * goldenAngle;
      final sx = center.dx + r * math.cos(theta);
      final sy = center.dy + r * math.sin(theta);

      canvas.save();
      canvas.translate(sx, sy);
      canvas.rotate(theta);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset.zero,
          width: radius * 0.13,
          height: radius * 0.085,
        ),
        sacPaint,
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset.zero,
          width: radius * 0.085,
          height: radius * 0.052,
        ),
        seedPaint,
      );
      canvas.restore();
    }
  }

  // ---------------------------------------------------------------------------
  // 10. PINEAPPLE (ABACAXI)
  // ---------------------------------------------------------------------------
  void _drawPineapple(Canvas canvas, Offset center, double radius) {
    final outerPath = _buildLobedPath(center, radius, lobes: 16, amplitude: 0.028);
    _drawDropShadow(canvas, outerPath);

    // Golden-yellow slice.
    final fleshPaint = Paint()
      ..shader = const RadialGradient(
        colors: [Color(0xFFFFF176), Color(0xFFFFD54F), Color(0xFFFFB300)],
        stops: [0.0, 0.65, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawPath(outerPath, fleshPaint);

    // Subtle scalloped golden-amber rim.
    final rimPaint = Paint()
      ..color = const Color(0x66E65100)
      ..style = PaintingStyle.stroke
      ..strokeWidth = radius * 0.025;
    canvas.drawPath(outerPath, rimPaint);

    // Delicate radial fiber lines.
    final fiberPaint = Paint()
      ..color = const Color(0x38FFFDE7)
      ..strokeWidth = radius * 0.014;
    const fiberCount = 24;
    for (int i = 0; i < fiberCount; i++) {
      final a = i * (2 * math.pi / fiberCount);
      canvas.drawLine(
        Offset(center.dx + radius * 0.25 * math.cos(a), center.dy + radius * 0.25 * math.sin(a)),
        Offset(center.dx + radius * 0.90 * math.cos(a), center.dy + radius * 0.90 * math.sin(a)),
        fiberPaint,
      );
    }

    // Lighter circular fibrous core in the center.
    final coreRadius = radius * 0.24;
    final corePaint = Paint()
      ..shader = const RadialGradient(
        colors: [Color(0xFFFFFDE7), Color(0xFFFFECB3)],
      ).createShader(Rect.fromCircle(center: center, radius: coreRadius));
    canvas.drawCircle(center, coreRadius, corePaint);
    canvas.drawCircle(
      center,
      coreRadius,
      Paint()
        ..color = const Color(0x44FFB300)
        ..style = PaintingStyle.stroke
        ..strokeWidth = radius * 0.015,
    );
  }

  // ---------------------------------------------------------------------------
  // 11. FIG (FIGO)
  // ---------------------------------------------------------------------------
  void _drawFig(Canvas canvas, Offset center, double radius) {
    final outerPath = Path()..addOval(Rect.fromCircle(center: center, radius: radius));
    _drawDropShadow(canvas, outerPath);

    // Deep dark-purple skin.
    final skinPaint = Paint()
      ..shader = const RadialGradient(
        colors: [Color(0xFF6A1B9A), Color(0xFF4A148C), Color(0xFF2A0845)],
        stops: [0.0, 0.8, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, skinPaint);

    // Soft white inner pith layer.
    canvas.drawCircle(center, radius * 0.89, Paint()..color = const Color(0xFFFAF3FA));

    // Textured ruby-pink interior.
    final fleshRadius = radius * 0.77;
    final fleshPaint = Paint()
      ..shader = const RadialGradient(
        colors: [Color(0xFFFF80AB), Color(0xFFD81B60), Color(0xFF880E4F)],
        stops: [0.0, 0.58, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: fleshRadius));
    canvas.drawCircle(center, fleshRadius, fleshPaint);

    // Radial texture lines in the ruby interior.
    final texturePaint = Paint()
      ..color = const Color(0x33FFCDD2)
      ..strokeWidth = radius * 0.014;
    const rayCount = 18;
    for (int i = 0; i < rayCount; i++) {
      final a = i * (2 * math.pi / rayCount);
      canvas.drawLine(
        Offset(center.dx + fleshRadius * 0.15 * math.cos(a), center.dy + fleshRadius * 0.15 * math.sin(a)),
        Offset(center.dx + fleshRadius * 0.92 * math.cos(a), center.dy + fleshRadius * 0.92 * math.sin(a)),
        texturePaint,
      );
    }

    // Tiny golden seeds in the center.
    const seedCount = 26;
    const goldenAngle = 2.399963229728653;
    final seedPaint = Paint()..color = const Color(0xFFFFE082);
    for (int i = 1; i <= seedCount; i++) {
      final r = fleshRadius * 0.70 * math.sqrt(i / seedCount);
      final theta = i * goldenAngle;
      canvas.drawCircle(
        Offset(center.dx + r * math.cos(theta), center.dy + r * math.sin(theta)),
        radius * 0.018,
        seedPaint,
      );
    }
  }

  // ---------------------------------------------------------------------------
  // 12. CUCUMBER (PEPINO)
  // ---------------------------------------------------------------------------
  void _drawCucumber(Canvas canvas, Offset center, double radius) {
    final outerPath = _buildLobedPath(center, radius, lobes: 12, amplitude: 0.016);
    _drawDropShadow(canvas, outerPath);

    // Dark green outer skin.
    final skinPaint = Paint()
      ..shader = const RadialGradient(
        colors: [Color(0xFF388E3C), Color(0xFF2E7D32), Color(0xFF1B5E20)],
        stops: [0.0, 0.8, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawPath(outerPath, skinPaint);

    // Crisp pale green-white flesh.
    final fleshRadius = radius * 0.89;
    final fleshPaint = Paint()
      ..shader = const RadialGradient(
        colors: [Color(0xFFE8F5E9), Color(0xFFC8E6C9), Color(0xFFA5D6A7)],
        stops: [0.0, 0.72, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: fleshRadius));
    canvas.drawCircle(center, fleshRadius, fleshPaint);

    // Translucent 3-lobed central seed cavity.
    final corePaint = Paint()..color = const Color(0x9981C784);
    final seedFill = Paint()..color = const Color(0xFFFFFDE7);
    final seedBorder = Paint()
      ..color = const Color(0x6681C784)
      ..style = PaintingStyle.stroke
      ..strokeWidth = radius * 0.008;

    for (int i = 0; i < 3; i++) {
      final angle = -math.pi / 2 + i * (2 * math.pi / 3);
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(angle);

      final lobePath = Path()
        ..moveTo(0, 0)
        ..quadraticBezierTo(radius * 0.25, -radius * 0.20, radius * 0.48, 0)
        ..quadraticBezierTo(radius * 0.25, radius * 0.20, 0, 0)
        ..close();
      canvas.drawPath(lobePath, corePaint);

      // Pair of pale cream oval seeds inside each lobe.
      for (final offsetY in [-0.075, 0.075]) {
        canvas.save();
        canvas.translate(radius * 0.28, radius * offsetY);
        canvas.rotate(offsetY * 1.4);
        final seedRect = Rect.fromCenter(
          center: Offset.zero,
          width: radius * 0.12,
          height: radius * 0.055,
        );
        canvas.drawOval(seedRect, seedFill);
        canvas.drawOval(seedRect, seedBorder);
        canvas.restore();
      }

      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant SlicedFruitPainter oldDelegate) {
    return oldDelegate.fruit != fruit ||
        oldDelegate.progress != progress ||
        oldDelegate.showProgressRing != showProgressRing ||
        oldDelegate.ringColorOverride != ringColorOverride ||
        oldDelegate.ringPulse != ringPulse;
  }
}
