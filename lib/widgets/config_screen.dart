import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/fruit_type.dart';
import '../models/widget_size.dart';
import '../providers/pomodoro_provider.dart';
import 'sliced_fruit_painter.dart';
import 'stats_tab.dart';

/// State A: Frameless normal window (420x705) with Timer and Estatísticas tabs.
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
  ) async {
    final controller = TextEditingController(text: currentCategory);
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1D1F28),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(
          'Categoria para ${fruit.label}',
          style: const TextStyle(color: Colors.white, fontSize: 15.5),
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          style: const TextStyle(color: Colors.white, fontSize: 14),
          decoration: InputDecoration(
            hintText: fruit.defaultCategory,
            hintStyle: const TextStyle(color: Color(0xFF7B8094)),
            filled: true,
            fillColor: const Color(0xFF14151B),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Color(0xFF2C303E)),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text(
              'Cancelar',
              style: TextStyle(color: Color(0xFF8C91A6)),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(controller.text),
            child: Text(
              'Salvar',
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

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF14151B),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: const Color(0xFF2B2E3B),
          width: 1,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x66000000),
            blurRadius: 24,
            offset: Offset(0, 10),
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
                onSelect: (index) => setState(() => _selectedTabIndex = index),
              ),
            ),
            Expanded(
              child: _selectedTabIndex == 0
                  ? _buildTimerTab(context, accent)
                  : const StatsTab(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimerTab(BuildContext context, Color accent) {
    final provider = context.read<PomodoroProvider>();

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
          Selector<PomodoroProvider, ({FruitType fruit, String category})>(
            selector: (_, p) => (
              fruit: p.selectedFruit,
              category: p.categoryFor(p.selectedFruit),
            ),
            builder: (context, data, _) {
              return Column(
                children: [
                  Row(
                    children: [
                      const Text(
                        'ESCOLHA SUA FRUTA',
                        style: TextStyle(
                          color: Color(0xFF8C91A6),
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
                                style: const TextStyle(
                                  color: Color(0xFFE6E8F0),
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
                        selected: fruit == data.fruit,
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
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13.5,
              fontWeight: FontWeight.w500,
            ),
            decoration: InputDecoration(
              hintText: 'O que você vai focar agora?',
              hintStyle: const TextStyle(
                color: Color(0xFF7B8094),
                fontSize: 13.5,
              ),
              prefixIcon: Icon(
                Icons.edit_note_rounded,
                color: accent,
                size: 20,
              ),
              filled: true,
              fillColor: const Color(0xFF1D1F28),
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 10,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFF2C303E)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFF2C303E)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: accent, width: 1.5),
              ),
            ),
          ),
          const SizedBox(height: 12),
          // 1. Tempo de Foco
          Selector<PomodoroProvider, int>(
            selector: (_, p) => p.selectedMinutes,
            builder: (_, selectedMinutes, _) => _ChipSelectorRow(
              title: 'TEMPO DE FOCO',
              options: ConfigScreen.durationOptions,
              selected: selectedMinutes,
              suffix: ' min',
              accentColor: accent,
              onSelect: provider.selectMinutes,
            ),
          ),
          const SizedBox(height: 10),
          // 2. Pausa Curta
          Selector<PomodoroProvider, int>(
            selector: (_, p) => p.shortBreakMinutes,
            builder: (_, shortBreakMinutes, _) => _ChipSelectorRow(
              title: 'PAUSA CURTA',
              options: ConfigScreen.shortBreakOptions,
              selected: shortBreakMinutes,
              suffix: ' min',
              accentColor: const Color(0xFF64FFDA),
              onSelect: provider.selectShortBreak,
            ),
          ),
          const SizedBox(height: 10),
          // 3. Pausa Longa
          Selector<PomodoroProvider, int>(
            selector: (_, p) => p.longBreakMinutes,
            builder: (_, longBreakMinutes, _) => _ChipSelectorRow(
              title: 'PAUSA LONGA',
              options: ConfigScreen.longBreakOptions,
              selected: longBreakMinutes,
              suffix: ' min',
              accentColor: const Color(0xFF40C4FF),
              onSelect: provider.selectLongBreak,
            ),
          ),
          const SizedBox(height: 10),
          // 4. Ciclos até Pausa Longa
          Selector<PomodoroProvider, int>(
            selector: (_, p) => p.cyclesBeforeLongBreak,
            builder: (_, cycles, _) => _ChipSelectorRow(
              title: 'CICLOS ATÉ PAUSA LONGA',
              options: ConfigScreen.cycleOptions,
              selected: cycles,
              suffix: 'x',
              accentColor: accent,
              onSelect: provider.selectCycles,
            ),
          ),
          const SizedBox(height: 10),
          // 5. Widget Size (P / M / G) + Auto-iniciar intervalos
          Row(
            children: [
              Selector<PomodoroProvider, WidgetSize>(
                selector: (_, p) => p.widgetSize,
                builder: (_, widgetSize, _) => _WidgetSizeSelector(
                  selectedSize: widgetSize,
                  accentColor: accent,
                  onSelect: provider.selectWidgetSize,
                ),
              ),
              const Spacer(),
              Selector<PomodoroProvider, bool>(
                selector: (_, p) => p.autoStartBreaks,
                builder: (_, autoStartBreaks, _) => Container(
                  height: 32,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1A1C24),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFF272A36)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'Auto intervalos',
                        style: TextStyle(
                          color: Color(0xFFB4B9CC),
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
                            activeThumbColor: const Color(0xFF64FFDA),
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
          const SizedBox(height: 8),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 46,
            child: ElevatedButton.icon(
              onPressed: provider.startFocus,
              icon: const Icon(Icons.play_arrow_rounded, size: 22),
              label: const Text(
                'Iniciar Foco',
                style: TextStyle(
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

    return Selector<PomodoroProvider, ({Color accentColor, bool isMuted})>(
      selector: (_, p) => (
        accentColor: p.selectedFruit.accentColor,
        isMuted: p.isMuted,
      ),
      builder: (_, data, _) => GestureDetector(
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
              const Text(
                'Fruit Focus',
                style: TextStyle(
                  color: Color(0xFFE6E8F0),
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.2,
                ),
              ),
              const Spacer(),
              IconButton(
                onPressed: provider.toggleMute,
                tooltip: data.isMuted ? 'Som mudo' : 'Som ativado',
                splashRadius: 16,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                icon: Icon(
                  data.isMuted
                      ? Icons.volume_off_rounded
                      : Icons.volume_up_rounded,
                  size: 17,
                  color: data.isMuted
                      ? const Color(0xFF6B7085)
                      : data.accentColor,
                ),
              ),
              const SizedBox(width: 4),
              IconButton(
                onPressed: provider.closeWindow,
                tooltip: 'Fechar',
                splashRadius: 16,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                icon: const Icon(
                  Icons.close_rounded,
                  size: 18,
                  color: Color(0xFF8C91A6),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WidgetSizeSelector extends StatelessWidget {
  const _WidgetSizeSelector({
    required this.selectedSize,
    required this.accentColor,
    required this.onSelect,
  });

  final WidgetSize selectedSize;
  final Color accentColor;
  final ValueChanged<WidgetSize> onSelect;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 32,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1C24),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFF272A36)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Tam.',
            style: TextStyle(
              color: Color(0xFF8C91A6),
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
                        : const Color(0xFF14151B),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: isSelected ? accentColor : const Color(0xFF2C303E),
                    ),
                  ),
                  child: Text(
                    size.label,
                    style: TextStyle(
                      color: isSelected
                          ? Colors.white
                          : const Color(0xFF9EA3B8),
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
    required this.onSelect,
  });

  final int selectedIndex;
  final Color accentColor;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 36,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1C24),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: const Color(0xFF272A36)),
      ),
      child: Row(
        children: [
          _TabPill(
            label: 'Timer',
            icon: Icons.timer_outlined,
            selected: selectedIndex == 0,
            accentColor: accentColor,
            onTap: () => onSelect(0),
          ),
          _TabPill(
            label: 'Estatísticas',
            icon: Icons.bar_chart_rounded,
            selected: selectedIndex == 1,
            accentColor: accentColor,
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
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final Color accentColor;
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
            color: selected ? const Color(0xFF252836) : Colors.transparent,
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
                color: selected ? accentColor : const Color(0xFF8C91A6),
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  color: selected ? Colors.white : const Color(0xFF8C91A6),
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
    required this.onSelect,
  });

  final String title;
  final List<int> options;
  final int selected;
  final String suffix;
  final Color accentColor;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Color(0xFF8C91A6),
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
    required this.selected,
    required this.onTap,
  });

  final FruitType fruit;
  final bool selected;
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
          color: selected ? const Color(0xFF222532) : const Color(0xFF191B23),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? fruit.accentColor : const Color(0xFF272A36),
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
              fruit.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: selected ? Colors.white : const Color(0xFF8C91A6),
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
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color accentColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isLightAccent = accentColor.computeLuminance() > 0.55;
    return Material(
      color: selected ? accentColor : const Color(0xFF1D1F28),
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
              color: selected ? Colors.white24 : const Color(0xFF2C303E),
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected
                  ? (isLightAccent ? const Color(0xFF14151B) : Colors.white)
                  : const Color(0xFFB4B9CC),
              fontSize: 11.5,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
