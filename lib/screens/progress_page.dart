import 'package:material_ui/material_ui.dart';

import '../models/todo_task.dart';
import '../theme/flowtask_colors.dart';
import '../widgets/common_widgets.dart';

class ProgressPage extends StatelessWidget {
  const ProgressPage({required this.tasks, super.key});

  final List<TodoTask> tasks;

  @override
  Widget build(BuildContext context) {
    final completed = tasks.where((task) => task.completed).length;
    final total = tasks.length;
    final rate = total == 0 ? 0 : (completed / total * 100).round();
    final focusMinutes = tasks
        .where((task) => task.completed)
        .fold<int>(0, (total, task) => total + task.duration);
    final now = DateTime.now();
    final startOfWeek = DateTime(
      now.year,
      now.month,
      now.day,
    ).subtract(Duration(days: now.weekday - 1));
    final weekCounts = List<int>.generate(7, (index) {
      final day = startOfWeek.add(Duration(days: index));
      return tasks.where((task) {
        if (!task.completed || task.completedAt == null) return false;
        return sameDay(task.completedAt!, day);
      }).length;
    });
    final maxCount = weekCounts.fold<int>(
      0,
      (maximum, count) => count > maximum ? count : maximum,
    );
    final bestIndex = weekCounts.isEmpty
        ? -1
        : weekCounts.indexWhere((count) => count == maxCount);
    final bars = weekCounts
        .map((count) => maxCount == 0 ? 0.05 : count / maxCount)
        .toList();
    final overdue = tasks.where((task) => task.isOverdueAt(now)).length;
    final completedDates = tasks
        .where((task) => task.completed && task.completedAt != null)
        .map((task) => task.completedAt!)
        .map((date) => DateTime(date.year, date.month, date.day))
        .toSet();
    var streak = 0;
    var cursor = DateTime(now.year, now.month, now.day);
    if (!completedDates.contains(cursor)) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    while (completedDates.contains(cursor)) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 118),
      children: [
        Text(
          '${monthName(startOfWeek).substring(0, 3)} ${startOfWeek.day} – ${monthName(startOfWeek.add(const Duration(days: 6))).substring(0, 3)} ${startOfWeek.add(const Duration(days: 6)).day}',
          style: TextStyle(color: muted, fontSize: 12),
        ),
        const SizedBox(height: 3),
        Text('This Week', style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 22),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: lime,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$completed',
                      style: const TextStyle(
                        fontSize: 38,
                        fontWeight: FontWeight.w600,
                        color: onLime,
                      ),
                    ),
                    const Text(
                      'tasks completed',
                      style: TextStyle(color: onLime),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Pill(
                    text: '$rate%',
                    background: card,
                    foreground: ink,
                    fontSize: 18,
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'completion rate',
                    style: TextStyle(fontSize: 12, color: onLime),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _StatCard(
                title: '${focusMinutes ~/ 60}h ${focusMinutes % 60}m',
                subtitle: 'Focus time',
                color: lavender,
                foreground: onLavender,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _StatCard(
                title: '$streak ${streak == 1 ? 'day' : 'days'}',
                subtitle: 'Current streak',
                color: butter,
                foreground: onButter,
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
          decoration: BoxDecoration(
            color: card,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Weekly activity',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  Pill(
                    text: maxCount == 0
                        ? 'Best: — (0)'
                        : 'Best: ${['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][bestIndex]} ($maxCount)',
                    background: lavender,
                    foreground: onLavender,
                  ),
                ],
              ),
              const SizedBox(height: 20),
              SizedBox(
                height: 155,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: List.generate(7, (index) {
                    final day = startOfWeek.add(Duration(days: index));
                    final isToday = sameDay(day, now);
                    final isBest = index == bestIndex && maxCount > 0;
                    final count = weekCounts[index];
                    final barColor = isBest
                        ? ink
                        : isToday
                        ? lime
                        : count > 0
                        ? lavender
                        : const Color(0xFFEAEAE6);
                    return Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          if (count > 0)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 4),
                              child: Text(
                                '$count',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: isBest ? ink : muted,
                                ),
                              ),
                            ),
                          Expanded(
                            child: Align(
                              alignment: Alignment.bottomCenter,
                              child: TweenAnimationBuilder<double>(
                                tween: Tween<double>(begin: 0, end: bars[index]),
                                duration: const Duration(milliseconds: 360),
                                curve: Curves.easeOutCubic,
                                builder: (context, value, _) =>
                                    FractionallySizedBox(
                                      heightFactor: value.clamp(0.05, 1.0),
                                      child: Container(
                                        width: 22,
                                        decoration: BoxDecoration(
                                          color: barColor,
                                          borderRadius:
                                              BorderRadius.circular(20),
                                        ),
                                      ),
                                    ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            ['M', 'T', 'W', 'T', 'F', 'S', 'S'][index],
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: isToday || isBest
                                  ? FontWeight.w700
                                  : FontWeight.w400,
                              color: isToday || isBest ? ink : muted,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: card,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Completed vs overdue',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: rate / 100,
                  minHeight: 11,
                  color: ink,
                  backgroundColor: const Color(0xFFFFDAD6),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _LegendDot(color: ink, text: '$completed completed'),
                  _LegendDot(color: danger, text: '$overdue overdue'),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.title,
    required this.subtitle,
    required this.color,
    required this.foreground,
  });

  final String title;
  final String subtitle;
  final Color color;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              title,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: foreground,
              ),
            ),
          ),
          const SizedBox(height: 3),
          Text(subtitle, style: TextStyle(fontSize: 12, color: foreground)),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.text});

  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Container(
        width: 9,
        height: 9,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
      const SizedBox(width: 6),
      Text(text, style: const TextStyle(fontSize: 11, color: muted)),
    ],
  );
}
