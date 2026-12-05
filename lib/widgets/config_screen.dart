import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../l10n/app_strings.dart';
import '../models/fruit_type.dart';
import '../models/widget_size.dart';
import '../providers/pomodoro_provider.dart';
import '../theme/app_theme.dart';
import 'sliced_fruit_painter.dart';
import 'stats_tab.dart';

/// State A: Frameless normal window (460x520) with 3 compact tabs:
/// Timer, Frutas (6x3 grid for 18 fruits), and Estatísticas.
class ConfigScreen extends StatefulWidget {
  const ConfigScreen({super.key});

  static const List<int> durationOptions = [15, 25, 45, 60];
  static const List<int> shortBreakOptions = [3, 5, 10, 15];
  static const List<int> longBreakOptions = [10, 15, 20, 30];
  static const List<int> cycleOptions = [2, 3, 4, 5];

  @override
  State<ConfigScreen> createState() => _ConfigScreenState();
}

class _ConfigScreenState extends State<ConfigScreen> {
  late final TextEditingController _taskController;
  late final TextEditingController _categoryController;
  int _selectedTabIndex = 0;
  bool _syncedInitialTask = false;
  FruitType? _lastSyncedFruit;
  AppLocale? _lastSyncedLocale;

  @override
  void initState() {
    super.initState();
    final provider = context.read<PomodoroProvider>();
    _taskController = TextEditingController(text: provider.taskName);
    _categoryController = TextEditingController(
      text: provider.categoryFor(provider.selectedFruit),
    );
    _lastSyncedFruit = provider.selectedFruit;
    _lastSyncedLocale = provider.locale;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final provider = context.watch<PomodoroProvider>();
    if (!_syncedInitialTask &&
        _taskController.text.isEmpty &&
        provider.taskName.isNotEmpty) {
      _taskController.text = provider.taskName;
      _syncedInitialTask = true;
    }
    if (_lastSyncedFruit != provider.selectedFruit ||
        _lastSyncedLocale != provider.locale) {
      _lastSyncedFruit = provider.selectedFruit;
      _lastSyncedLocale = provider.locale;
      _categoryController.text = provider.categoryFor(provider.selectedFruit);
    }
  }

  @override
  void dispose() {
    _taskController.dispose();
    _categoryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final accent = context.select<PomodoroProvider, Color>(
      (p) => p.selectedFruit.accentColor,
    );
    final locale = context.select<PomodoroProvider, AppLocale>((p) => p.locale);
    final isDarkMode = context.select<PomodoroProvider, bool>(
      (p) => p.isDarkMode,
    );
    final s = AppStrings(locale);
    final t = AppThemeColors.of(isDarkMode);

    return Container(
      decoration: BoxDecoration(
        color: t.windowBg,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: t.border, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDarkMode ? 0.40 : 0.12),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Column(
          children: [
            const _TopBar(),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: _PillTabSelector(
                selectedIndex: _selectedTabIndex,
                accentColor: accent,
                theme: t,
                timerLabel: s.tabTimer,
                fruitsLabel: s.tabFruits,
                statsLabel: s.tabStats,
                onSelect: (index) => setState(() => _selectedTabIndex = index),
              ),
            ),
            Expanded(
              child: switch (_selectedTabIndex) {
                0 => _buildTimerTab(context, accent, locale, s, t),
                1 => _buildFruitsTab(context, accent, locale, s, t),
                _ => const StatsTab(),
              },
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // TAB 1: TIMER
  // ---------------------------------------------------------------------------
  Widget _buildTimerTab(
    BuildContext context,
    Color accent,
    AppLocale locale,
    AppStrings s,
    AppThemeColors t,
  ) {
    final provider = context.read<PomodoroProvider>();

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 2, 20, 14),
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  TextField(
                    controller: _taskController,
                    onChanged: provider.setTaskName,
                    style: TextStyle(
                      color: t.textPrimary,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w500,
                    ),
                    decoration: InputDecoration(
                      hintText: s.taskHint,
                      hintStyle: TextStyle(
                        color: t.textSecondary,
                        fontSize: 13.5,
                      ),
                      prefixIcon: Icon(
                        Icons.edit_note_rounded,
                        color: accent,
                        size: 20,
                      ),
                      filled: true,
                      fillColor: t.inputBg,
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 9,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: t.border),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: t.border),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: accent, width: 1.5),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Selector<PomodoroProvider, int>(
                    selector: (_, p) => p.selectedMinutes,
                    builder: (_, selectedMinutes, _) => _ChipSelectorRow(
                      title: s.focusDuration,
                      options: ConfigScreen.durationOptions,
                      selected: selectedMinutes,
                      suffix: ' min',
                      accentColor: accent,
                      theme: t,
                      onSelect: provider.selectMinutes,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Selector<PomodoroProvider, int>(
                    selector: (_, p) => p.shortBreakMinutes,
                    builder: (_, shortBreakMinutes, _) => _ChipSelectorRow(
                      title: s.shortBreak,
                      options: ConfigScreen.shortBreakOptions,
                      selected: shortBreakMinutes,
                      suffix: ' min',
                      accentColor: const Color(0xFF26A69A),
                      theme: t,
                      onSelect: provider.selectShortBreak,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Selector<PomodoroProvider, int>(
                    selector: (_, p) => p.longBreakMinutes,
                    builder: (_, longBreakMinutes, _) => _ChipSelectorRow(
                      title: s.longBreak,
                      options: ConfigScreen.longBreakOptions,
                      selected: longBreakMinutes,
                      suffix: ' min',
                      accentColor: const Color(0xFF29B6F6),
                      theme: t,
                      onSelect: provider.selectLongBreak,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Selector<PomodoroProvider, int>(
                    selector: (_, p) => p.cyclesBeforeLongBreak,
                    builder: (_, cycles, _) => _ChipSelectorRow(
                      title: s.cyclesUntilLong,
                      options: ConfigScreen.cycleOptions,
                      selected: cycles,
                      suffix: 'x',
                      accentColor: accent,
                      theme: t,
                      onSelect: provider.selectCycles,
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      runSpacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Selector<PomodoroProvider, WidgetSize>(
                          selector: (_, p) => p.widgetSize,
                          builder: (_, widgetSize, _) => _WidgetSizeSelector(
                            label: s.widgetSizeLabel,
                            selectedSize: widgetSize,
                            accentColor: accent,
                            theme: t,
                            onSelect: provider.selectWidgetSize,
                          ),
                        ),
                        Selector<PomodoroProvider, bool>(
                          selector: (_, p) => p.autoStartBreaks,
                          builder: (_, autoStartBreaks, _) => Container(
                            height: 30,
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            decoration: BoxDecoration(
                              color: t.cardBg,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: t.border),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  s.autoBreaks,
                                  style: TextStyle(
                                    color: t.textSecondary,
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(width: 2),
                                SizedBox(
                                  width: 40,
                                  height: 24,
                                  child: Transform.scale(
                                    scale: 0.70,
                                    child: Switch(
                                      value: autoStartBreaks,
                                      onChanged: provider.toggleAutoStartBreaks,
                                      activeThumbColor: const Color(0xFF26A69A),
                                      materialTapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      runSpacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        _SegmentedAppearanceToggle(
                          label: s.themeLabel,
                          leftText: s.lightLabel,
                          rightText: s.darkLabel,
                          isRightSelected: t.isDark,
                          accentColor: accent,
                          theme: t,
                          onSelectLeft: () => provider.setDarkMode(false),
                          onSelectRight: () => provider.setDarkMode(true),
                        ),
                        _SegmentedAppearanceToggle(
                          label: s.languageLabel,
                          leftText: 'PT',
                          rightText: 'EN',
                          isRightSelected: locale == AppLocale.en,
                          accentColor: accent,
                          theme: t,
                          onSelectLeft: () => provider.setLocale(AppLocale.pt),
                          onSelectRight: () => provider.setLocale(AppLocale.en),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 42,
            child: ElevatedButton.icon(
              onPressed: provider.startFocus,
              icon: const Icon(Icons.play_arrow_rounded, size: 22),
              label: Text(
                s.startFocus,
                style: const TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.3,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: accent,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // TAB 2: FRUTAS (6x3 Grid for 18 fruits + active fruit category editor)
  // ---------------------------------------------------------------------------
  Widget _buildFruitsTab(
    BuildContext context,
    Color accent,
    AppLocale locale,
    AppStrings s,
    AppThemeColors t,
  ) {
    final provider = context.read<PomodoroProvider>();

    return Selector<PomodoroProvider, FruitType>(
      selector: (_, p) => p.selectedFruit,
      builder: (context, activeFruit, _) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 14),
          child: Column(
            children: [
              // Compact top card: active fruit + editable category/task label.
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: t.cardBg,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: t.border),
                ),
                child: Row(
                  children: [
                    SizedBox(
                      width: 42,
                      height: 42,
                      child: CustomPaint(
                        painter: SlicedFruitPainter(
                          fruit: activeFruit,
                          progress: 1.0,
                          showProgressRing: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${s.activeFruitLabel}: ${activeFruit.labelFor(locale)}',
                            style: TextStyle(
                              color: t.textPrimary,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          TextField(
                            controller: _categoryController,
                            onSubmitted: (val) =>
                                provider.editFruitCategory(activeFruit, val),
                            onChanged: (val) =>
                                provider.editFruitCategory(activeFruit, val),
                            style: TextStyle(
                              color: t.textPrimary,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w500,
                            ),
                            decoration: InputDecoration(
                              hintText: s.fruitCategoryLabel,
                              hintStyle: TextStyle(
                                color: t.textSecondary,
                                fontSize: 12,
                              ),
                              filled: true,
                              fillColor: t.inputBg,
                              isDense: true,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 7,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(9),
                                borderSide: BorderSide(color: t.border),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(9),
                                borderSide: BorderSide(color: t.border),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(9),
                                borderSide: BorderSide(
                                  color: activeFruit.accentColor,
                                  width: 1.5,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              // 6-column GridView (3 exact rows for all 18 fruits).
              Expanded(
                child: GridView.builder(
                  itemCount: FruitType.values.length,
                  padding: EdgeInsets.zero,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 6,
                    crossAxisSpacing: 6,
                    mainAxisSpacing: 6,
                    childAspectRatio: 0.85,
                  ),
                  itemBuilder: (context, index) {
                    final fruit = FruitType.values[index];
                    final isSelected = fruit == activeFruit;
                    return _FruitThumbnail(
                      fruit: fruit,
                      label: fruit.labelFor(locale),
                      selected: isSelected,
                      theme: t,
                      onTap: () => provider.selectFruit(fruit),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar();

  @override
  Widget build(BuildContext context) {
    final provider = context.read<PomodoroProvider>();

    return Selector<
        PomodoroProvider,
        ({
          Color accentColor,
          bool isMuted,
          AppLocale locale,
          bool isDarkMode,
        })>(
      selector: (_, p) => (
        accentColor: p.selectedFruit.accentColor,
        isMuted: p.isMuted,
        locale: p.locale,
        isDarkMode: p.isDarkMode,
      ),
      builder: (_, data, _) {
        final s = AppStrings(data.locale);
        final t = AppThemeColors.of(data.isDarkMode);
        return GestureDetector(
          behavior: HitTestBehavior.translucent,
          onPanStart: (_) => provider.startWindowDragging(),
          child: Container(
            height: 40,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Container(
                  width: 9,
                  height: 9,
                  decoration: BoxDecoration(
                    color: data.accentColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'Fruit Focus',
                  style: TextStyle(
                    color: t.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.2,
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: provider.toggleMute,
                  tooltip: data.isMuted ? s.soundOffTooltip : s.soundOnTooltip,
                  splashRadius: 16,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                  icon: Icon(
                    data.isMuted
                        ? Icons.volume_off_rounded
                        : Icons.volume_up_rounded,
                    size: 17,
                    color: data.isMuted ? t.textSecondary : data.accentColor,
                  ),
                ),
                const SizedBox(width: 4),
                IconButton(
                  onPressed: provider.closeWindow,
                  tooltip: s.closeTooltip,
                  splashRadius: 16,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                  icon: Icon(
                    Icons.close_rounded,
                    size: 18,
                    color: t.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _SegmentedAppearanceToggle extends StatelessWidget {
  const _SegmentedAppearanceToggle({
    required this.label,
    required this.leftText,
    required this.rightText,
    required this.isRightSelected,
    required this.accentColor,
    required this.theme,
    required this.onSelectLeft,
    required this.onSelectRight,
  });

  final String label;
  final String leftText;
  final String rightText;
  final bool isRightSelected;
  final Color accentColor;
  final AppThemeColors theme;
  final VoidCallback onSelectLeft;
  final VoidCallback onSelectRight;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 30,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        color: theme.cardBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: theme.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              color: theme.textSecondary,
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 4),
          _MiniSegOption(
            text: leftText,
            selected: !isRightSelected,
            accentColor: accentColor,
            theme: theme,
            onTap: onSelectLeft,
          ),
          const SizedBox(width: 3),
          _MiniSegOption(
            text: rightText,
            selected: isRightSelected,
            accentColor: accentColor,
            theme: theme,
            onTap: onSelectRight,
          ),
        ],
      ),
    );
  }
}

class _MiniSegOption extends StatelessWidget {
  const _MiniSegOption({
    required this.text,
    required this.selected,
    required this.accentColor,
    required this.theme,
    required this.onTap,
  });

  final String text;
  final bool selected;
  final Color accentColor;
  final AppThemeColors theme;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
        decoration: BoxDecoration(
          color: selected ? accentColor.withValues(alpha: 0.22) : theme.inputBg,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: selected ? accentColor : theme.border,
          ),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: selected ? theme.textPrimary : theme.textSecondary,
            fontSize: 10,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

class _WidgetSizeSelector extends StatelessWidget {
  const _WidgetSizeSelector({
    required this.label,
    required this.selectedSize,
    required this.accentColor,
    required this.theme,
    required this.onSelect,
  });

  final String label;
  final WidgetSize selectedSize;
  final Color accentColor;
  final AppThemeColors theme;
  final ValueChanged<WidgetSize> onSelect;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 30,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: theme.cardBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: theme.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              color: theme.textSecondary,
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 6),
          ...WidgetSize.values.map((size) {
            final isSelected = size == selectedSize;
            return Padding(
              padding: EdgeInsets.only(
                right: size == WidgetSize.values.last ? 0 : 4,
              ),
              child: GestureDetector(
                onTap: () => onSelect(size),
                child: Container(
                  width: 24,
                  height: 20,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? accentColor.withValues(alpha: 0.25)
                        : theme.inputBg,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: isSelected ? accentColor : theme.border,
                    ),
                  ),
                  child: Text(
                    size.label,
                    style: TextStyle(
                      color: isSelected ? theme.textPrimary : theme.textSecondary,
                      fontSize: 10,
                      fontWeight:
                          isSelected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _PillTabSelector extends StatelessWidget {
  const _PillTabSelector({
    required this.selectedIndex,
    required this.accentColor,
    required this.theme,
    required this.timerLabel,
    required this.fruitsLabel,
    required this.statsLabel,
    required this.onSelect,
  });

  final int selectedIndex;
  final Color accentColor;
  final AppThemeColors theme;
  final String timerLabel;
  final String fruitsLabel;
  final String statsLabel;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 34,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: theme.cardBg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: theme.border),
      ),
      child: Row(
        children: [
          _TabPill(
            label: timerLabel,
            icon: Icons.timer_outlined,
            selected: selectedIndex == 0,
            accentColor: accentColor,
            theme: theme,
            onTap: () => onSelect(0),
          ),
          _TabPill(
            label: fruitsLabel,
            icon: Icons.grid_view_rounded,
            selected: selectedIndex == 1,
            accentColor: accentColor,
            theme: theme,
            onTap: () => onSelect(1),
          ),
          _TabPill(
            label: statsLabel,
            icon: Icons.bar_chart_rounded,
            selected: selectedIndex == 2,
            accentColor: accentColor,
            theme: theme,
            onTap: () => onSelect(2),
          ),
        ],
      ),
    );
  }
}

class _TabPill extends StatelessWidget {
  const _TabPill({
    required this.label,
    required this.icon,
    required this.selected,
    required this.accentColor,
    required this.theme,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final Color accentColor;
  final AppThemeColors theme;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? theme.inputBg : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
            border: selected
                ? Border.all(color: accentColor.withValues(alpha: 0.45))
                : null,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 13.5,
                  color: selected ? accentColor : theme.textSecondary,
                ),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: selected ? theme.textPrimary : theme.textSecondary,
                      fontSize: 11.5,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ChipSelectorRow extends StatelessWidget {
  const _ChipSelectorRow({
    required this.title,
    required this.options,
    required this.selected,
    required this.suffix,
    required this.accentColor,
    required this.theme,
    required this.onSelect,
  });

  final String title;
  final List<int> options;
  final int selected;
  final String suffix;
  final Color accentColor;
  final AppThemeColors theme;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            color: theme.textSecondary,
            fontSize: 10,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.0,
          ),
        ),
        const SizedBox(height: 4),
        Row(
          children: options.map((val) {
            final isSelected = val == selected;
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: val == options.last ? 0 : 8),
                child: _DurationChip(
                  label: '$val$suffix',
                  selected: isSelected,
                  accentColor: accentColor,
                  theme: theme,
                  onTap: () => onSelect(val),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

class _FruitThumbnail extends StatelessWidget {
  const _FruitThumbnail({
    required this.fruit,
    required this.label,
    required this.selected,
    required this.theme,
    required this.onTap,
  });

  final FruitType fruit;
  final String label;
  final bool selected;
  final AppThemeColors theme;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 3),
        decoration: BoxDecoration(
          color: selected ? theme.inputBg : theme.cardBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? fruit.accentColor : theme.border,
            width: selected ? 2.0 : 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 38,
              height: 38,
              child: CustomPaint(
                painter: SlicedFruitPainter(
                  fruit: fruit,
                  progress: 1.0,
                  showProgressRing: selected,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: selected ? theme.textPrimary : theme.textSecondary,
                fontSize: 9.5,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DurationChip extends StatelessWidget {
  const _DurationChip({
    required this.label,
    required this.selected,
    required this.accentColor,
    required this.theme,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color accentColor;
  final AppThemeColors theme;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isLightAccent = accentColor.computeLuminance() > 0.55;
    return Material(
      color: selected ? accentColor : theme.inputBg,
      borderRadius: BorderRadius.circular(9),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(9),
        child: Container(
          height: 29,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(9),
            border: Border.all(
              color: selected ? Colors.white24 : theme.border,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected
                  ? (isLightAccent ? const Color(0xFF14151B) : Colors.white)
                  : theme.textSecondary,
              fontSize: 11.5,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
