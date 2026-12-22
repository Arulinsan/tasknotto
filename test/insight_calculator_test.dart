import 'package:flutter_test/flutter_test.dart';
import 'package:todolist/analytics/insight_calculator.dart';
import 'package:todolist/models/todo_task.dart';

void main() {
  const calculator = InsightCalculator();
  final now = DateTime(2026, 12, 12, 12);

  test(
    'uses actual completion dates and derives status and project totals',
    () {
      final tasks = [
        TodoTask(
          id: 1,
          title: 'Completed late',
          project: 'Work',
          dueDate: DateTime(2026, 12, 10),
          time: '09:00',
          duration: 45,
          completed: true,
          status: 'completed',
          completedAt: DateTime(2026, 12, 7, 10),
        ),
        TodoTask(
          id: 2,
          title: 'Work task',
          project: 'Work',
          dueDate: DateTime(2026, 12, 8),
          time: '10:00',
          duration: 60,
          completed: true,
          status: 'completed',
          completedAt: DateTime(2026, 12, 8, 11),
        ),
        TodoTask(
          id: 3,
          title: 'Learning task',
          project: 'Learning',
          dueDate: DateTime(2026, 12, 8),
          time: '13:00',
          duration: 30,
          completed: true,
          status: 'completed',
          completedAt: DateTime(2026, 12, 8, 14),
        ),
        TodoTask(
          id: 4,
          title: 'Previous period',
          project: 'Personal',
          dueDate: DateTime(2026, 11, 30),
          time: '09:00',
          duration: 90,
          completed: true,
          status: 'completed',
          completedAt: DateTime(2026, 12, 1, 10),
        ),
        TodoTask(
          id: 5,
          title: 'Overdue',
          project: 'Work',
          dueDate: DateTime(2026, 12, 10),
          time: '09:00',
          duration: 30,
        ),
        TodoTask(
          id: 6,
          title: 'In progress',
          project: 'Work',
          dueDate: DateTime(2026, 12, 12),
          time: '23:00',
          duration: 30,
          status: 'in_progress',
        ),
        TodoTask(
          id: 7,
          title: 'Pending',
          project: 'Personal',
          dueDate: DateTime(2026, 12, 12),
          time: '23:30',
          duration: 30,
        ),
        TodoTask(
          id: 8,
          title: 'Completed without timestamp',
          project: 'Work',
          dueDate: DateTime(2026, 12, 12),
          time: '09:00',
          duration: 60,
          completed: true,
          status: 'completed',
        ),
      ];

      final report = calculator.calculate(
        tasks: [...tasks, tasks.first],
        range: InsightDateRange.last7Days,
        now: now,
        dailyTaskTarget: 5,
      );

      expect(report.rangeStart, DateTime(2026, 12, 6));
      expect(report.rangeEnd, DateTime(2026, 12, 12));
      expect(report.totalTasks, 6);
      expect(report.completedTasks, 3);
      expect(report.inProgressTasks, 1);
      expect(report.pendingTasks, 1);
      expect(report.overdueTasks, 1);
      expect(report.completionRate, 50);
      expect(report.focusMinutes, 135);
      expect(report.currentWeekDailyCounts.length, 7);
      expect(report.previousWeekDailyCounts.length, 7);
      expect(report.currentWeekTotal, 3);
      expect(report.previousWeekTotal, 1);
      expect(report.weeklyChangePercent, 200);
      expect(report.bestDayIndex, 1);
      expect(report.bestDayCount, 2);
      expect(report.projects.map((project) => project.name), [
        'Work',
        'Learning',
      ]);
      expect(report.projects.first.completed, 2);
      expect(report.projects.first.percentage, closeTo(66.67, .01));
    },
  );

  test('empty data produces safe zero metrics and seven chart points', () {
    final report = calculator.calculate(
      tasks: const [],
      range: InsightDateRange.last30Days,
      now: now,
      dailyTaskTarget: 5,
    );

    expect(report.totalTasks, 0);
    expect(report.completionRate, 0);
    expect(report.productivityScore, 0);
    expect(report.focusMinutes, 0);
    expect(report.weeklyChangePercent, isNull);
    expect(report.bestDayIndex, -1);
    expect(report.projects, isEmpty);
    expect(report.currentWeekDailyCounts, hasLength(7));
    expect(report.previousWeekDailyCounts, hasLength(7));
  });
}
