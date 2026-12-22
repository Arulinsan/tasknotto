import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite_common/sqlite_api.dart';

import 'database_factory.dart';

class AppDatabase {
  AppDatabase._();

  static AppDatabase? _instance;
  static Database? _database;

  static AppDatabase get instance => _instance ??= AppDatabase._();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _open();
    return _database!;
  }

  Future<void> close() async {
    await _database?.close();
    _database = null;
  }

  Future<Database> _open() async {
    final String path;
    if (kIsWeb) {
      path = 'flowtask.db';
    } else {
      final directory = await getApplicationDocumentsDirectory();
      path = join(directory.path, 'flowtask.db');
    }

    return openFlowTaskDatabase(path).then((database) async {
      await database.execute('PRAGMA foreign_keys = ON');
      await _createTables(database);
      await _seedProjects(database);
      return database;
    });
  }

  Future<void> _createTables(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS projects (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL UNIQUE,
        color TEXT,
        created_at TEXT
      )
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS tags (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL UNIQUE,
        color TEXT
      )
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS tasks (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        description TEXT,
        project_id INTEGER,
        priority TEXT,
        status TEXT DEFAULT 'todo',
        due_date TEXT,
        start_time TEXT,
        duration_minutes INTEGER DEFAULT 30,
        reminder_minutes INTEGER,
        repeat_type TEXT DEFAULT 'none',
        completed_at TEXT,
        created_at TEXT,
        updated_at TEXT,
        FOREIGN KEY(project_id) REFERENCES projects(id) ON DELETE SET NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS task_tags (
        task_id INTEGER NOT NULL,
        tag_id INTEGER NOT NULL,
        PRIMARY KEY(task_id, tag_id),
        FOREIGN KEY(task_id) REFERENCES tasks(id) ON DELETE CASCADE,
        FOREIGN KEY(tag_id) REFERENCES tags(id) ON DELETE CASCADE
      )
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS task_activities (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        task_id INTEGER NOT NULL,
        action TEXT,
        description TEXT,
        created_at TEXT,
        FOREIGN KEY(task_id) REFERENCES tasks(id) ON DELETE CASCADE
      )
    ''');
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_tasks_due_date ON tasks(due_date)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_tasks_status ON tasks(status)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_tasks_project_id ON tasks(project_id)',
    );
  }

  Future<void> _seedProjects(Database db) async {
    const projects = [
      ('App Dev', '#DDE0A8'),
      ('Work', '#C9C3EE'),
      ('Learning', '#C9C3EE'),
      ('Personal', '#B9E4C9'),
    ];
    for (final project in projects) {
      await db.insert('projects', {
        'name': project.$1,
        'color': project.$2,
        'created_at': DateTime.now().toUtc().toIso8601String(),
      }, conflictAlgorithm: ConflictAlgorithm.ignore);
    }
  }
}
