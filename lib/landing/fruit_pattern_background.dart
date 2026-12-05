import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/fruit_type.dart';
import '../widgets/sliced_fruit_painter.dart';

/// Botanical flat-lay wallpaper background using the app's real [SlicedFruitPainter]
/// widgets at varied sizes, rotations, and soft opacity over warm cream paper.
class FruitPatternBackground extends StatelessWidget {
  const FruitPatternBackground({super.key, this.isDarkMode = false});

  final bool isDarkMode;

  static const _tilePlacements = <_FruitTileItem>[
    _FruitTileItem(FruitType.tomato, 56, 60, 76, -0.22),
    _FruitTileItem(FruitType.watermelon, 196, 68, 92, 0.30),
    _FruitTileItem(FruitType.kiwi, 342, 54, 58, -0.36),
    _FruitTileItem(FruitType.orange, 476, 76, 84, 0.18),
    _FruitTileItem(FruitType.strawberry, 118, 194, 54, 0.42),
    _FruitTileItem(FruitType.dragonFruit, 258, 206, 88, -0.16),
    _FruitTileItem(FruitType.starfruit, 408, 190, 68, 0.28),
    _FruitTileItem(FruitType.lime, 52, 326, 62, -0.32),
    _FruitTileItem(FruitType.passionFruit, 192, 336, 78, 0.14),
    _FruitTileItem(FruitType.pineapple, 346, 322, 94, -0.26),
    _FruitTileItem(FruitType.fig, 478, 332, 56, 0.36),
    _FruitTileItem(FruitType.cucumber, 120, 458, 52, -0.14),
    _FruitTileItem(FruitType.tomato, 264, 464, 66, 0.34),
    _FruitTileItem(FruitType.orange, 412, 456, 74, -0.30),
  ];

  static const double _tileSize = 530;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: RepaintBoundary(
        child: ColoredBox(
          color: isDarkMode ? const Color(0xFF121218) : const Color(0xFFFAF8F5),
          child: Opacity(
            opacity: isDarkMode ? 0.18 : 0.25,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final cols = (constraints.maxWidth / _tileSize).ceil().clamp(1, 6);
                final rows = (constraints.maxHeight / _tileSize).ceil().clamp(1, 6);

                final children = <Widget>[];
                for (int r = 0; r < rows; r++) {
                  for (int c = 0; c < cols; c++) {
                    final offsetX = c * _tileSize;
                    final offsetY = r * _tileSize;
                    for (final item in _tilePlacements) {
                      children.add(
                        Positioned(
                          left: offsetX + item.x - item.size / 2,
                          top: offsetY + item.y - item.size / 2,
                          width: item.size,
                          height: item.size,
                          child: Transform.rotate(
                            angle: item.angleRad,
                            child: CustomPaint(
                              painter: SlicedFruitPainter(
                                fruit: item.fruit,
                                progress: 1.0,
                                showProgressRing: false,
                              ),
                            ),
                          ),
                        ),
                      );
                    }
                  }
                }

                return Stack(
                  clipBehavior: Clip.hardEdge,
                  children: children,
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _FruitTileItem {
  const _FruitTileItem(
    this.fruit,
    this.x,
    this.y,
    this.size,
    this.angleRad,
  );

  final FruitType fruit;
  final double x;
  final double y;
  final double size;
  final double angleRad;
}

/// Keeps math import used if extended; suppresses unused warning cleanly.
double get kFlatLayPi => math.pi;
