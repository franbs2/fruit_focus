import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../l10n/app_strings.dart';
import '../models/focus_record.dart';
import '../models/fruit_type.dart';
import '../providers/pomodoro_provider.dart';
import '../services/stats_service.dart';
import '../theme/app_theme.dart';
import 'sliced_fruit_painter.dart';

/// Tab 2 of State A: Summary cards, proportional category bar, and history list.
/// Rebuilds only when [stats] or [selectedFruit] changes.
class StatsTab extends StatelessWidget {
  const StatsTab({super.key});

  String _formatDuration(int totalMinutes) {
    final hours = totalMinutes ~/ 60;
    final mins = totalMinutes % 60;
    if (hours == 0) return '${mins}m';
    return '${hours}h ${mins.toString().padLeft(2, '0')}m';
  }

  int _todayMinutes(List<FocusRecord> history) {
    final now = DateTime.now();
    return history
        .where(
          (r) =>
              r.completedAt.year == now.year &&
              r.completedAt.month == now.month &&
              r.completedAt.day == now.day,
        )
        .fold<int>(0, (sum, r) => sum + r.durationMinutes);
  }

  Future<void> _confirmClear(
    BuildContext context,
    AppStrings s,
    AppThemeColors t,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: t.cardBg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(
          s.clearDialogTitle,
          style: TextStyle(color: t.textPrimary, fontSize: 16),
        ),
        content: Text(
          s.clearDialogBody,
          style: TextStyle(color: t.textSecondary, fontSize: 13.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(
              s.cancel,
              style: TextStyle(color: t.textSecondary),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(
              s.clearButton,
              style: const TextStyle(
                color: Color(0xFFFF5252),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await context.read<PomodoroProvider>().clearHistory();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Selector<
        PomodoroProvider,
        ({
          PomodoroStats stats,
          Color accentColor,
          AppLocale locale,
          bool isDarkMode,
        })>(
      selector: (_, p) => (
        stats: p.stats,
        accentColor: p.selectedFruit.accentColor,
        locale: p.locale,
        isDarkMode: p.isDarkMode,
      ),
      builder: (context, data, _) {
        final stats = data.stats;
        final accentColor = data.accentColor;
        final s = AppStrings(data.locale);
        final t = AppThemeColors.of(data.isDarkMode);
        final history = stats.focusHistory;
        final todayMins = _todayMinutes(history);

        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 6, 20, 18),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: _SummaryCard(
                      icon: Icons.check_circle_outline_rounded,
                      iconColor: const Color(0xFFFFCA28),
                      value: '${stats.completedPomodoros}',
                      label: s.pomodorosLabel,
                      theme: t,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _SummaryCard(
                      icon: Icons.schedule_rounded,
                      iconColor: accentColor,
                      value: _formatDuration(stats.totalFocusedMinutes),
                      label: s.totalTimeLabel,
                      theme: t,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _SummaryCard(
                      icon: Icons.today_rounded,
                      iconColor: const Color(0xFF26A69A),
                      value: _formatDuration(todayMins),
                      label: s.todayFocusLabel,
                      theme: t,
                    ),
                  ),
                ],
              ),
              if (history.isNotEmpty) ...[
                const SizedBox(height: 12),
                _CategoryDistributionBar(
                  history: history,
                  stats: stats,
                  strings: s,
                  theme: t,
                ),
              ],
              const SizedBox(height: 12),
              Row(
                children: [
                  Text(
                    s.completedTasksTitle,
                    style: TextStyle(
                      color: t.textSecondary,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.0,
                    ),
                  ),
                  const Spacer(),
                  if (history.isNotEmpty)
                    TextButton.icon(
                      onPressed: () => _confirmClear(context, s, t),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      icon: Icon(
                        Icons.delete_outline_rounded,
                        size: 14,
                        color: t.textSecondary,
                      ),
                      label: Text(
                        s.clearButton,
                        style: TextStyle(
                          color: t.textSecondary,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Expanded(
                child: history.isEmpty
                    ? _EmptyHistoryState(
                        accentColor: accentColor,
                        strings: s,
                        theme: t,
                      )
                    : ListView.builder(
                        itemCount: history.length,
                        padding: EdgeInsets.zero,
                        itemBuilder: (context, index) {
                          return Padding(
                            padding: EdgeInsets.only(
                              bottom: index == history.length - 1 ? 0 : 8,
                            ),
                            child: _HistoryItemCard(
                              record: history[index],
                              strings: s,
                              theme: t,
                            ),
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

class _CategoryDistributionBar extends StatelessWidget {
  const _CategoryDistributionBar({
    required this.history,
    required this.stats,
    required this.strings,
    required this.theme,
  });

  final List<FocusRecord> history;
  final PomodoroStats stats;
  final AppStrings strings;
  final AppThemeColors theme;

  @override
  Widget build(BuildContext context) {
    final minutesByFruit = <FruitType, int>{};
    for (final record in history) {
      final fruit = FruitType.fromId(record.fruitName);
      minutesByFruit[fruit] =
          (minutesByFruit[fruit] ?? 0) + record.durationMinutes;
    }

    final entries = minutesByFruit.entries.where((e) => e.value > 0).toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    if (entries.isEmpty) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: theme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            strings.categoryDistTitle,
            style: TextStyle(
              color: theme.textSecondary,
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.0,
            ),
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: SizedBox(
              height: 10,
              child: Row(
                children: entries.map((entry) {
                  return Expanded(
                    flex: entry.value,
                    child: Container(
                      margin: EdgeInsets.only(
                        right: entry.key == entries.last.key ? 0 : 2,
                      ),
                      color: entry.key.accentColor,
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 10,
            runSpacing: 4,
            children: entries.map((entry) {
              final category = stats.categoryFor(entry.key);
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: entry.key.accentColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '$category (${entry.value}m)',
                    style: TextStyle(
                      color: theme.textSecondary,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.label,
    required this.theme,
  });

  final IconData icon;
  final Color iconColor;
  final String value;
  final String label;
  final AppThemeColors theme;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 11),
      decoration: BoxDecoration(
        color: theme.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: theme.border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 17, color: iconColor),
          const SizedBox(height: 5),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: theme.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: theme.textSecondary,
              fontSize: 10.5,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _HistoryItemCard extends StatelessWidget {
  const _HistoryItemCard({
    required this.record,
    required this.strings,
    required this.theme,
  });

  final FocusRecord record;
  final AppStrings strings;
  final AppThemeColors theme;

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final target = DateTime(date.year, date.month, date.day);

    final hh = date.hour.toString().padLeft(2, '0');
    final mm = date.minute.toString().padLeft(2, '0');

    if (target == today) return '${strings.todayWord}, $hh:$mm';
    if (target == yesterday) return '${strings.yesterdayWord}, $hh:$mm';

    final dd = date.day.toString().padLeft(2, '0');
    final mo = date.month.toString().padLeft(2, '0');
    return '$dd/$mo • $hh:$mm';
  }

  @override
  Widget build(BuildContext context) {
    final fruit = FruitType.fromId(record.fruitName);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: theme.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: theme.border),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 28,
            height: 28,
            child: CustomPaint(
              painter: SlicedFruitPainter(
                fruit: fruit,
                progress: 1.0,
                showProgressRing: false,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  record.taskName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: theme.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${_formatDate(record.completedAt)} • ${record.category}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: theme.textSecondary,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
            decoration: BoxDecoration(
              color: fruit.accentColor.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: fruit.accentColor.withValues(alpha: 0.4),
              ),
            ),
            child: Text(
              '${record.durationMinutes} min',
              style: TextStyle(
                color: theme.textPrimary,
                fontSize: 11,
                fontWeight: FontWeight.w700,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyHistoryState extends StatelessWidget {
  const _EmptyHistoryState({
    required this.accentColor,
    required this.strings,
    required this.theme,
  });

  final Color accentColor;
  final AppStrings strings;
  final AppThemeColors theme;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: theme.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.border),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.hourglass_empty_rounded,
            size: 36,
            color: accentColor.withValues(alpha: 0.8),
          ),
          const SizedBox(height: 12),
          Text(
            strings.emptyHistoryTitle,
            style: TextStyle(
              color: theme.textPrimary,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            strings.emptyHistoryBody,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: theme.textSecondary,
              fontSize: 12,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}
