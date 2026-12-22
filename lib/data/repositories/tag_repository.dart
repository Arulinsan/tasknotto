import 'package:sqflite_common/sqlite_api.dart';

import '../../core/database/app_database.dart';

class TagRepository {
  TagRepository({AppDatabase? database})
    : _database = database ?? AppDatabase.instance;

  final AppDatabase _database;

  Future<List<String>> getAll() async {
    final db = await _database.database;
    final rows = await db.query('tags', orderBy: 'name ASC');
    return rows.map((row) => row['name']! as String).toList();
  }

  Future<int> findOrCreate(String name) async {
    final db = await _database.database;
    final existing = await db.query(
      'tags',
      where: 'name = ?',
      whereArgs: [name],
      limit: 1,
    );
    if (existing.isNotEmpty) return existing.first['id']! as int;
    return db.insert('tags', {'name': name.trim()});
  }

  Future<void> replaceTaskTags(int taskId, List<String> tagNames) async {
    final db = await _database.database;
    await db.delete('task_tags', where: 'task_id = ?', whereArgs: [taskId]);
    for (final name in tagNames) {
      final tagId = await findOrCreate(name);
      await db.insert('task_tags', {
        'task_id': taskId,
        'tag_id': tagId,
      }, conflictAlgorithm: ConflictAlgorithm.ignore);
    }
  }
}
