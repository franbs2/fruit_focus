import 'fruit_type.dart';

/// Represents a single completed Pomodoro focus session.
class FocusRecord {
  const FocusRecord({
    required this.taskName,
    required this.durationMinutes,
    required this.fruitName,
    required this.category,
    required this.completedAt,
  });

  final String taskName;
  final int durationMinutes;
  final String fruitName;
  final String category;
  final DateTime completedAt;

  Map<String, dynamic> toJson() {
    return {
      'taskName': taskName,
      'durationMinutes': durationMinutes,
      'fruitName': fruitName,
      'category': category,
      'completedAt': completedAt.toIso8601String(),
    };
  }

  factory FocusRecord.fromJson(Map<String, dynamic> json) {
    final fruitName = (json['fruitName'] as String?) ?? 'tomato';
    final fallbackCategory = FruitType.fromId(fruitName).defaultCategory;
    return FocusRecord(
      taskName: (json['taskName'] as String?) ?? 'Foco sem título',
      durationMinutes: (json['durationMinutes'] as num?)?.toInt() ?? 25,
      fruitName: fruitName,
      category: (json['category'] as String?) ?? fallbackCategory,
      completedAt: DateTime.tryParse((json['completedAt'] as String?) ?? '') ??
          DateTime.now(),
    );
  }
}
