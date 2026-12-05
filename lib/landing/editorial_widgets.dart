import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../l10n/app_strings.dart';
import '../models/fruit_type.dart';
import '../theme/app_theme.dart';
import '../widgets/sliced_fruit_painter.dart';

/// Clean editorial card that adapts to Light and Dark themes.
class EditorialCard extends StatelessWidget {
  const EditorialCard({
    super.key,
    required this.child,
    this.theme = AppThemeColors.light,
    this.padding = const EdgeInsets.all(24),
  });

  final Widget child;
  final AppThemeColors theme;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: theme.isDark ? theme.cardBg : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: theme.border,
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: theme.isDark ? 0.22 : 0.04),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
  }
}

/// Interactive desktop preview card showing the real spinning fruit widget,
/// hover-revealed MM:SS clock, and click-to-cycle fruit selection.
class InteractiveWidgetPreview extends StatefulWidget {
  const InteractiveWidgetPreview({
    super.key,
    required this.fruit,
    required this.locale,
    required this.theme,
    required this.onCycleFruit,
  });

  final FruitType fruit;
  final AppLocale locale;
  final AppThemeColors theme;
  final VoidCallback onCycleFruit;

  @override
  State<InteractiveWidgetPreview> createState() =>
      _InteractiveWidgetPreviewState();
}

class _InteractiveWidgetPreviewState extends State<InteractiveWidgetPreview>
    with SingleTickerProviderStateMixin {
  late final AnimationController _rotationController;
  Timer? _clockTimer;
  int _secondsRemaining = 24 * 60 + 58;
  bool _isHovering = false;

  @override
  void initState() {
    super.initState();
    _rotationController = AnimationController(
      vsync: this,
      duration: const Duration(minutes: 1),
    )..repeat();
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        _secondsRemaining =
            _secondsRemaining > 1 ? _secondsRemaining - 1 : 25 * 60;
      });
    });
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
    _rotationController.dispose();
    super.dispose();
  }

  String get _formattedTime {
    final m = (_secondsRemaining ~/ 60).toString().padLeft(2, '0');
    final s = (_secondsRemaining % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final progress = _secondsRemaining / (25 * 60);
    final s = AppStrings(widget.locale);
    final t = widget.theme;

    return EditorialCard(
      theme: t,
      padding: const EdgeInsets.all(14),
      child: Container(
        decoration: BoxDecoration(
          color: t.inputBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: t.border),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: t.isDark
                    ? const Color(0xFF14151B)
                    : const Color(0xFFECE6DD),
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(11)),
                border: Border(
                  bottom: BorderSide(color: t.border),
                ),
              ),
              child: Row(
                children: [
                  const _WindowDot(color: Color(0xFFD93829)),
                  const SizedBox(width: 6),
                  const _WindowDot(color: Color(0xFFEF6C00)),
                  const SizedBox(width: 6),
                  const _WindowDot(color: Color(0xFF2E7D32)),
                  const SizedBox(width: 10),
                  Flexible(
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        s.previewTopbar,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: t.textSecondary,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            MouseRegion(
              cursor: SystemMouseCursors.click,
              onEnter: (_) => setState(() => _isHovering = true),
              onExit: (_) => setState(() => _isHovering = false),
              child: GestureDetector(
                onTap: widget.onCycleFruit,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 190,
                      height: 190,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          RepaintBoundary(
                            child: RotationTransition(
                              turns: _rotationController,
                              child: SizedBox(
                                width: 190,
                                height: 190,
                                child: CustomPaint(
                                  painter: SlicedFruitPainter(
                                    fruit: widget.fruit,
                                    progress: progress,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          IgnorePointer(
                            child: AnimatedOpacity(
                              opacity: _isHovering ? 1.0 : 0.0,
                              duration: const Duration(milliseconds: 200),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: t.hoverBadgeBg,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(color: t.border),
                                ),
                                child: Text(
                                  _formattedTime,
                                  style: TextStyle(
                                    color: t.hoverBadgeText,
                                    fontSize: 24,
                                    fontWeight: FontWeight.w800,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: t.pillBg,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: t.border),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            widget.fruit.defaultCategoryFor(widget.locale),
                            style: TextStyle(
                              color: t.pillText,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: 8),
                          ...List.generate(4, (i) {
                            return Container(
                              width: 5.5,
                              height: 5.5,
                              margin: EdgeInsets.only(right: i == 3 ? 0 : 3),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: i < 2
                                    ? widget.fruit.accentColor
                                    : t.textSecondary.withValues(alpha: 0.35),
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Text(
                s.previewHint,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: t.textSecondary,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WindowDot extends StatelessWidget {
  const _WindowDot({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 9,
      height: 9,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.75),
        shape: BoxShape.circle,
      ),
    );
  }
}
