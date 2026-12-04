import 'package:material_ui/material_ui.dart';

/// Size presets for the floating widget mode (State B).
enum WidgetSize {
  small(
    id: 'small',
    label: 'P',
    fruitDiameter: 130,
    windowSize: Size(200, 215),
    timerFontSize: 20,
    pillMaxWidth: 188,
  ),
  medium(
    id: 'medium',
    label: 'M',
    fruitDiameter: 190,
    windowSize: Size(260, 290),
    timerFontSize: 26,
    pillMaxWidth: 248,
  ),
  large(
    id: 'large',
    label: 'G',
    fruitDiameter: 250,
    windowSize: Size(320, 355),
    timerFontSize: 32,
    pillMaxWidth: 308,
  );

  const WidgetSize({
    required this.id,
    required this.label,
    required this.fruitDiameter,
    required this.windowSize,
    required this.timerFontSize,
    required this.pillMaxWidth,
  });

  final String id;
  final String label;
  final double fruitDiameter;
  final Size windowSize;
  final double timerFontSize;
  final double pillMaxWidth;

  static WidgetSize fromId(String? id) {
    return WidgetSize.values.firstWhere(
      (size) => size.id == id,
      orElse: () => WidgetSize.medium,
    );
  }
}
