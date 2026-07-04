import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:rutinin/models/habit.dart';
import 'package:rutinin/providers/habit_provider.dart';
import 'package:rutinin/utils/category_helper.dart';

class StatisticScreen extends StatelessWidget {
  const StatisticScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final provider = Provider.of<HabitProvider>(context);
    final habits = provider.habits;
    final total = provider.totalCount;
    final completed = provider.completedCount;
    final active = total - completed;
    final percent = provider.progressPercent;

    // Calculate category breakdown
    final Map<String, int> categoryCounts = {};
    final Map<String, int> categoryCompleted = {};
    
    for (var habit in habits) {
      categoryCounts[habit.category] = (categoryCounts[habit.category] ?? 0) + 1;
      if (habit.isDone) {
        categoryCompleted[habit.category] = (categoryCompleted[habit.category] ?? 0) + 1;
      }
    }

    // Dynamic color matching
    Color getPercentColor(double val) {
      if (val < 0.3) {
        return const Color(0xFFEF4444);
      } else if (val <= 0.7) {
        return const Color(0xFFF59E0B);
      } else {
        return const Color(0xFF10B981);
      }
    }

    final activeColor = getPercentColor(percent);

    return Scaffold(
      body: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 600),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20.0, 16.0, 20.0, 24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Statistik Kebiasaan',
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Analisis pencapaian target harian Anda',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 28),

                // Large Circular Progress Card
                Card(
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(28),
                    side: BorderSide(color: theme.colorScheme.outlineVariant.withAlpha(80)),
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(28),
                      gradient: LinearGradient(
                        colors: [
                          theme.cardColor,
                          theme.colorScheme.primary.withAlpha(20),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 36.0, horizontal: 24.0),
                    child: Column(
                      children: [
                        Center(
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              // Glowing background circle
                              Container(
                                width: 144,
                                height: 144,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: total == 0
                                      ? Colors.transparent
                                      : activeColor.withAlpha(15),
                                  boxShadow: total == 0 ? null : [
                                    BoxShadow(
                                      color: activeColor.withAlpha(30),
                                      blurRadius: 20,
                                      spreadRadius: 2,
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(
                                width: 140,
                                height: 140,
                                child: CircularProgressIndicator(
                                  value: total == 0 ? 0.0 : percent,
                                  strokeWidth: 12,
                                  backgroundColor: theme.colorScheme.outlineVariant.withAlpha(60),
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    total == 0 ? theme.colorScheme.outline : activeColor,
                                  ),
                                ),
                              ),
                              Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    total == 0 ? '-' : '${(percent * 100).toStringAsFixed(0)}%',
                                    style: theme.textTheme.headlineMedium?.copyWith(
                                      fontWeight: FontWeight.w900,
                                      color: total == 0 ? theme.colorScheme.outline : activeColor,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Selesai',
                                    style: theme.textTheme.labelMedium?.copyWith(
                                      color: theme.colorScheme.onSurfaceVariant,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                        Text(
                          total == 0
                              ? 'Mulai kebiasaan pertama Anda hari ini!'
                              : (percent == 1.0
                                  ? 'Luar biasa! Hari yang sempurna! 🎉'
                                  : 'Terus pertahankan konsistensi Anda! 💪'),
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.primary,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                _buildWeeklyChart(theme, percent),

                const SizedBox(height: 24),

                // Metric Cards Grid (2x2)
                Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _buildMetricCard(
                            theme,
                            title: 'Total Habit',
                            value: '$total',
                            icon: Icons.list_alt_rounded,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildMetricCard(
                            theme,
                            title: 'Selesai',
                            value: '$completed',
                            icon: Icons.check_circle_outline_rounded,
                            color: const Color(0xFF10B981),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _buildMetricCard(
                            theme,
                            title: 'Aktif',
                            value: '$active',
                            icon: Icons.pending_actions_rounded,
                            color: const Color(0xFFF59E0B),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildMetricCard(
                            theme,
                            title: 'Streak Terbaik',
                            value: '${provider.maxStreak} Hari',
                            icon: Icons.local_fire_department_rounded,
                            color: Colors.orange.shade800,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 32),

                // Journal History Section
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4.0),
                  child: Text(
                    'Jurnal Aktivitas',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                _buildJournalSection(theme, habits),
                const SizedBox(height: 32),

                // Category Breakdown Section
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4.0),
                  child: Text(
                    'Rincian per Kategori',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                
                if (categoryCounts.isEmpty)
                  Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: BorderSide(color: theme.colorScheme.outlineVariant.withAlpha(60)),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(28.0),
                      child: Center(
                        child: Text(
                          'Belum ada data kategori',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ),
                    ),
                  )
                else
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: categoryCounts.length,
                    itemBuilder: (context, index) {
                      final category = categoryCounts.keys.elementAt(index);
                      final count = categoryCounts[category] ?? 0;
                      final doneCount = categoryCompleted[category] ?? 0;
                      final categoryColor = CategoryHelper.getIconColor(category);
                      final isAllDone = (count > 0 && doneCount == count);
                      
                      return Card(
                        elevation: 0,
                        margin: const EdgeInsets.only(bottom: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                          side: BorderSide(
                            color: isAllDone 
                                ? const Color(0xFF10B981).withAlpha(80)
                                : theme.colorScheme.outlineVariant.withAlpha(60),
                          ),
                        ),
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            gradient: isAllDone 
                                ? LinearGradient(
                                    colors: [
                                      const Color(0xFF10B981).withAlpha(10),
                                      theme.cardColor,
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  )
                                : null,
                          ),
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                            leading: CircleAvatar(
                              backgroundColor: CategoryHelper.getBackgroundColor(category),
                              child: Icon(
                                CategoryHelper.getDefaultIcon(category),
                                color: categoryColor,
                                size: 20,
                              ),
                            ),
                            title: Text(
                              category,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Text(
                              '$doneCount dari $count selesai',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                            trailing: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: count == 0
                                    ? Colors.grey.shade100
                                    : (isAllDone 
                                        ? const Color(0xFF10B981).withAlpha(30)
                                        : theme.colorScheme.primary.withAlpha(20)),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                count == 0 ? '0%' : '${((doneCount / count) * 100).toStringAsFixed(0)}%',
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: count == 0
                                      ? theme.colorScheme.outline
                                      : (isAllDone ? const Color(0xFF10B981) : theme.colorScheme.primary),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildJournalSection(ThemeData theme, List<Habit> habits) {
    final List<Map<String, String>> allLogs = [];
    for (var habit in habits) {
      for (var log in habit.logs) {
        allLogs.add({
          'habitName': habit.name,
          'category': habit.category,
          'logText': log,
        });
      }
    }

    allLogs.sort((a, b) => b['logText']!.compareTo(a['logText']!));

    if (allLogs.isEmpty) {
      return Card(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: theme.colorScheme.outlineVariant.withAlpha(60)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(28.0),
          child: Center(
            child: Text(
              'Belum ada catatan jurnal.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: allLogs.length,
      itemBuilder: (context, index) {
        final log = allLogs[index];
        final parts = log['logText']!.split(': ');
        final date = parts[0];
        final text = parts.sublist(1).join(': ');
        final categoryColor = CategoryHelper.getIconColor(log['category']!);

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: theme.colorScheme.outlineVariant.withAlpha(65)),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            leading: CircleAvatar(
              radius: 18,
              backgroundColor: categoryColor.withAlpha(20),
              child: Icon(
                Icons.edit_note_rounded,
                color: categoryColor,
                size: 20,
              ),
            ),
            title: Text(
              log['habitName']!,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 4.0),
              child: Text(
                text,
                style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurface),
              ),
            ),
            trailing: Text(
              date,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.outline,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildMetricCard(
    ThemeData theme, {
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: theme.colorScheme.outlineVariant.withAlpha(60)),
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            colors: [
              theme.cardColor,
              color.withAlpha(15),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(18.0),
          child: Column(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: color.withAlpha(25),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(height: 12),
              Text(
                value,
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w900,
                  color: theme.colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                title,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWeeklyChart(ThemeData theme, double todayProgress) {
    // Data tiruan 6 hari terakhir + progres hari ini dari provider
    final List<double> weeklyData = [
      0.65, // 6 hari lalu
      0.40, // 5 hari lalu
      0.80, // 4 hari lalu
      0.55, // 3 hari lalu
      0.90, // 2 hari lalu
      0.70, // 1 hari lalu
      todayProgress, // Hari ini
    ];

    final List<String> dayLabels = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: theme.colorScheme.outlineVariant.withAlpha(80)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Aktivitas 7 Hari Terakhir',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(7, (index) {
                final percent = weeklyData[index];
                final label = dayLabels[index];
                final isToday = index == 6;

                return Column(
                  children: [
                    Text(
                      '${(percent * 100).toStringAsFixed(0)}%',
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
                        color: isToday ? theme.colorScheme.primary : theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      height: 120,
                      width: 14,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.outlineVariant.withAlpha(40),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Stack(
                        alignment: Alignment.bottomCenter,
                        children: [
                          FractionallySizedBox(
                            heightFactor: percent.clamp(0.0, 1.0),
                            child: Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: isToday
                                      ? [theme.colorScheme.primary, theme.colorScheme.secondary]
                                      : [
                                          theme.colorScheme.primary.withAlpha(160),
                                          theme.colorScheme.primary.withAlpha(220)
                                        ],
                                  begin: Alignment.bottomCenter,
                                  end: Alignment.topCenter,
                                ),
                                borderRadius: BorderRadius.circular(8),
                                boxShadow: isToday
                                    ? [
                                        BoxShadow(
                                          color: theme.colorScheme.primary.withAlpha(80),
                                          blurRadius: 6,
                                          offset: const Offset(0, -2),
                                        ),
                                      ]
                                    : null,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      label,
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
                        color: isToday ? theme.colorScheme.primary : theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
