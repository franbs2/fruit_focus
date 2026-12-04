// window_manager 0.7.x exposes the classic `windowManager` API via legacy.dart.
// ignore_for_file: deprecated_member_use

import 'package:material_ui/material_ui.dart';
import 'package:window_manager/legacy.dart';

import '../models/widget_size.dart';

/// Abstracts desktop window transitions between State A (normal setup window)
/// and State B (compact, transparent, always-on-top floating widget).
class WindowService {
  static const Size normalSize = Size(420, 745);

  Future<void> initialize() async {
    await windowManager.ensureInitialized();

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
      await windowManager.setAsFrameless();
      await windowManager.setBackgroundColor(Colors.transparent);
      await windowManager.setMinimumSize(normalSize);
      await windowManager.setMaximumSize(normalSize);
      await windowManager.setResizable(false);
      await windowManager.show();
      await windowManager.focus();
    });
  }

  Future<void> hide() => windowManager.hide();

  Future<void> show() => windowManager.show();

  Future<void> resizeToFloatingMode({
    WidgetSize widgetSize = WidgetSize.medium,
  }) async {
    final floatingSize = widgetSize.windowSize;
    await windowManager.setBackgroundColor(Colors.transparent);
    await windowManager.setMinimumSize(floatingSize);
    await windowManager.setMaximumSize(floatingSize);
    await windowManager.setSize(floatingSize);
    await windowManager.setAlwaysOnTop(true);
    await windowManager.setHasShadow(false);
  }

  Future<void> resizeToNormalMode() async {
    await windowManager.setAlwaysOnTop(false);
    await windowManager.setHasShadow(true);
    await windowManager.setBackgroundColor(Colors.transparent);
    await windowManager.setMinimumSize(normalSize);
    await windowManager.setMaximumSize(normalSize);
    await windowManager.setSize(normalSize);
    await windowManager.center();
  }

  Future<void> startDragging() => windowManager.startDragging();

  Future<void> close() => windowManager.close();
}
