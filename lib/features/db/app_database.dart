import 'dart:async';
import 'dart:io' show Platform;

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart'; // Add this import

import '../../core/constants/app_constants.dart';

class AppDatabase {
  AppDatabase._();

  static final AppDatabase instance = AppDatabase._();
  static bool _initialized = false;

  Database? _db;

  // Initialize database factory for desktop platforms
  static Future<void> _initDatabaseFactory() async {
    if (_initialized) return;

    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }
    _initialized = true;
  }

  Future<Database> get database async {
    final existing = _db;
    if (existing != null) return existing;

    // Initialize factory before opening database
    await _initDatabaseFactory();

    final documentsDir = await getApplicationDocumentsDirectory();
    final dbPath = p.join(documentsDir.path, AppConstants.dbName);

    final opened = await openDatabase(
      dbPath,
      version: AppConstants.dbVersion,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE people (
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            created_at INTEGER NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE interactions (
            id TEXT PRIMARY KEY,
            date INTEGER NOT NULL,
            person_id TEXT,
            energy_delta INTEGER NOT NULL,
            note TEXT,
            created_at INTEGER NOT NULL,
            duration_minutes INTEGER,
            context TEXT,
            FOREIGN KEY (person_id) REFERENCES people(id) ON DELETE SET NULL
          )
        ''');

        await db.execute('CREATE INDEX idx_interactions_date ON interactions(date)');
        await db.execute('CREATE INDEX idx_interactions_person ON interactions(person_id)');
        await db.execute('CREATE INDEX idx_interactions_person_date ON interactions(person_id, date)');
        await db.execute('CREATE INDEX idx_people_created_at ON people(created_at)');
      },
    );

    _db = opened;
    return opened;
  }

  Future<void> clearAll() async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('interactions');
      await txn.delete('people');
    });
  }
}
