import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:rutinin/models/habit.dart';
import 'package:rutinin/providers/habit_provider.dart';
import 'package:rutinin/utils/category_helper.dart';

class HabitCard extends StatelessWidget {
  final Habit habit;
  final VoidCallback onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const HabitCard({
    super.key,
    required this.habit,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  });

  void _showLogDialog(BuildContext context, Habit habit) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: Text('Catatan Jurnal - ${habit.name}'),
          content: TextField(
            controller: controller,
            decoration: const InputDecoration(
              hintText: 'Tulis progres hari ini (opsional)...',
            ),
            maxLines: 2,
          ),
          actions: [
            TextButton(
              onPressed: () {
                context.read<HabitProvider>().toggleHabit(habit.id);
                Navigator.pop(dialogContext);
              },
              child: const Text('Lewati'),
            ),
            ElevatedButton(
              onPressed: () {
                context.read<HabitProvider>().toggleHabit(habit.id, logNote: controller.text);
                Navigator.pop(dialogContext);
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );
  }

  void _showProgressLogDialog(BuildContext context, Habit habit, double amount) {
    final isCompleting = (habit.currentProgress + amount) >= habit.targetValue;
    if (isCompleting) {
      final controller = TextEditingController();
      showDialog(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
            title: Text('Selesaikan ${habit.name}'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Selamat! Tambah catatan riwayat untuk hari ini:'),
                const SizedBox(height: 12),
                TextField(
                  controller: controller,
                  decoration: const InputDecoration(
                    hintText: 'Misal: Target tercapai!',
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () {
                  context.read<HabitProvider>().updateProgress(habit.id, amount);
                  Navigator.pop(dialogContext);
                },
                child: const Text('Lewati'),
              ),
              ElevatedButton(
                onPressed: () {
                  context.read<HabitProvider>().updateProgress(habit.id, amount, logNote: controller.text);
                  Navigator.pop(dialogContext);
                },
                child: const Text('Simpan'),
              ),
            ],
          );
        },
      );
    } else {
      context.read<HabitProvider>().updateProgress(habit.id, amount);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDone = habit.isDone;
    final categoryColor = CategoryHelper.getIconColor(habit.category);

    return Card(
      elevation: 0,
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: isDone 
              ? theme.colorScheme.outlineVariant.withAlpha(50)
              : categoryColor.withAlpha(80),
          width: 1.5,
        ),
      ),
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 200),
        opacity: isDone ? 0.6 : 1.0,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: isDone 
                ? null 
                : LinearGradient(
                    colors: [
                      categoryColor.withAlpha(24),
                      theme.cardColor,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            leading: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Checkbox checklist
                Transform.scale(
                  scale: 1.1,
                  child: Checkbox(
                    value: isDone,
                    onChanged: (_) {
                      if (!isDone) {
                        _showLogDialog(context, habit);
                      } else {
                        context.read<HabitProvider>().toggleHabit(habit.id);
                      }
                    },
                    activeColor: categoryColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                    side: BorderSide(
                      color: isDone ? theme.colorScheme.outline : categoryColor,
                      width: 1.8,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                // Category Icon inside colored CircleAvatar
                CircleAvatar(
                  radius: 20,
                  backgroundColor: isDone
                      ? theme.colorScheme.outline.withAlpha(30)
                      : CategoryHelper.getBackgroundColor(habit.category),
                  child: Icon(
                    habit.icon ?? CategoryHelper.getDefaultIcon(habit.category),
                    color: isDone
                        ? theme.colorScheme.outline
                        : categoryColor,
                    size: 20,
                  ),
                ),
              ],
            ),
            title: Text(
              habit.name,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                decoration: isDone ? TextDecoration.lineThrough : null,
                color: isDone ? theme.colorScheme.outline : theme.colorScheme.onSurface,
              ),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      '${habit.category} · ${habit.targetText}',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        decoration: isDone ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    if (habit.streak > 0) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.orange.shade50,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          '🔥 ${habit.streak}',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: Colors.orange.shade900,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                if (habit.reminderTime != null && habit.reminderTime!.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Icons.access_time_rounded,
                        size: 14,
                        color: isDone ? theme.colorScheme.outline : theme.colorScheme.primary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Pengingat: ${habit.reminderTime}',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: isDone ? theme.colorScheme.outline : theme.colorScheme.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
                if (habit.targetValue > 0) ...[
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: habit.currentProgress / habit.targetValue,
                            minHeight: 6,
                            backgroundColor: theme.colorScheme.outlineVariant.withAlpha(50),
                            valueColor: AlwaysStoppedAnimation<Color>(categoryColor),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        '${habit.currentProgress.toStringAsFixed(0)}/${habit.targetValue.toStringAsFixed(0)}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: categoryColor,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.remove_circle_outline_rounded, size: 20),
                        onPressed: habit.currentProgress > 0 
                            ? () => context.read<HabitProvider>().updateProgress(habit.id, -1)
                            : null,
                        color: categoryColor,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                      const SizedBox(width: 12),
                      IconButton(
                        icon: const Icon(Icons.add_circle_outline_rounded, size: 20),
                        onPressed: habit.currentProgress < habit.targetValue
                            ? () => _showProgressLogDialog(context, habit, 1)
                            : null,
                        color: categoryColor,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                    ],
                  ),
                ],
              ],
            ),
            trailing: PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              onSelected: (value) {
                if (value == 'edit') {
                  onEdit();
                } else if (value == 'delete') {
                  onDelete();
                }
              },
              itemBuilder: (BuildContext context) => [
                const PopupMenuItem<String>(
                  value: 'edit',
                  child: Row(
                    children: [
                      Icon(Icons.edit_outlined, size: 20),
                      SizedBox(width: 8),
                      Text('Edit'),
                    ],
                  ),
                ),
                const PopupMenuItem<String>(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(Icons.delete_outline, color: Colors.red, size: 20),
                      SizedBox(width: 8),
                      Text('Hapus', style: TextStyle(color: Colors.red)),
                    ],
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
