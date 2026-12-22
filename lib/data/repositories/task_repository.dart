import 'package:sqflite_common/sqlite_api.dart';

import '../../core/database/app_database.dart';
import '../../models/todo_task.dart';
import 'activity_repository.dart';
import 'project_repository.dart';

class TaskRepository {
  TaskRepository({
    AppDatabase? database,
    ProjectRepository? projectRepository,
    ActivityRepository? activityRepository,
  }) : _database = database ?? AppDatabase.instance,
       _projects = projectRepository ?? ProjectRepository(database: database),
       _activities =
           activityRepository ?? ActivityRepository(database: database);

  final AppDatabase _database;
  final ProjectRepository _projects;
  final ActivityRepository _activities;

  Future<List<TodoTask>> getAll() async {
    final db = await _database.database;
    final rows = await db.rawQuery('''
      SELECT t.*, p.name AS project_name
      FROM tasks t
      LEFT JOIN projects p ON p.id = t.project_id
      ORDER BY
        CASE WHEN t.status = 'completed' THEN 1 ELSE 0 END,
        t.due_date ASC,
        COALESCE(t.start_time, '99:99') ASC
    ''');
    if (rows.isEmpty) return const [];

    // Batch-load all task tags in a single query to avoid N+1 reads.
    final tagRows = await db.rawQuery('''
      SELECT tt.task_id, tg.name
      FROM task_tags tt
      INNER JOIN tags tg ON tg.id = tt.tag_id
      ORDER BY tg.name ASC
    ''');
    final tagsByTaskId = <int, List<String>>{};
    for (final tagRow in tagRows) {
      final taskId = tagRow['task_id']! as int;
      final name = tagRow['name']! as String;
      tagsByTaskId.putIfAbsent(taskId, () => []).add(name);
    }

    return rows
        .map((row) {
          final id = row['id']! as int;
          return _mapRow(row, tagsByTaskId[id] ?? const []);
        })
        .toList(growable: false);
  }

  Future<TodoTask?> getById(int id) async {
    final db = await _database.database;
    final rows = await db.rawQuery(
      '''
      SELECT t.*, p.name AS project_name
      FROM tasks t
      LEFT JOIN projects p ON p.id = t.project_id
      WHERE t.id = ?
      LIMIT 1
    ''',
      [id],
    );
    if (rows.isEmpty) return null;
    return _fromRow(rows.first);
  }

  Future<TodoTask> create(TodoTask task) async {
    final db = await _database.database;
    final projectId = await _projects.findOrCreate(task.project);
    late int id;
    await db.transaction((txn) async {
      final now = DateTime.now().toUtc().toIso8601String();
      id = await txn.insert('tasks', {
        ...task.toDatabaseMap(projectId: projectId),
        'created_at': now,
        'updated_at': now,
      });
      await _replaceTagsInTransaction(txn, id, task.tags);
      await txn.insert('task_activities', {
        'task_id': id,
        'action': 'created',
        'description': 'Task created',
        'created_at': now,
      });
    });
    return (await getById(id))!;
  }

  Future<TodoTask> update(TodoTask task) async {
    if (task.id == null) throw ArgumentError('Cannot update a task without id');
    final db = await _database.database;
    final projectId = await _projects.findOrCreate(task.project);
    await db.transaction((txn) async {
      final now = DateTime.now().toUtc().toIso8601String();
      await txn.update(
        'tasks',
        {...task.toDatabaseMap(projectId: projectId), 'updated_at': now},
        where: 'id = ?',
        whereArgs: [task.id],
      );
      await _replaceTagsInTransaction(txn, task.id!, task.tags);
      await txn.insert('task_activities', {
        'task_id': task.id,
        'action': 'edited',
        'description': 'Task edited',
        'created_at': now,
      });
    });
    return (await getById(task.id!))!;
  }

  Future<void> delete(int id) async {
    final db = await _database.database;
    await db.delete('tasks', where: 'id = ?', whereArgs: [id]);
  }

  Future<TodoTask> setCompleted(TodoTask task, bool completed) async {
    if (task.id == null) throw ArgumentError('Cannot update a task without id');
    final db = await _database.database;
    final now = DateTime.now().toUtc();
    await db.transaction((txn) async {
      await txn.update(
        'tasks',
        {
          'status': completed ? 'completed' : 'todo',
          'completed_at': completed ? now.toIso8601String() : null,
          'updated_at': now.toIso8601String(),
        },
        where: 'id = ?',
        whereArgs: [task.id],
      );
      await txn.insert('task_activities', {
        'task_id': task.id,
        'action': completed ? 'completed' : 'reopened',
        'description': completed ? 'Task marked as completed' : 'Task reopened',
        'created_at': now.toIso8601String(),
      });
    });
    return (await getById(task.id!))!;
  }

  Future<TodoTask> reschedule(TodoTask task, DateTime date, String time) async {
    if (task.id == null) throw ArgumentError('Cannot update a task without id');
    final db = await _database.database;
    final now = DateTime.now().toUtc();
    await db.update(
      'tasks',
      {
        'due_date': dateKey(date),
        'start_time': time,
        'updated_at': now.toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [task.id],
    );
    await _activities.add(
      task.id!,
      'rescheduled',
      'Rescheduled to ${dateKey(date)} at $time',
    );
    return (await getById(task.id!))!;
  }

  Future<TodoTask> setPriority(TodoTask task, String priority) async {
    if (task.id == null) throw ArgumentError('Cannot update a task without id');
    final db = await _database.database;
    final now = DateTime.now().toUtc().toIso8601String();
    await db.update(
      'tasks',
      {'priority': priority.toLowerCase(), 'updated_at': now},
      where: 'id = ?',
      whereArgs: [task.id],
    );
    await _activities.add(
      task.id!,
      'priority_changed',
      'Priority changed to $priority',
    );
    return (await getById(task.id!))!;
  }

  Future<void> _replaceTagsInTransaction(
    Transaction txn,
    int taskId,
    List<String> tagNames,
  ) async {
    await txn.delete('task_tags', where: 'task_id = ?', whereArgs: [taskId]);
    for (final name in tagNames) {
      final trimmed = name.trim();
      if (trimmed.isEmpty) continue;
      var tagRows = await txn.query(
        'tags',
        where: 'name = ?',
        whereArgs: [trimmed],
        limit: 1,
      );
      late int tagId;
      if (tagRows.isEmpty) {
        tagId = await txn.insert('tags', {'name': trimmed});
      } else {
        tagId = tagRows.first['id']! as int;
      }
      await txn.insert('task_tags', {
        'task_id': taskId,
        'tag_id': tagId,
      }, conflictAlgorithm: ConflictAlgorithm.ignore);
    }
  }

  Future<TodoTask> _fromRow(Map<String, Object?> row) async {
    final db = await _database.database;
    final id = row['id']! as int;
    final tagRows = await db.rawQuery(
      '''
      SELECT tg.name
      FROM tags tg
      INNER JOIN task_tags tt ON tt.tag_id = tg.id
      WHERE tt.task_id = ?
      ORDER BY tg.name ASC
    ''',
      [id],
    );
    return _mapRow(
      row,
      tagRows.map((tag) => tag['name']! as String).toList(growable: false),
    );
  }

  TodoTask _mapRow(Map<String, Object?> row, List<String> tags) {
    final id = row['id']! as int;
    final status = row['status'] as String? ?? 'todo';
    final priority = row['priority'] as String? ?? 'medium';
    final dueDate = row['due_date'] as String?;
    final completedAt = row['completed_at'] as String?;
    final createdAt = row['created_at'] as String?;
    final updatedAt = row['updated_at'] as String?;
    return TodoTask(
      id: id,
      title: row['title']! as String,
      notes: row['description'] as String? ?? '',
      project: row['project_name'] as String? ?? 'Personal',
      projectId: row['project_id'] as int?,
      dueDate: dueDate == null ? DateTime.now() : dateFromKey(dueDate),
      time: row['start_time'] as String? ?? '09:00',
      duration: row['duration_minutes'] as int? ?? 30,
      priority: priority.isEmpty
          ? 'Medium'
          : '${priority[0].toUpperCase()}${priority.substring(1)}',
      status: status,
      completed: status == 'completed',
      reminderMinutes: row['reminder_minutes'] as int?,
      repeatType: row['repeat_type'] as String? ?? 'none',
      completedAt: completedAt == null
          ? null
          : DateTime.tryParse(completedAt)?.toLocal(),
      createdAt: createdAt == null
          ? null
          : DateTime.tryParse(createdAt)?.toLocal(),
      updatedAt: updatedAt == null
          ? null
          : DateTime.tryParse(updatedAt)?.toLocal(),
      tags: tags,
    );
  }
}
