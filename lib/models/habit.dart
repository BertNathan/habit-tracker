import 'package:flutter/widgets.dart';

class Habit {
  final String id;
  final String name;
  final String category;
  final String targetText;
  final IconData? icon;
  final bool isDone;

  // Fitur Profesional baru
  final int streak;
  final DateTime? lastCompleted;
  final double currentProgress;
  final double targetValue; // 0.0 jika bertipe biner (checkbox saja)
  final List<String> logs;
  final String? reminderTime; // Format "HH:mm", misal "08:30"

  const Habit({
    required this.id,
    required this.name,
    required this.category,
    required this.targetText,
    this.icon,
    this.isDone = false,
    this.streak = 0,
    this.lastCompleted,
    this.currentProgress = 0.0,
    this.targetValue = 0.0,
    this.logs = const [],
    this.reminderTime,
  });

  Habit copyWith({
    String? id,
    String? name,
    String? category,
    String? targetText,
    IconData? icon,
    bool? isDone,
    int? streak,
    DateTime? lastCompleted,
    double? currentProgress,
    double? targetValue,
    List<String>? logs,
    String? reminderTime,
  }) {
    return Habit(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      targetText: targetText ?? this.targetText,
      icon: icon ?? this.icon,
      isDone: isDone ?? this.isDone,
      streak: streak ?? this.streak,
      lastCompleted: lastCompleted ?? this.lastCompleted,
      currentProgress: currentProgress ?? this.currentProgress,
      targetValue: targetValue ?? this.targetValue,
      logs: logs ?? this.logs,
      reminderTime: reminderTime ?? this.reminderTime,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'targetText': targetText,
      'iconCodePoint': icon?.codePoint,
      'isDone': isDone,
      'streak': streak,
      'lastCompleted': lastCompleted?.toIso8601String(),
      'currentProgress': currentProgress,
      'targetValue': targetValue,
      'logs': logs,
      'reminderTime': reminderTime,
    };
  }

  factory Habit.fromJson(Map<String, dynamic> json) {
    final iconCode = json['iconCodePoint'] as int?;
    final lastCompStr = json['lastCompleted'] as String?;
    return Habit(
      id: json['id'] as String,
      name: json['name'] as String,
      category: json['category'] as String,
      targetText: json['targetText'] as String,
      icon: iconCode != null ? IconData(iconCode, fontFamily: 'MaterialIcons') : null,
      isDone: json['isDone'] as bool? ?? false,
      streak: json['streak'] as int? ?? 0,
      lastCompleted: lastCompStr != null ? DateTime.tryParse(lastCompStr) : null,
      currentProgress: (json['currentProgress'] as num?)?.toDouble() ?? 0.0,
      targetValue: (json['targetValue'] as num?)?.toDouble() ?? 0.0,
      logs: List<String>.from(json['logs'] ?? []),
      reminderTime: json['reminderTime'] as String?,
    );
  }
}
