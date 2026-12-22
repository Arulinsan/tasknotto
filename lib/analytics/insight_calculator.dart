import '../models/todo_task.dart';

enum InsightDateRange {
  last7Days(label: 'Last 7 days', days: 7),
  last30Days(label: 'Last 30 days', days: 30),
  last90Days(label: 'Last 90 days', days: 90);

  const InsightDateRange({required this.label, required this.days});

  final String label;
  final int days;
}

class ProjectInsight {
  const ProjectInsight({
    required this.name,
    required this.completed,
    required this.percentage,
  });

  final String name;
  final int completed;
  final double percentage;
}

class InsightReport {
  const InsightReport({
    required this.range,
    required this.rangeStart,
    required this.rangeEnd,
    required this.totalTasks,
    required this.completedTasks,
    required this.inProgressTasks,
    required this.pendingTasks,
    required this.overdueTasks,
    required this.completionRate,
    required this.productivityScore,
    required this.previousProductivityScore,
    required this.focusMinutes,
    required this.currentWeekDailyCounts,
    required this.previousWeekDailyCounts,
    required this.weeklyChangePercent,
    required this.averageCompletedPerDay,
    required this.bestDayIndex,
    required this.bestDayCount,
    required this.projects,
  });

  final InsightDateRange range;
  final DateTime rangeStart;
  final DateTime rangeEnd;
  final int totalTasks;
  final int completedTasks;
  final int inProgressTasks;
  final int pendingTasks;
  final int overdueTasks;
  final int completionRate;
  final int productivityScore;
  final int previousProductivityScore;
  final int focusMinutes;
  final List<int> currentWeekDailyCounts;
  final List<int> previousWeekDailyCounts;
  final double? weeklyChangePercent;
  final double averageCompletedPerDay;
  final int bestDayIndex;
  final int bestDayCount;
  final List<ProjectInsight> projects;

  int get scoreDifference => productivityScore - previousProductivityScore;

  int get currentWeekTotal =>
      currentWeekDailyCounts.fold<int>(0, (sum, count) => sum + count);

  int get previousWeekTotal =>
      previousWeekDailyCounts.fold<int>(0, (sum, count) => sum + count);
}

class InsightCalculator {
  const InsightCalculator();

  InsightReport calculate({
    required List<TodoTask> tasks,
    required InsightDateRange range,
    required DateTime now,
    required int dailyTaskTarget,
  }) {
    final today = DateTime(now.year, now.month, now.day);
    final rangeStart = today.subtract(Duration(days: range.days - 1));
    final rangeEndExclusive = today.add(const Duration(days: 1));
    final previousStart = rangeStart.subtract(Duration(days: range.days));
    final previousEndExclusive = rangeStart;
    final uniqueTasks = _uniqueTasks(tasks);

    final current = _periodStats(
      tasks: uniqueTasks,
      start: rangeStart,
      endExclusive: rangeEndExclusive,
      asOf: now,
      days: range.days,
      dailyTaskTarget: dailyTaskTarget,
    );
    final previous = _periodStats(
      tasks: uniqueTasks,
      start: previousStart,
      endExclusive: previousEndExclusive,
      asOf: previousEndExclusive.subtract(const Duration(microseconds: 1)),
      days: range.days,
      dailyTaskTarget: dailyTaskTarget,
    );

    final weekStart = today.subtract(Duration(days: today.weekday - 1));
    final previousWeekStart = weekStart.subtract(const Duration(days: 7));
    final currentWeekDaily = _dailyCompletionCounts(uniqueTasks, weekStart);
    final previousWeekDaily = _dailyCompletionCounts(
      uniqueTasks,
      previousWeekStart,
    );
    final currentWeekTotal = _sum(currentWeekDaily);
    final previousWeekTotal = _sum(previousWeekDaily);
    final maxCount = currentWeekDaily.fold<int>(
      0,
      (maximum, count) => count > maximum ? count : maximum,
    );
    final bestDay = maxCount == 0 ? -1 : currentWeekDaily.indexOf(maxCount);

    return InsightReport(
      range: range,
      rangeStart: rangeStart,
      rangeEnd: today,
      totalTasks: current.total,
      completedTasks: current.completed,
      inProgressTasks: current.inProgress,
      pendingTasks: current.pending,
      overdueTasks: current.overdue,
      completionRate: current.completionRate,
      productivityScore: current.score,
      previousProductivityScore: previous.score,
      focusMinutes: current.focusMinutes,
      currentWeekDailyCounts: currentWeekDaily,
      previousWeekDailyCounts: previousWeekDaily,
      weeklyChangePercent: previousWeekTotal == 0
          ? null
          : (currentWeekTotal - previousWeekTotal) / previousWeekTotal * 100,
      averageCompletedPerDay: currentWeekTotal / 7,
      bestDayIndex: bestDay,
      bestDayCount: maxCount,
      projects: current.projects,
    );
  }

  List<TodoTask> _uniqueTasks(List<TodoTask> tasks) {
    final unique = <Object, TodoTask>{};
    for (final task in tasks) {
      unique.putIfAbsent(task.id ?? task, () => task);
    }
    return unique.values.toList(growable: false);
  }

  _PeriodStats _periodStats({
    required List<TodoTask> tasks,
    required DateTime start,
    required DateTime endExclusive,
    required DateTime asOf,
    required int days,
    required int dailyTaskTarget,
  }) {
    final completed = tasks
        .where((task) {
          final completedAt = task.completedAt;
          return _isCompleted(task) &&
              completedAt != null &&
              _contains(start, endExclusive, completedAt);
        })
        .toList(growable: false);
    final open = tasks
        .where((task) {
          return !_isCompleted(task) &&
              _containsDate(start, endExclusive, task.dueDate);
        })
        .toList(growable: false);

    var inProgress = 0;
    var pending = 0;
    var overdue = 0;
    for (final task in open) {
      if (_isOverdue(task, asOf)) {
        overdue++;
      } else if (_isInProgress(task)) {
        inProgress++;
      } else {
        pending++;
      }
    }

    final total = completed.length + inProgress + pending + overdue;
    final completionRate = total == 0
        ? 0
        : (completed.length / total * 100).round();
    final target = dailyTaskTarget < 1 ? 1 : dailyTaskTarget;
    final targetAttainment = (completed.length / (days * target) * 100).clamp(
      0,
      100,
    );
    final score = (completionRate * .7 + targetAttainment * .3).round();
    final focusMinutes = completed.fold<int>(
      0,
      (sum, task) => sum + (task.duration > 0 ? task.duration : 0),
    );
    final projectCounts = <String, int>{};
    for (final task in completed) {
      final projectName = task.project.trim().isEmpty
          ? 'Unassigned'
          : task.project.trim();
      projectCounts.update(
        projectName,
        (count) => count + 1,
        ifAbsent: () => 1,
      );
    }
    final projects =
        projectCounts.entries
            .map(
              (entry) => ProjectInsight(
                name: entry.key,
                completed: entry.value,
                percentage: completed.isEmpty
                    ? 0
                    : entry.value / completed.length * 100,
              ),
            )
            .toList()
          ..sort((first, second) {
            final countOrder = second.completed.compareTo(first.completed);
            return countOrder != 0
                ? countOrder
                : first.name.compareTo(second.name);
          });

    return _PeriodStats(
      total: total,
      completed: completed.length,
      inProgress: inProgress,
      pending: pending,
      overdue: overdue,
      completionRate: completionRate,
      score: score,
      focusMinutes: focusMinutes,
      projects: projects,
    );
  }

  List<int> _dailyCompletionCounts(List<TodoTask> tasks, DateTime firstDay) {
    return List<int>.generate(7, (index) {
      final day = firstDay.add(Duration(days: index));
      return tasks.where((task) {
        final completedAt = task.completedAt;
        return _isCompleted(task) &&
            completedAt != null &&
            sameDay(completedAt, day);
      }).length;
    }, growable: false);
  }

  bool _isCompleted(TodoTask task) =>
      task.completed || task.status.toLowerCase() == 'completed';

  bool _isInProgress(TodoTask task) {
    final status = task.status.toLowerCase().replaceAll('-', '_').trim();
    return status == 'in_progress' || status == 'in progress';
  }

  bool _isOverdue(TodoTask task, DateTime asOf) {
    final (hour, minute) = parseTaskTime(
      task.time,
      fallbackHour: 23,
      fallbackMinute: 59,
    );
    final deadline = DateTime(
      task.dueDate.year,
      task.dueDate.month,
      task.dueDate.day,
      hour,
      minute,
    );
    return deadline.isBefore(asOf);
  }

  bool _contains(DateTime start, DateTime endExclusive, DateTime value) =>
      !value.isBefore(start) && value.isBefore(endExclusive);

  bool _containsDate(DateTime start, DateTime endExclusive, DateTime value) {
    final date = DateTime(value.year, value.month, value.day);
    return !date.isBefore(start) && date.isBefore(endExclusive);
  }

  int _sum(List<int> values) =>
      values.fold<int>(0, (sum, value) => sum + value);
}

class _PeriodStats {
  const _PeriodStats({
    required this.total,
    required this.completed,
    required this.inProgress,
    required this.pending,
    required this.overdue,
    required this.completionRate,
    required this.score,
    required this.focusMinutes,
    required this.projects,
  });

  final int total;
  final int completed;
  final int inProgress;
  final int pending;
  final int overdue;
  final int completionRate;
  final int score;
  final int focusMinutes;
  final List<ProjectInsight> projects;
}
