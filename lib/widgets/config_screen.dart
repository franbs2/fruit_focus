import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../l10n/app_strings.dart';
import '../models/fruit_type.dart';
import '../models/widget_size.dart';
import '../providers/pomodoro_provider.dart';
import '../theme/app_theme.dart';
import 'sliced_fruit_painter.dart';
import 'stats_tab.dart';

/// State A: Frameless normal window (420x745) with Timer and Stats tabs,
/// Light/Dark theme support, and PT/EN language switcher.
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
  int _selectedTabIndex = 0;
  bool _syncedInitialTask = false;

  @override
  void initState() {
    super.initState();
    _taskController = TextEditingController(
      text: context.read<PomodoroProvider>().taskName,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_syncedInitialTask) {
      final providerTask = context.watch<PomodoroProvider>().taskName;
      if (_taskController.text.isEmpty && providerTask.isNotEmpty) {
        _taskController.text = providerTask;
        _syncedInitialTask = true;
      }
    }
  }

  @override
  void dispose() {
    _taskController.dispose();
    super.dispose();
  }

  Future<void> _showCategoryEditor(
    BuildContext context,
    FruitType fruit,
    String currentCategory,
    AppLocale locale,
    AppStrings s,
    AppThemeColors t,
  ) async {
    final controller = TextEditingController(text: currentCategory);
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: t.cardBg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(
          s.categoryDialogTitle(fruit.labelFor(locale)),
          style: TextStyle(color: t.textPrimary, fontSize: 15.5),
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          style: TextStyle(color: t.textPrimary, fontSize: 14),
          decoration: InputDecoration(
            hintText: fruit.defaultCategoryFor(locale),
            hintStyle: TextStyle(color: t.textSecondary),
            filled: true,
            fillColor: t.inputBg,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: t.border),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              s.cancel,
              style: TextStyle(color: t.textSecondary),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(controller.text),
            child: Text(
              s.save,
              style: TextStyle(
                color: fruit.accentColor,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
    controller.dispose();

    if (result != null && context.mounted) {
      await context.read<PomodoroProvider>().editFruitCategory(fruit, result);
    }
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
                statsLabel: s.tabStats,
                onSelect: (index) => setState(() => _selectedTabIndex = index),
              ),
            ),
            Expanded(
              child: _selectedTabIndex == 0
                  ? _buildTimerTab(context, accent, locale, s, t)
                  : const StatsTab(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimerTab(
    BuildContext context,
    Color accent,
    AppLocale locale,
    AppStrings s,
    AppThemeColors t,
  ) {
    final provider = context.read<PomodoroProvider>();

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  Selector<PomodoroProvider,
                      ({FruitType fruit, String category})>(
                    selector: (_, p) => (
                      fruit: p.selectedFruit,
                      category: p.categoryFor(p.selectedFruit),
                    ),
                    builder: (context, data, _) {
                      return Column(
                        children: [
                          Row(
                            children: [
                              Text(
                                s.chooseFruit,
                                style: TextStyle(
                                  color: t.textSecondary,
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.1,
                                ),
                              ),
                              const Spacer(),
                              GestureDetector(
                                onTap: () => _showCategoryEditor(
                                  context,
                                  data.fruit,
                                  data.category,
                                  locale,
                                  s,
                                  t,
                                ),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: accent.withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(
                                      color: accent.withValues(alpha: 0.35),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        data.category,
                                        style: TextStyle(
                                          color: t.textPrimary,
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      Icon(
                                        Icons.edit_outlined,
                                        size: 11,
                                        color: accent,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: FruitType.values.map((fruit) {
                              return _FruitThumbnail(
                                fruit: fruit,
                                label: fruit.labelFor(locale),
                                selected: fruit == data.fruit,
                                theme: t,
                                onTap: () => provider.selectFruit(fruit),
                              );
                            }).toList(),
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 12),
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
                        vertical: 10,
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
                  // 1. Tempo de Foco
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
                  // 2. Pausa Curta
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
                  // 3. Pausa Longa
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
                  // 4. Ciclos até Pausa Longa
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
                  // 5. Widget Size (P / M / G) + Auto-iniciar intervalos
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
                            height: 32,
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
                  // 6. Aparência e Idioma (Claro/Escuro + PT/EN)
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
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: ElevatedButton.icon(
              onPressed: provider.startFocus,
              icon: const Icon(Icons.play_arrow_rounded, size: 22),
              label: Text(
                s.startFocus,
                style: const TextStyle(
                  fontSize: 15,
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
            height: 42,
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
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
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
      height: 32,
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
                  height: 22,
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
                      fontSize: 10.5,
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
    required this.statsLabel,
    required this.onSelect,
  });

  final int selectedIndex;
  final Color accentColor;
  final AppThemeColors theme;
  final String timerLabel;
  final String statsLabel;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 36,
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
            label: statsLabel,
            icon: Icons.bar_chart_rounded,
            selected: selectedIndex == 1,
            accentColor: accentColor,
            theme: theme,
            onTap: () => onSelect(1),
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
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 14,
                color: selected ? accentColor : theme.textSecondary,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  color: selected ? theme.textPrimary : theme.textSecondary,
                  fontSize: 12,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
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
            fontSize: 10.5,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.0,
          ),
        ),
        const SizedBox(height: 5),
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
        duration: const Duration(milliseconds: 180),
        width: 58,
        padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 2),
        decoration: BoxDecoration(
          color: selected ? theme.inputBg : theme.cardBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? fruit.accentColor : theme.border,
            width: selected ? 1.8 : 1,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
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
            const SizedBox(height: 3),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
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
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          height: 32,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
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
