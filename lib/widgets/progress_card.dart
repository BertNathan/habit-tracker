import 'package:flutter/material.dart';

class ProgressCard extends StatelessWidget {
  final int completedCount;
  final int totalCount;
  final double progressPercent;

  const ProgressCard({
    super.key,
    required this.completedCount,
    required this.totalCount,
    required this.progressPercent,
  });

  Color _getProgressColor(double percent) {
    if (percent < 0.3) {
      return const Color(0xFFEF4444); // Modern Coral Red
    } else if (percent <= 0.7) {
      return const Color(0xFFF59E0B); // Modern Amber
    } else {
      return const Color(0xFF10B981); // Modern Emerald Green
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final progressColor = _getProgressColor(progressPercent);
    final percentageString = totalCount == 0 ? '-' : '${(progressPercent * 100).toStringAsFixed(0)}%';

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(
          color: theme.colorScheme.outlineVariant.withAlpha(80),
          width: 1.0,
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: LinearGradient(
            colors: [
              theme.cardColor,
              theme.colorScheme.primary.withAlpha(20),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Progress Hari Ini',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.onSurface,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        totalCount == 0
                            ? 'Belum ada habit, yuk tambahkan!'
                            : '$completedCount dari $totalCount Habit Selesai',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: totalCount == 0
                          ? theme.colorScheme.outlineVariant.withAlpha(60)
                          : progressColor.withAlpha(30),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      percentageString,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: totalCount == 0 ? theme.colorScheme.outline : progressColor,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: totalCount == 0 ? 0.0 : progressPercent,
                  minHeight: 12,
                  backgroundColor: theme.colorScheme.outlineVariant.withAlpha(60),
                  valueColor: AlwaysStoppedAnimation<Color>(totalCount == 0 ? theme.colorScheme.outline : progressColor),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
