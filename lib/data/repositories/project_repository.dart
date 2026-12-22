import '../../core/database/app_database.dart';

class ProjectRepository {
  ProjectRepository({AppDatabase? database})
    : _database = database ?? AppDatabase.instance;

  final AppDatabase _database;

  Future<List<Map<String, Object?>>> getAll() async {
    final db = await _database.database;
    return db.query('projects', orderBy: 'name ASC');
  }

  Future<int> findOrCreate(String name) async {
    final db = await _database.database;
    final existing = await db.query(
      'projects',
      where: 'name = ?',
      whereArgs: [name],
      limit: 1,
    );
    if (existing.isNotEmpty) return existing.first['id']! as int;
    return db.insert('projects', {
      'name': name,
      'created_at': DateTime.now().toUtc().toIso8601String(),
    });
  }
}
