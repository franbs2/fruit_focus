import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../l10n/app_strings.dart';
import '../models/focus_record.dart';
import '../models/fruit_type.dart';
import '../models/session_type.dart';
import '../models/widget_size.dart';
import '../services/notification_service.dart';
import '../services/stats_service.dart';
import '../services/window_service.dart';

/// Centralizes timer state, local persistence, and flicker-free window
/// transitions for Fruit Focus.
class PomodoroProvider extends ChangeNotifier {
  PomodoroProvider({
    WindowService? windowService,
    StatsService? statsService,
    NotificationService? notificationService,
  })  : _windowService = windowService ?? WindowService(),
        _statsService = statsService ?? StatsService(),
        _notificationService =
            notificationService ?? const NotificationService();

  final WindowService _windowService;
  final StatsService _statsService;
  final NotificationService _notificationService;

  PomodoroStats _stats = const PomodoroStats(
    completedPomodoros: 0,
    totalFocusedMinutes: 0,
  );
  int _selectedMinutes = 25;
  FruitType _selectedFruit = FruitType.tomato;
  int _shortBreakMinutes = 5;
  int _longBreakMinutes = 15;
  int _cyclesBeforeLongBreak = 4;
  bool _autoStartBreaks = true;
  bool _autoStartFocus = false;
  bool _isMuted = false;
  WidgetSize _widgetSize = WidgetSize.medium;
  AppLocale _locale = AppLocale.pt;
  bool _isDarkMode = true;
  String _taskName = '';

  SessionType _sessionType = SessionType.focus;
  int _completedCyclesInSession = 0;

  bool _isFloatingMode = false;
  bool _isTransitioning = false;
  bool _isPaused = false;
  int _totalMillis = 25 * 60 * 1000;
  int _remainingMillis = 25 * 60 * 1000;
  Timer? _tickTimer;
  bool _disposed = false;

  // --- Getters ---
  PomodoroStats get stats => _stats;
  List<FocusRecord> get focusHistory => _stats.focusHistory;
  int get selectedMinutes => _selectedMinutes;
  FruitType get selectedFruit => _selectedFruit;
  int get shortBreakMinutes => _shortBreakMinutes;
  int get longBreakMinutes => _longBreakMinutes;
  int get cyclesBeforeLongBreak => _cyclesBeforeLongBreak;
  bool get autoStartBreaks => _autoStartBreaks;
  bool get autoStartFocus => _autoStartFocus;
  bool get isMuted => _isMuted;
  bool get soundEnabled => !_isMuted;
  WidgetSize get widgetSize => _widgetSize;
  AppLocale get locale => _locale;
  String get localeCode => _locale.code;
  bool get isDarkMode => _isDarkMode;
  AppStrings get strings => AppStrings(_locale);
  String get taskName => _taskName;

  SessionType get sessionType => _sessionType;
  int get completedCyclesInSession => _completedCyclesInSession;
  bool get isFloatingMode => _isFloatingMode;
  bool get isTransitioning => _isTransitioning;
  bool get isPaused => _isPaused;
  bool get isRunning => _isFloatingMode && !_isPaused;

  int get secondsRemaining => (_remainingMillis / 1000).ceil();
  double get progress =>
      _totalMillis > 0 ? (_remainingMillis / _totalMillis).clamp(0.0, 1.0) : 0.0;

  String categoryFor(FruitType fruit) => _stats.categoryFor(fruit, _locale);

  Future<void> init() async {
    final loaded = await _statsService.load();
    if (_disposed) return;

    _stats = loaded;
    _selectedMinutes = loaded.selectedDurationMinutes;
    _selectedFruit = loaded.selectedFruit;
    _shortBreakMinutes = loaded.shortBreakMinutes;
    _longBreakMinutes = loaded.longBreakMinutes;
    _cyclesBeforeLongBreak = loaded.cyclesBeforeLongBreak;
    _autoStartBreaks = loaded.autoStartBreaks;
    _autoStartFocus = loaded.autoStartFocus;
    _isMuted = !loaded.soundEnabled;
    _widgetSize = loaded.widgetSize;
    _locale = loaded.locale;
    _isDarkMode = loaded.isDarkMode;
    _taskName = loaded.lastTaskName;
    _totalMillis = _selectedMinutes * 60 * 1000;
    _remainingMillis = _totalMillis;
    notifyListeners();
  }

  void setTaskName(String value) {
    _taskName = value;
  }

  void selectMinutes(int minutes) {
    _selectedMinutes = minutes;
    notifyListeners();
    _savePreferences();
  }

  void selectFruit(FruitType fruit) {
    _selectedFruit = fruit;
    notifyListeners();
    _savePreferences();
  }

  void selectShortBreak(int minutes) {
    _shortBreakMinutes = minutes;
    notifyListeners();
    _savePreferences();
  }

  void selectLongBreak(int minutes) {
    _longBreakMinutes = minutes;
    notifyListeners();
    _savePreferences();
  }

  void selectCycles(int cycles) {
    _cyclesBeforeLongBreak = cycles;
    notifyListeners();
    _savePreferences();
  }

  void toggleAutoStartBreaks(bool value) {
    _autoStartBreaks = value;
    notifyListeners();
    _savePreferences();
  }

  void toggleAutoStartFocus(bool value) {
    _autoStartFocus = value;
    notifyListeners();
    _savePreferences();
  }

  void toggleMute() {
    _isMuted = !_isMuted;
    notifyListeners();
    _savePreferences();
  }

  void selectWidgetSize(WidgetSize size) {
    _widgetSize = size;
    notifyListeners();
    _savePreferences();
  }

  void toggleLocale() {
    setLocale(_locale == AppLocale.pt ? AppLocale.en : AppLocale.pt);
  }

  void setLocale(AppLocale next) {
    if (_locale == next) return;
    _locale = next;
    notifyListeners();
    _savePreferences();
  }

  void setDarkMode(bool value) {
    if (_isDarkMode == value) return;
    _isDarkMode = value;
    notifyListeners();
    _savePreferences();
  }

  void toggleDarkMode() => setDarkMode(!_isDarkMode);

  Future<void> editFruitCategory(FruitType fruit, String newCategory) async {
    await _statsService.saveFruitCategory(fruit, newCategory);
    final updated = await _statsService.load();
    if (_disposed) return;
    _stats = updated;
    notifyListeners();
  }

  Future<void> clearHistory() async {
    final updated = await _statsService.clearHistory();
    if (_disposed) return;
    _stats = updated;
    notifyListeners();
  }

  Future<void> _savePreferences() {
    return _statsService.savePreferences(
      taskName: _taskName.trim(),
      durationMinutes: _selectedMinutes,
      fruit: _selectedFruit,
      shortBreakMinutes: _shortBreakMinutes,
      longBreakMinutes: _longBreakMinutes,
      cyclesBeforeLongBreak: _cyclesBeforeLongBreak,
      autoStartBreaks: _autoStartBreaks,
      autoStartFocus: _autoStartFocus,
      soundEnabled: !_isMuted,
      widgetSize: _widgetSize,
      locale: _locale,
      isDarkMode: _isDarkMode,
    );
  }

  // --- Timer & Window Transitions ---

  Future<void> _flushFrame() async {
    if (!WidgetsBinding.instance.hasScheduledFrame) {
      WidgetsBinding.instance.scheduleFrame();
    }
    await WidgetsBinding.instance.endOfFrame
        .timeout(const Duration(milliseconds: 50), onTimeout: () {});
  }

  Future<void> startFocus() async {
    if (_isTransitioning) return;

    final durationMillis = _selectedMinutes * 60 * 1000;
    _sessionType = SessionType.focus;
    _completedCyclesInSession = 0;
    _totalMillis = durationMillis;
    _remainingMillis = durationMillis;
    _isPaused = false;
    _isFloatingMode = true;
    _isTransitioning = true;
    notifyListeners();

    await _savePreferences();
    await _flushFrame();
    if (_disposed) return;

    await _windowService.hide();
    await _windowService.resizeToFloatingMode(widgetSize: _widgetSize);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    if (_disposed) return;

    _isTransitioning = false;
    notifyListeners();

    await _flushFrame();
    if (_disposed) return;

    await _windowService.show();
    _startTicker();
  }

  Future<void> cancelFocus() async {
    if (_isTransitioning) return;

    _tickTimer?.cancel();
    _isTransitioning = true;
    _isFloatingMode = false;
    notifyListeners();

    await _flushFrame();
    if (_disposed) return;

    await _windowService.hide();
    await _windowService.resizeToNormalMode();
    await Future<void>.delayed(const Duration(milliseconds: 50));
    if (_disposed) return;

    _sessionType = SessionType.focus;
    _completedCyclesInSession = 0;
    _isPaused = false;
    _isTransitioning = false;
    notifyListeners();

    await _flushFrame();
    if (_disposed) return;

    await _windowService.show();
  }

  void togglePause() {
    if (_isTransitioning || !_isFloatingMode) return;
    _isPaused = !_isPaused;
    notifyListeners();
    if (!_isPaused && (_tickTimer == null || !_tickTimer!.isActive)) {
      _startTicker();
    }
  }

  void skipBreak() {
    if (_isTransitioning || !_sessionType.isBreak) return;
    _transitionToPhase(
      SessionType.focus,
      _selectedMinutes,
      autoStart: _autoStartFocus,
    );
  }

  void _startTicker() {
    _tickTimer?.cancel();
    const tickInterval = Duration(milliseconds: 200);
    _tickTimer = Timer.periodic(tickInterval, (timer) {
      if (_disposed) {
        timer.cancel();
        return;
      }
      if (_isPaused) return;

      final nextMillis = _remainingMillis - tickInterval.inMilliseconds;
      if (nextMillis <= 0) {
        timer.cancel();
        _completeCurrentPhase();
      } else {
        _remainingMillis = nextMillis;
        notifyListeners();
      }
    });
  }

  Future<void> _completeCurrentPhase() async {
    final completedPhase = _sessionType;
    final completedDuration = completedPhase == SessionType.focus
        ? _selectedMinutes
        : (completedPhase == SessionType.longBreak
            ? _longBreakMinutes
            : _shortBreakMinutes);

    unawaited(
      _notificationService.notifyPhaseCompleted(
        completedPhase: completedPhase,
        durationMinutes: completedDuration,
        taskName: _taskName,
        soundEnabled: !_isMuted,
        locale: _locale,
      ),
    );

    if (completedPhase == SessionType.focus) {
      final updatedStats = await _statsService.recordCompletedSession(
        durationMinutes: _selectedMinutes,
        taskName: _taskName,
        fruit: _selectedFruit,
        category: categoryFor(_selectedFruit),
      );
      if (_disposed) return;

      final nextCycles = _completedCyclesInSession + 1;
      final nextType = (nextCycles % _cyclesBeforeLongBreak == 0)
          ? SessionType.longBreak
          : SessionType.shortBreak;
      final nextMinutes = nextType == SessionType.longBreak
          ? _longBreakMinutes
          : _shortBreakMinutes;

      _stats = updatedStats;
      _completedCyclesInSession = nextCycles;
      _transitionToPhase(
        nextType,
        nextMinutes,
        autoStart: _autoStartBreaks,
      );
    } else {
      _transitionToPhase(
        SessionType.focus,
        _selectedMinutes,
        autoStart: _autoStartFocus,
      );
    }
  }

  void _transitionToPhase(
    SessionType type,
    int minutes, {
    required bool autoStart,
  }) {
    _tickTimer?.cancel();
    final durationMillis = minutes * 60 * 1000;
    _sessionType = type;
    _totalMillis = durationMillis;
    _remainingMillis = durationMillis;
    _isPaused = !autoStart;
    notifyListeners();

    if (autoStart) {
      _startTicker();
    }
  }

  Future<void> startWindowDragging() => _windowService.startDragging();

  Future<void> closeWindow() => _windowService.close();

  @override
  void dispose() {
    _disposed = true;
    _tickTimer?.cancel();
    super.dispose();
  }
}
