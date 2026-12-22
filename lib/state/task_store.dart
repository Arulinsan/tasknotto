import 'package:flutter/foundation.dart';

import '../data/repositories/activity_repository.dart';
import '../data/repositories/project_repository.dart';
import '../data/repositories/tag_repository.dart';
import '../data/repositories/task_repository.dart';
import '../models/todo_task.dart';
import '../core/notifications/notification_service.dart';

class TaskStore extends ChangeNotifier {
  TaskStore({
    TaskRepository? taskRepository,
    ProjectRepository? projectRepository,
    TagRepository? tagRepository,
    ActivityRepository? activityRepository,
  }) : _tasks = taskRepository ?? TaskRepository(),
       _projects = projectRepository ?? ProjectRepository(),
       _tags = tagRepository ?? TagRepository(),
       _activities = activityRepository ?? ActivityRepository();

  final TaskRepository _tasks;
  final ProjectRepository _projects;
  final TagRepository _tags;
  final ActivityRepository _activities;

  List<TodoTask> tasks = [];
  List<String> projects = [];
  List<String> tags = [];
  bool loading = true;
  String? error;

  Future<void> initialize() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      await refresh();
    } catch (error) {
      this.error = error.toString();
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> refresh() async {
    try {
      tasks = await _tasks.getAll();
      projects = (await _projects.getAll())
          .map((row) => row['name']! as String)
          .toList();
      tags = await _tags.getAll();
      error = null;
    } catch (error) {
      this.error = error.toString();
    }
    notifyListeners();
  }

  Future<TodoTask> create(TodoTask task) async {
    final created = await _tasks.create(task);
    await _syncReminder(created);
    await refresh();
    return created;
  }

  Future<TodoTask> update(TodoTask task) async {
    final updated = await _tasks.update(task);
    await _syncReminder(updated);
    await refresh();
    return updated;
  }

  Future<void> delete(TodoTask task) async {
    if (task.id == null) return;
    await _tasks.delete(task.id!);
    await NotificationService.instance.cancel(task.id!);
    await refresh();
  }

  Future<TodoTask> toggle(TodoTask task) async {
    final updated = await _tasks.setCompleted(task, !task.completed);
    if (updated.completed && updated.id != null) {
      await NotificationService.instance.cancel(updated.id!);
      final nextDate = nextRepeatDate(task.dueDate, task.repeatType);
      if (nextDate != null) {
        final nextTask = await _tasks.create(
          TodoTask(
            title: task.title,
            project: task.project,
            dueDate: nextDate,
            time: task.time,
            duration: task.duration,
            priority: task.priority,
            notes: task.notes,
            reminderMinutes: task.reminderMinutes,
            repeatType: task.repeatType,
            tags: task.tags,
          ),
        );
        await _syncReminder(nextTask);
      }
    } else {
      await _syncReminder(updated);
    }
    await refresh();
    return updated;
  }

  Future<TodoTask> reschedule(TodoTask task, DateTime date, String time) async {
    final updated = await _tasks.reschedule(task, date, time);
    await _syncReminder(updated);
    await refresh();
    return updated;
  }

  Future<TodoTask> setPriority(TodoTask task, String priority) async {
    final updated = await _tasks.setPriority(task, priority);
    await refresh();
    return updated;
  }

  Future<void> resyncReminders({required bool enabled}) async {
    for (final task in tasks) {
      if (task.id == null) continue;
      if (!enabled || task.completed || task.reminderMinutes == null) {
        await NotificationService.instance.cancel(task.id!);
      } else {
        await _syncReminder(task);
      }
    }
  }

  Future<void> _syncReminder(TodoTask task) async {
    if (task.id == null) return;
    await NotificationService.instance.cancel(task.id!);
    if (task.completed || task.reminderMinutes == null) return;
    final scheduled = task.dueDateTime.subtract(
      Duration(minutes: task.reminderMinutes!),
    );
    try {
      await NotificationService.instance.schedule(
        id: task.id!,
        title: 'Tasknotto reminder',
        body: task.title,
        scheduledDate: scheduled,
      );
    } catch (error) {
      this.error = 'Could not schedule reminder: $error';
      notifyListeners();
    }
  }

  Future<List<Map<String, Object?>>> activities(TodoTask task) async {
    if (task.id == null) return [];
    return _activities.getForTask(task.id!);
  }
}
