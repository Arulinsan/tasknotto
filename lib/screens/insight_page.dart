import 'package:material_ui/material_ui.dart';

import '../analytics/insight_calculator.dart';
import '../models/todo_task.dart';
import '../theme/flowtask_colors.dart';
import '../widgets/common_widgets.dart';
import '../widgets/insight_charts.dart';

class InsightPage extends StatelessWidget {
  const InsightPage({
    required this.tasks,
    required this.range,
    required this.dailyTaskTarget,
    required this.onRangeChanged,
    super.key,
  });

  final List<TodoTask> tasks;
  final InsightDateRange range;
  final int dailyTaskTarget;
  final ValueChanged<InsightDateRange> onRangeChanged;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 118),
      children: [
        InsightContent(
          tasks: tasks,
          range: range,
          dailyTaskTarget: dailyTaskTarget,
          onRangeChanged: onRangeChanged,
        ),
      ],
    );
  }
}

class InsightContent extends StatelessWidget {
  const InsightContent({
    required this.tasks,
    required this.range,
    required this.dailyTaskTarget,
    required this.onRangeChanged,
    super.key,
  });

  final List<TodoTask> tasks;
  final InsightDateRange range;
  final int dailyTaskTarget;
  final ValueChanged<InsightDateRange> onRangeChanged;

  @override
  Widget build(BuildContext context) {
    final report = const InsightCalculator().calculate(
      tasks: tasks,
      range: range,
      now: DateTime.now(),
      dailyTaskTarget: dailyTaskTarget,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Header(report: report, range: range, onRangeChanged: onRangeChanged),
        const SizedBox(height: 16),
        _ProductivityScoreCard(report: report),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _QuickStatCard(
                title: '${report.completedTasks}',
                label: 'Completed tasks',
                background: lavender,
                foreground: onLavender,
                icon: Icons.check_circle_outline,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _QuickStatCard(
                title: _formatDuration(report.focusMinutes),
                label: 'Estimated focus time',
                background: butter,
                foreground: onButter,
                icon: Icons.schedule,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        _SectionCard(
          title: 'Productivity trend',
          subtitle: 'Daily completed tasks',
          trailing: _WeeklyChangeBadge(report: report),
          child: ProductivityTrendChart(
            currentWeek: report.currentWeekDailyCounts,
            previousWeek: report.previousWeekDailyCounts,
            currentTotal: report.currentWeekTotal,
            previousTotal: report.previousWeekTotal,
          ),
        ),
        const SizedBox(height: 14),
        _SectionCard(
          title: 'Task completion',
          trailing: Text(
            '${report.totalTasks} total',
            style: Theme.of(context).textTheme.labelMedium,
          ),
          child: Column(
            children: [
              TaskStatusProgressBar(
                completed: report.completedTasks,
                inProgress: report.inProgressTasks,
                pending: report.pendingTasks,
                overdue: report.overdueTasks,
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: _StatusCount(
                      label: 'Completed',
                      count: report.completedTasks,
                      total: report.totalTasks,
                      color: onLime,
                    ),
                  ),
                  Expanded(
                    child: _StatusCount(
                      label: 'In progress',
                      count: report.inProgressTasks,
                      total: report.totalTasks,
                      color: onLavender,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 11),
              Row(
                children: [
                  Expanded(
                    child: _StatusCount(
                      label: 'Pending',
                      count: report.pendingTasks,
                      total: report.totalTasks,
                      color: onButter,
                    ),
                  ),
                  Expanded(
                    child: _StatusCount(
                      label: 'Overdue',
                      count: report.overdueTasks,
                      total: report.totalTasks,
                      color: danger,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _SectionCard(
          title: 'Productivity by day',
          child: DailyProductivityChart(
            counts: report.currentWeekDailyCounts,
            average: report.averageCompletedPerDay,
            bestDayIndex: report.bestDayIndex,
            bestDayCount: report.bestDayCount,
          ),
        ),
        const SizedBox(height: 14),
        _SectionCard(
          title: 'Project distribution',
          trailing: Text(
            '${report.completedTasks} done',
            style: Theme.of(context).textTheme.labelMedium,
          ),
          child: report.projects.isEmpty
              ? Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    'No completed tasks in this date range.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                )
              : Column(
                  children: [
                    for (
                      var index = 0;
                      index < report.projects.length;
                      index++
                    ) ...[
                      if (index > 0) const SizedBox(height: 12),
                      _ProjectDistributionRow(project: report.projects[index]),
                    ],
                  ],
                ),
        ),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.report,
    required this.range,
    required this.onRangeChanged,
  });

  final InsightReport report;
  final InsightDateRange range;
  final ValueChanged<InsightDateRange> onRangeChanged;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        _formatDateRange(report.rangeStart, report.rangeEnd),
        style: Theme.of(context).textTheme.labelMedium,
      ),
      const SizedBox(height: 3),
      Row(
        children: [
          Expanded(
            child: Text(
              'Insight',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            decoration: BoxDecoration(
              color: card,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: line),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<InsightDateRange>(
                key: const ValueKey('insight-date-range'),
                value: range,
                isDense: true,
                icon: const Icon(Icons.expand_more, size: 17),
                style: Theme.of(context).textTheme.labelMedium,
                items: [
                  for (final option in InsightDateRange.values)
                    DropdownMenuItem(value: option, child: Text(option.label)),
                ],
                onChanged: (value) {
                  if (value != null) onRangeChanged(value);
                },
              ),
            ),
          ),
        ],
      ),
    ],
  );
}

class _ProductivityScoreCard extends StatelessWidget {
  const _ProductivityScoreCard({required this.report});

  final InsightReport report;

  @override
  Widget build(BuildContext context) {
    final difference = report.scoreDifference;
    final differenceText =
        '${difference > 0 ? '+' : ''}$difference pts vs ${report.range.days == 7 ? 'last week' : 'previous period'}';
    return Container(
      padding: const EdgeInsets.all(17),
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
                const Text(
                  'Productivity score',
                  style: TextStyle(
                    color: onLime,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 5),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${report.productivityScore}',
                      style: const TextStyle(
                        color: onLime,
                        fontSize: 34,
                        height: 1,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.only(left: 4, bottom: 3),
                      child: Text('/100', style: TextStyle(color: onLime)),
                    ),
                  ],
                ),
                const SizedBox(height: 7),
                Text(
                  differenceText,
                  style: const TextStyle(
                    color: onLime,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 3),
                const Text(
                  '70% completion + 30% goal progress',
                  style: TextStyle(color: onLime, fontSize: 9),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: card,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${report.completionRate}%',
                  style: const TextStyle(
                    color: ink,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'completion rate',
                style: TextStyle(color: onLime, fontSize: 10),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _QuickStatCard extends StatelessWidget {
  const _QuickStatCard({
    required this.title,
    required this.label,
    required this.background,
    required this.foreground,
    required this.icon,
  });

  final String title;
  final String label;
  final Color background;
  final Color foreground;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minHeight: 82),
    padding: const EdgeInsets.all(13),
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(18),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 14, color: foreground),
            const SizedBox(width: 5),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: foreground, fontSize: 10),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            title,
            style: TextStyle(
              color: foreground,
              fontSize: 21,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    ),
  );
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.child,
    this.subtitle,
    this.trailing,
  });

  final String title;
  final String? subtitle;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: card,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: line.withValues(alpha: .65)),
      boxShadow: const [
        BoxShadow(
          color: Color(0x071E1F24),
          blurRadius: 10,
          offset: Offset(0, 3),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.titleMedium),
                  if (subtitle case final subtitleText?) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitleText,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ],
              ),
            ),
            trailing ?? const SizedBox.shrink(),
          ],
        ),
        const SizedBox(height: 14),
        child,
      ],
    ),
  );
}

class _WeeklyChangeBadge extends StatelessWidget {
  const _WeeklyChangeBadge({required this.report});

  final InsightReport report;

  @override
  Widget build(BuildContext context) {
    final change = report.weeklyChangePercent;
    final label = change == null
        ? report.currentWeekTotal > 0
              ? 'New activity'
              : 'No activity'
        : '${change > 0 ? '+' : ''}${change.toStringAsFixed(0)}% vs last week';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: lime,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: onLime,
          fontSize: 9,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _StatusCount extends StatelessWidget {
  const _StatusCount({
    required this.label,
    required this.count,
    required this.total,
    required this.color,
  });

  final String label;
  final int count;
  final int total;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final percent = total == 0 ? 0 : (count / total * 100).round();
    return Row(
      children: [
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
        Text(
          '$count',
          style: Theme.of(context).textTheme.labelMedium
              ?.copyWith(color: ink, fontWeight: FontWeight.w600),
        ),
        const SizedBox(width: 4),
        Text(
          '$percent%',
          style: Theme.of(context).textTheme.labelSmall?.copyWith(color: muted),
        ),
      ],
    );
  }
}

class _ProjectDistributionRow extends StatelessWidget {
  const _ProjectDistributionRow({required this.project});

  final ProjectInsight project;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Row(
        children: [
          Expanded(
            child: Text(
              project.name,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
          Text(
            '${project.completed}  ·  ${project.percentage.round()}%',
            style: Theme.of(context).textTheme.labelSmall
                ?.copyWith(color: muted),
          ),
        ],
      ),
      const SizedBox(height: 6),
      ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: LinearProgressIndicator(
          value: (project.percentage / 100).clamp(0, 1),
          minHeight: 6,
          backgroundColor: line,
          color: projectColor(project.name).$1,
        ),
      ),
    ],
  );
}

String _formatDuration(int minutes) {
  final hours = minutes ~/ 60;
  final remainingMinutes = minutes % 60;
  return hours == 0 ? '${remainingMinutes}m' : '${hours}h ${remainingMinutes}m';
}

String _formatDateRange(DateTime start, DateTime end) {
  if (start.month == end.month && start.year == end.year) {
    return '${monthName(start).substring(0, 3)} ${start.day}–${end.day}, ${end.year}';
  }
  return '${monthName(start).substring(0, 3)} ${start.day} – ${monthName(end).substring(0, 3)} ${end.day}, ${end.year}';
}
