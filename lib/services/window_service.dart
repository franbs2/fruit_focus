// window_manager 0.7.x exposes the classic `windowManager` API via legacy.dart.
// ignore_for_file: deprecated_member_use

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:window_manager/legacy.dart';

import '../models/widget_size.dart';
import 'stats_service.dart';

/// Abstracts desktop window transitions between State A (normal setup window)
/// and State B (compact, transparent, always-on-top floating widget).
/// Also persists the user's last dragged window position via [WindowListener].
class WindowService with WindowListener {
  WindowService({StatsService? statsService})
      : _statsService = statsService ?? StatsService();

  static const Size normalSize = Size(460, 520);

  final StatsService _statsService;
  bool _isProgrammaticMove = false;
  Timer? _savePositionDebounce;

  Future<void> initialize() async {
    await windowManager.ensureInitialized();
    final savedPosition = await _statsService.loadWindowPosition();

    const windowOptions = WindowOptions(
      size: normalSize,
      minimumSize: normalSize,
      maximumSize: normalSize,
      center: true,
      backgroundColor: Colors.transparent,
      skipTaskbar: false,
      titleBarStyle: TitleBarStyle.hidden,
      title: 'Fruit Focus',
    );

    await windowManager.waitUntilReadyToShow(windowOptions, () async {
      _isProgrammaticMove = true;
      await windowManager.setAsFrameless();
      await windowManager.setBackgroundColor(Colors.transparent);
      await windowManager.setHasShadow(false);
      await windowManager.setAlwaysOnTop(true);
      await windowManager.setMinimumSize(normalSize);
      await windowManager.setMaximumSize(normalSize);
      await windowManager.setSize(normalSize);
      await windowManager.setResizable(false);
      if (savedPosition != null) {
        await windowManager.setPosition(savedPosition);
      } else {
        await windowManager.center();
      }
      // Allow X11/GTK compositor to apply transparent geometry before showing.
      await Future<void>.delayed(const Duration(milliseconds: 50));
      await windowManager.show();
      // Re-apply after show() because X11/Cinnamon may ignore keep-above pre-map.
      await windowManager.setAlwaysOnTop(true);
      await windowManager.focus();
      _isProgrammaticMove = false;
      windowManager.addListener(this);
    });
  }

  @override
  void onWindowBlur() {
    unawaited(windowManager.setAlwaysOnTop(true));
  }

  @override
  void onWindowMoved() {
    if (_isProgrammaticMove) return;
    _savePositionDebounce?.cancel();
    _savePositionDebounce = Timer(const Duration(milliseconds: 250), () async {
      final pos = await windowManager.getPosition();
      await _statsService.saveWindowPosition(pos);
    });
  }

  Future<void> hide() => windowManager.hide();

  Future<void> show() => windowManager.show();

  Future<void> resizeToFloatingMode({
    WidgetSize widgetSize = WidgetSize.medium,
  }) async {
    _isProgrammaticMove = true;
    final floatingSize = widgetSize.windowSize;
    await windowManager.setBackgroundColor(Colors.transparent);
    await windowManager.setMinimumSize(floatingSize);
    await windowManager.setMaximumSize(floatingSize);
    await windowManager.setSize(floatingSize);
    await windowManager.setHasShadow(false);
    await windowManager.setAlwaysOnTop(true);
    _isProgrammaticMove = false;
  }

  Future<void> resizeToNormalMode() async {
    _isProgrammaticMove = true;
    final savedPosition = await _statsService.loadWindowPosition();
    await windowManager.setHasShadow(false);
    await windowManager.setBackgroundColor(Colors.transparent);
    await windowManager.setMinimumSize(normalSize);
    await windowManager.setMaximumSize(normalSize);
    await windowManager.setSize(normalSize);
    if (savedPosition != null) {
      await windowManager.setPosition(savedPosition);
    } else {
      await windowManager.center();
    }
    await windowManager.setAlwaysOnTop(true);
    _isProgrammaticMove = false;
  }

  Future<void> startDragging() => windowManager.startDragging();

  Future<void> close() => windowManager.close();
}
