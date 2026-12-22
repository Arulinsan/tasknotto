import 'package:flutter_test/flutter_test.dart';
import 'package:todolist/models/todo_task.dart';

void main() {
  test('sameDay compares only the calendar date', () {
    expect(
      sameDay(DateTime(2026, 12, 10, 8), DateTime(2026, 12, 10, 22)),
      isTrue,
    );
    expect(sameDay(DateTime(2026, 12, 10), DateTime(2026, 12, 11)), isFalse);
  });

  test('dateKey and dateFromKey preserve local date', () {
    final date = DateTime(2028, 2, 29);
    expect(dateKey(date), '2028-02-29');
    expect(sameDay(dateFromKey(dateKey(date)), date), isTrue);
  });

  test('next repeat date advances by the selected schedule', () {
    expect(
      dateKey(nextRepeatDate(DateTime(2026, 12, 10), 'daily')!),
      '2026-12-11',
    );
    expect(
      dateKey(nextRepeatDate(DateTime(2026, 12, 10), 'weekly')!),
      '2026-12-17',
    );
    expect(
      dateKey(nextRepeatDate(DateTime(2026, 1, 31), 'monthly')!),
      '2026-02-28',
    );
    expect(nextRepeatDate(DateTime(2026, 12, 10), 'none'), isNull);
  });

  test('focus includes high priority and tasks due within one hour', () {
    final now = DateTime(2026, 12, 11, 10);
    TodoTask task({
      required DateTime date,
      required String time,
      String priority = 'Medium',
      bool completed = false,
    }) => TodoTask(
      title: 'Focus test',
      project: 'Work',
      dueDate: date,
      time: time,
      duration: 30,
      priority: priority,
      completed: completed,
    );

    expect(task(date: now, time: '10:45').isFocusAt(now), isTrue);
    expect(task(date: now, time: '12:00').isFocusAt(now), isFalse);
    expect(
      task(
        date: DateTime(2027, 1, 1),
        time: '09:00',
        priority: 'High',
      ).isFocusAt(now),
      isTrue,
    );
    expect(
      task(
        date: now,
        time: '10:00',
        priority: 'High',
        completed: true,
      ).isFocusAt(now),
      isFalse,
    );
  });

  test('copyWith preserves task fields and updates selected fields', () {
    final task = TodoTask(
      id: 7,
      title: 'Test task',
      project: 'Work',
      dueDate: DateTime(2026, 12, 10),
      time: '09:30',
      duration: 45,
      priority: 'High',
    );
    final updated = task.copyWith(title: 'Updated', completed: true);

    expect(updated.id, 7);
    expect(updated.title, 'Updated');
    expect(updated.completed, isTrue);
    expect(updated.project, 'Work');
  });

  test('completion percentage is safely zero when no tasks exist', () {
    int percentage(int completed, int total) =>
        total == 0 ? 0 : (completed / total * 100).round();

    expect(percentage(0, 0), 0);
    expect(percentage(3, 4), 75);
  });
}
