import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../l10n/app_strings.dart';
import '../models/fruit_type.dart';
import '../models/session_type.dart';
import '../models/widget_size.dart';
import '../providers/pomodoro_provider.dart';
import '../theme/app_theme.dart';
import 'sliced_fruit_painter.dart';

/// State B: Compact, 100% transparent, always-on-top floating widget.
/// Uses [Selector] so timer ticks only rebuild the progress ring and hover clock.
class FloatingWidgetScreen extends StatefulWidget {
  const FloatingWidgetScreen({super.key});

  @override
  State<FloatingWidgetScreen> createState() => _FloatingWidgetScreenState();
}

class _FloatingWidgetScreenState extends State<FloatingWidgetScreen>
    with TickerProviderStateMixin {
  late final AnimationController _rotationController;
  late final AnimationController _pulseController;
  bool _isHovering = false;

  SessionType? _lastSessionType;
  bool? _lastPaused;

  @override
  void initState() {
    super.initState();
    _rotationController = AnimationController(
      vsync: this,
      duration: const Duration(minutes: 1),
    );
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
  }

  @override
  void dispose() {
    _rotationController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  void _syncAnimations({
    required SessionType sessionType,
    required bool isPaused,
    required int secondsRemaining,
  }) {
    if (_lastSessionType != sessionType) {
      _lastSessionType = sessionType;
      _rotationController.reset();
      _rotationController.duration = sessionType.isBreak
          ? const Duration(seconds: 90)
          : const Duration(minutes: 1);
      if (!isPaused) {
        _rotationController.repeat();
      }
    } else if (_lastPaused != isPaused) {
      _lastPaused = isPaused;
      if (isPaused) {
        _rotationController.stop(canceled: false);
      } else {
        _rotationController.repeat();
      }
    }

    final shouldPulse =
        secondsRemaining <= 10 && secondsRemaining > 0 && !isPaused;
    if (shouldPulse) {
      if (!_pulseController.isAnimating) {
        _pulseController.repeat(reverse: true);
      }
    } else if (_pulseController.isAnimating || _pulseController.value != 0) {
      _pulseController.stop();
      _pulseController.value = 0;
    }
  }

  String _formatTime(int remainingSeconds) {
    final minutes = (remainingSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (remainingSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  Color? _ringColorFor(SessionType type) {
    switch (type) {
      case SessionType.focus:
        return null;
      case SessionType.shortBreak:
        return Colors.tealAccent;
      case SessionType.longBreak:
        return Colors.lightBlueAccent;
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.read<PomodoroProvider>();

    final isDarkMode = context.select<PomodoroProvider, bool>(
      (p) => p.isDarkMode,
    );
    final t = AppThemeColors.of(isDarkMode);

    return Selector<
        PomodoroProvider,
        ({
          FruitType fruit,
          WidgetSize widgetSize,
          SessionType sessionType,
          bool isPaused,
          int secondsRemaining,
          double progress,
        })>(
      selector: (_, p) => (
        fruit: p.selectedFruit,
        widgetSize: p.widgetSize,
        sessionType: p.sessionType,
        isPaused: p.isPaused,
        secondsRemaining: p.secondsRemaining,
        progress: p.progress,
      ),
      builder: (context, tickData, _) {
        _syncAnimations(
          sessionType: tickData.sessionType,
          isPaused: tickData.isPaused,
          secondsRemaining: tickData.secondsRemaining,
        );

        final diameter = tickData.widgetSize.fruitDiameter;
        final ringColorOverride = _ringColorFor(tickData.sessionType);
        final rotationAnimation = tickData.sessionType.isBreak
            ? ReverseAnimation(_rotationController)
            : _rotationController;

        return Center(
          child: MouseRegion(
            onEnter: (_) => setState(() => _isHovering = true),
            onExit: (_) => setState(() => _isHovering = false),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onPanStart: (_) => provider.startWindowDragging(),
                  child: SizedBox(
                    width: diameter,
                    height: diameter,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        RepaintBoundary(
                          child: RotationTransition(
                            turns: rotationAnimation,
                            child: AnimatedBuilder(
                              animation: _pulseController,
                              builder: (context, _) {
                                final shouldPulse =
                                    tickData.secondsRemaining <= 10 &&
                                        tickData.secondsRemaining > 0 &&
                                        !tickData.isPaused;
                                return SizedBox(
                                  width: diameter,
                                  height: diameter,
                                  child: CustomPaint(
                                    painter: SlicedFruitPainter(
                                      fruit: tickData.fruit,
                                      progress: tickData.progress,
                                      ringColorOverride: ringColorOverride,
                                      ringPulse: shouldPulse
                                          ? _pulseController.value
                                          : 0.0,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                        IgnorePointer(
                          child: AnimatedOpacity(
                            opacity: _isHovering ? 1.0 : 0.0,
                            duration: const Duration(milliseconds: 200),
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                horizontal:
                                    tickData.widgetSize == WidgetSize.small
                                        ? 10
                                        : 14,
                                vertical:
                                    tickData.widgetSize == WidgetSize.small
                                        ? 4
                                        : 6,
                              ),
                              decoration: BoxDecoration(
                                color: t.hoverBadgeBg,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: t.border,
                                  width: 1,
                                ),
                              ),
                              child: Text(
                                _formatTime(tickData.secondsRemaining),
                                style: TextStyle(
                                  color: t.hoverBadgeText,
                                  fontSize: tickData.widgetSize.timerFontSize,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1.0,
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
                ),
                const SizedBox(height: 8),
                _FloatingPill(isHovering: _isHovering),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _FloatingPill extends StatelessWidget {
  const _FloatingPill({required this.isHovering});

  final bool isHovering;

  @override
  Widget build(BuildContext context) {
    final provider = context.read<PomodoroProvider>();

    return Selector<
        PomodoroProvider,
        ({
          SessionType sessionType,
          String taskName,
          FruitType fruit,
          WidgetSize widgetSize,
          int completedCycles,
          int cyclesBeforeLongBreak,
          bool isPaused,
          AppLocale locale,
          bool isDarkMode,
        })>(
      selector: (_, p) => (
        sessionType: p.sessionType,
        taskName: p.taskName,
        fruit: p.selectedFruit,
        widgetSize: p.widgetSize,
        completedCycles: p.completedCyclesInSession,
        cyclesBeforeLongBreak: p.cyclesBeforeLongBreak,
        isPaused: p.isPaused,
        locale: p.locale,
        isDarkMode: p.isDarkMode,
      ),
      builder: (_, data, _) {
        final s = AppStrings(data.locale);
        final t = AppThemeColors.of(data.isDarkMode);
        final isBreak = data.sessionType.isBreak;
        final dotColor = switch (data.sessionType) {
          SessionType.focus => data.fruit.accentColor,
          SessionType.shortBreak => Colors.tealAccent,
          SessionType.longBreak => Colors.lightBlueAccent,
        };

        final label = switch (data.sessionType) {
          SessionType.focus => data.taskName.trim().isEmpty
              ? s.defaultFocusLabel
              : data.taskName.trim(),
          SessionType.shortBreak => s.shortBreakPill,
          SessionType.longBreak => s.longBreakPill,
        };

        final filledDots = (data.sessionType == SessionType.longBreak &&
                data.completedCycles > 0 &&
                data.completedCycles % data.cyclesBeforeLongBreak == 0)
            ? data.cyclesBeforeLongBreak
            : data.completedCycles % data.cyclesBeforeLongBreak;

        return Container(
          constraints: BoxConstraints(
            maxWidth: data.widgetSize.pillMaxWidth,
          ),
          padding: EdgeInsets.fromLTRB(
            10,
            5,
            isHovering ? 6 : 10,
            5,
          ),
          decoration: BoxDecoration(
            color: t.pillBg,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: isBreak ? dotColor.withValues(alpha: 0.45) : t.border,
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onPanStart: (_) => provider.startWindowDragging(),
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: t.pillText,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              _CycleDots(
                total: data.cyclesBeforeLongBreak,
                filled: filledDots,
                activeColor: dotColor,
                inactiveColor: t.textSecondary.withValues(alpha: 0.35),
              ),
              AnimatedSize(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOut,
                child: isHovering
                    ? AnimatedOpacity(
                        opacity: isHovering ? 1.0 : 0.0,
                        duration: const Duration(milliseconds: 200),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const SizedBox(width: 6),
                            _MicroActionButton(
                              icon: data.isPaused
                                  ? Icons.play_arrow_rounded
                                  : Icons.pause_rounded,
                              tooltip: data.isPaused
                                  ? s.resumeTooltip
                                  : s.pauseTooltip,
                              theme: t,
                              onTap: provider.togglePause,
                            ),
                            if (isBreak) ...[
                              const SizedBox(width: 4),
                              _MicroActionButton(
                                icon: Icons.skip_next_rounded,
                                tooltip: s.skipBreakTooltip,
                                theme: t,
                                onTap: provider.skipBreak,
                              ),
                            ],
                            const SizedBox(width: 4),
                            _MicroActionButton(
                              icon: Icons.close_rounded,
                              tooltip: s.cancelTooltip,
                              theme: t,
                              onTap: provider.cancelFocus,
                            ),
                          ],
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _CycleDots extends StatelessWidget {
  const _CycleDots({
    required this.total,
    required this.filled,
    required this.activeColor,
    required this.inactiveColor,
  });

  final int total;
  final int filled;
  final Color activeColor;
  final Color inactiveColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(total, (index) {
        final isFilled = index < filled;
        return Container(
          width: 5.5,
          height: 5.5,
          margin: EdgeInsets.only(right: index == total - 1 ? 0 : 3),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isFilled ? activeColor : inactiveColor,
          ),
        );
      }),
    );
  }
}

class _MicroActionButton extends StatelessWidget {
  const _MicroActionButton({
    required this.icon,
    required this.tooltip,
    required this.theme,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final AppThemeColors theme;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: theme.isDark
            ? const Color(0x26FFFFFF)
            : const Color(0x1A1F2421),
        shape: const CircleBorder(),
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: 22,
            height: 22,
            child: Icon(
              icon,
              size: 14,
              color: theme.pillText,
            ),
          ),
        ),
      ),
    );
  }
}
