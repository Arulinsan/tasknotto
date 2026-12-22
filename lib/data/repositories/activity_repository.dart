import '../../core/database/app_database.dart';

class ActivityRepository {
  ActivityRepository({AppDatabase? database})
    : _database = database ?? AppDatabase.instance;

  final AppDatabase _database;

  Future<void> add(int taskId, String action, String description) async {
    final db = await _database.database;
    await db.insert('task_activities', {
      'task_id': taskId,
      'action': action,
      'description': description,
      'created_at': DateTime.now().toUtc().toIso8601String(),
    });
  }

  Future<List<Map<String, Object?>>> getForTask(int taskId) async {
    final db = await _database.database;
    return db.query(
      'task_activities',
      where: 'task_id = ?',
      whereArgs: [taskId],
      orderBy: 'created_at DESC',
    );
  }
}
