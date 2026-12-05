import 'dart:convert';
import 'dart:ui';

import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/app_strings.dart';
import '../models/focus_record.dart';
import '../models/fruit_type.dart';
import '../models/widget_size.dart';

/// Persisted Pomodoro statistics, history, and user preferences.
class PomodoroStats {
  const PomodoroStats({
    required this.completedPomodoros,
    required this.totalFocusedMinutes,
    this.lastTaskName = '',
    this.selectedDurationMinutes = 25,
    this.selectedFruit = FruitType.tomato,
    this.shortBreakMinutes = 5,
    this.longBreakMinutes = 15,
    this.cyclesBeforeLongBreak = 4,
    this.autoStartBreaks = true,
    this.autoStartFocus = false,
    this.soundEnabled = true,
    this.widgetSize = WidgetSize.medium,
    this.locale = AppLocale.pt,
    this.isDarkMode = true,
    this.fruitCategories = const {},
    this.focusHistory = const [],
  });

  final int completedPomodoros;
  final int totalFocusedMinutes;
  final String lastTaskName;
  final int selectedDurationMinutes;
  final FruitType selectedFruit;
  final int shortBreakMinutes;
  final int longBreakMinutes;
  final int cyclesBeforeLongBreak;
  final bool autoStartBreaks;
  final bool autoStartFocus;
  final bool soundEnabled;
  final WidgetSize widgetSize;
  final AppLocale locale;
  final bool isDarkMode;
  final Map<String, String> fruitCategories;
  final List<FocusRecord> focusHistory;

  String categoryFor(FruitType fruit, [AppLocale? targetLocale]) {
    final custom = fruitCategories[fruit.id];
    if (custom != null && custom.trim().isNotEmpty) {
      return custom.trim();
    }
    return fruit.defaultCategoryFor(targetLocale ?? locale);
  }

  PomodoroStats copyWith({
    int? completedPomodoros,
    int? totalFocusedMinutes,
    String? lastTaskName,
    int? selectedDurationMinutes,
    FruitType? selectedFruit,
    int? shortBreakMinutes,
    int? longBreakMinutes,
    int? cyclesBeforeLongBreak,
    bool? autoStartBreaks,
    bool? autoStartFocus,
    bool? soundEnabled,
    WidgetSize? widgetSize,
    AppLocale? locale,
    bool? isDarkMode,
    Map<String, String>? fruitCategories,
    List<FocusRecord>? focusHistory,
  }) {
    return PomodoroStats(
      completedPomodoros: completedPomodoros ?? this.completedPomodoros,
      totalFocusedMinutes: totalFocusedMinutes ?? this.totalFocusedMinutes,
      lastTaskName: lastTaskName ?? this.lastTaskName,
      selectedDurationMinutes:
          selectedDurationMinutes ?? this.selectedDurationMinutes,
      selectedFruit: selectedFruit ?? this.selectedFruit,
      shortBreakMinutes: shortBreakMinutes ?? this.shortBreakMinutes,
      longBreakMinutes: longBreakMinutes ?? this.longBreakMinutes,
      cyclesBeforeLongBreak:
          cyclesBeforeLongBreak ?? this.cyclesBeforeLongBreak,
      autoStartBreaks: autoStartBreaks ?? this.autoStartBreaks,
      autoStartFocus: autoStartFocus ?? this.autoStartFocus,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      widgetSize: widgetSize ?? this.widgetSize,
      locale: locale ?? this.locale,
      isDarkMode: isDarkMode ?? this.isDarkMode,
      fruitCategories: fruitCategories ?? this.fruitCategories,
      focusHistory: focusHistory ?? this.focusHistory,
    );
  }
}

/// Manages 100% local persistence via [SharedPreferences].
class StatsService {
  static const _keyCompletedPomodoros = 'completed_pomodoros';
  static const _keyTotalFocusedMinutes = 'total_focused_minutes';
  static const _keyLastTaskName = 'last_task_name';
  static const _keySelectedDuration = 'selected_duration_minutes';
  static const _keySelectedFruit = 'selected_fruit';
  static const _keyShortBreakMinutes = 'short_break_minutes';
  static const _keyLongBreakMinutes = 'long_break_minutes';
  static const _keyCyclesBeforeLongBreak = 'cycles_before_long_break';
  static const _keyAutoStartBreaks = 'auto_start_breaks';
  static const _keyAutoStartFocus = 'auto_start_focus';
  static const _keySoundEnabled = 'sound_enabled';
  static const _keyWidgetSize = 'widget_size';
  static const _keyLocale = 'app_locale';
  static const _keyDarkMode = 'app_dark_mode';
  static const _keyFruitCategories = 'fruit_categories';
  static const _keyFocusHistory = 'focus_history';
  static const _keyWindowPosX = 'window_pos_x';
  static const _keyWindowPosY = 'window_pos_y';

  Future<Offset?> loadWindowPosition() async {
    final prefs = await SharedPreferences.getInstance();
    final x = prefs.getDouble(_keyWindowPosX);
    final y = prefs.getDouble(_keyWindowPosY);
    if (x == null || y == null) return null;
    // Guard against off-screen/negative coordinates from disconnected monitors.
    if (x < 0 || y < 0) return null;
    return Offset(x, y);
  }

  Future<void> saveWindowPosition(Offset position) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_keyWindowPosX, position.dx);
    await prefs.setDouble(_keyWindowPosY, position.dy);
  }

  Future<PomodoroStats> load() async {
    final prefs = await SharedPreferences.getInstance();
    return PomodoroStats(
      completedPomodoros: prefs.getInt(_keyCompletedPomodoros) ?? 0,
      totalFocusedMinutes: prefs.getInt(_keyTotalFocusedMinutes) ?? 0,
      lastTaskName: prefs.getString(_keyLastTaskName) ?? '',
      selectedDurationMinutes: prefs.getInt(_keySelectedDuration) ?? 25,
      selectedFruit: FruitType.fromId(prefs.getString(_keySelectedFruit)),
      shortBreakMinutes: prefs.getInt(_keyShortBreakMinutes) ?? 5,
      longBreakMinutes: prefs.getInt(_keyLongBreakMinutes) ?? 15,
      cyclesBeforeLongBreak: prefs.getInt(_keyCyclesBeforeLongBreak) ?? 4,
      autoStartBreaks: prefs.getBool(_keyAutoStartBreaks) ?? true,
      autoStartFocus: prefs.getBool(_keyAutoStartFocus) ?? false,
      soundEnabled: prefs.getBool(_keySoundEnabled) ?? true,
      widgetSize: WidgetSize.fromId(prefs.getString(_keyWidgetSize)),
      locale: AppLocale.fromCode(prefs.getString(_keyLocale)),
      isDarkMode: prefs.getBool(_keyDarkMode) ?? true,
      fruitCategories: _decodeCategories(prefs.getString(_keyFruitCategories)),
      focusHistory: _decodeHistory(prefs.getString(_keyFocusHistory)),
    );
  }

  Map<String, String> _decodeCategories(String? raw) {
    if (raw == null || raw.isEmpty) return const {};
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return decoded.map(
        (key, value) => MapEntry(key, value?.toString() ?? ''),
      );
    } catch (_) {
      return const {};
    }
  }

  List<FocusRecord> _decodeHistory(String? raw) {
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(FocusRecord.fromJson)
          .toList();
    } catch (_) {
      return const [];
    }
  }

  Future<PomodoroStats> recordCompletedSession({
    required int durationMinutes,
    required String taskName,
    required FruitType fruit,
    required String category,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final nextPomodoros = (prefs.getInt(_keyCompletedPomodoros) ?? 0) + 1;
    final nextMinutes =
        (prefs.getInt(_keyTotalFocusedMinutes) ?? 0) + durationMinutes;

    final existingHistory = _decodeHistory(prefs.getString(_keyFocusHistory));
    final trimmedTask = taskName.trim();
    final record = FocusRecord(
      taskName: trimmedTask.isEmpty ? 'Foco sem título' : trimmedTask,
      durationMinutes: durationMinutes,
      fruitName: fruit.id,
      category: category.trim().isEmpty ? fruit.defaultCategory : category.trim(),
      completedAt: DateTime.now(),
    );
    final updatedHistory = [record, ...existingHistory];

    await prefs.setInt(_keyCompletedPomodoros, nextPomodoros);
    await prefs.setInt(_keyTotalFocusedMinutes, nextMinutes);
    await prefs.setString(
      _keyFocusHistory,
      jsonEncode(updatedHistory.map((r) => r.toJson()).toList()),
    );

    return (await load()).copyWith(
      completedPomodoros: nextPomodoros,
      totalFocusedMinutes: nextMinutes,
      focusHistory: updatedHistory,
    );
  }

  Future<PomodoroStats> clearHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyFocusHistory);
    return (await load()).copyWith(focusHistory: const []);
  }

  Future<void> saveFruitCategory(FruitType fruit, String category) async {
    final prefs = await SharedPreferences.getInstance();
    final current = Map<String, String>.from(
      _decodeCategories(prefs.getString(_keyFruitCategories)),
    );
    final trimmed = category.trim();
    if (trimmed.isEmpty) {
      current.remove(fruit.id);
    } else {
      current[fruit.id] = trimmed;
    }
    await prefs.setString(_keyFruitCategories, jsonEncode(current));
  }

  Future<void> savePreferences({
    required String taskName,
    required int durationMinutes,
    required FruitType fruit,
    int? shortBreakMinutes,
    int? longBreakMinutes,
    int? cyclesBeforeLongBreak,
    bool? autoStartBreaks,
    bool? autoStartFocus,
    bool? soundEnabled,
    WidgetSize? widgetSize,
    AppLocale? locale,
    bool? isDarkMode,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyLastTaskName, taskName);
    await prefs.setInt(_keySelectedDuration, durationMinutes);
    await prefs.setString(_keySelectedFruit, fruit.id);
    if (shortBreakMinutes != null) {
      await prefs.setInt(_keyShortBreakMinutes, shortBreakMinutes);
    }
    if (longBreakMinutes != null) {
      await prefs.setInt(_keyLongBreakMinutes, longBreakMinutes);
    }
    if (cyclesBeforeLongBreak != null) {
      await prefs.setInt(_keyCyclesBeforeLongBreak, cyclesBeforeLongBreak);
    }
    if (autoStartBreaks != null) {
      await prefs.setBool(_keyAutoStartBreaks, autoStartBreaks);
    }
    if (autoStartFocus != null) {
      await prefs.setBool(_keyAutoStartFocus, autoStartFocus);
    }
    if (soundEnabled != null) {
      await prefs.setBool(_keySoundEnabled, soundEnabled);
    }
    if (widgetSize != null) {
      await prefs.setString(_keyWidgetSize, widgetSize.id);
    }
    if (locale != null) {
      await prefs.setString(_keyLocale, locale.code);
    }
    if (isDarkMode != null) {
      await prefs.setBool(_keyDarkMode, isDarkMode);
    }
  }
}
