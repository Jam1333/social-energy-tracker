import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

import '../../db/app_database.dart';
import '../domain/person.dart';

final databaseProvider = Provider<Future<Database>>((ref) {
  return AppDatabase.instance.database;
});

final personRepositoryProvider = Provider<PersonRepository>((ref) {
  return PersonRepository(ref.watch(databaseProvider));
});

final peopleStreamProvider = StreamProvider<List<Person>>((ref) {
  return ref.watch(personRepositoryProvider).watchPeople();
});

class PersonRepository {
  PersonRepository(this._databaseFuture) {
    _notify();
  }

  final Future<Database> _databaseFuture;
  final _uuid = const Uuid();
  final StreamController<void> _changes = StreamController<void>.broadcast();

  Future<Database> get _db async => _databaseFuture;

  Stream<void> get changes => _changes.stream;

  void _notify() {
    if (!_changes.isClosed) {
      _changes.add(null);
    }
  }

  Stream<List<Person>> watchPeople() async* {
    yield await getPeople();
    await for (final _ in changes) {
      yield await getPeople();
    }
  }

  Future<List<Person>> getPeople() async {
    final db = await _db;
    final rows = await db.query(
      'people',
      orderBy: 'name COLLATE NOCASE ASC',
    );
    return rows
        .map(
          (row) => Person(
            id: row['id'] as String,
            name: row['name'] as String,
            createdAt: row['created_at'] as int,
          ),
        )
        .toList();
  }

  Future<Person> upsertPerson({
    String? id,
    required String name,
  }) async {
    final db = await _db;
    final person = Person(
      id: id ?? _uuid.v4(),
      name: name.trim(),
      createdAt: DateTime.now().millisecondsSinceEpoch,
    );

    await db.insert(
      'people',
      {
        'id': person.id,
        'name': person.name,
        'created_at': person.createdAt,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );

    _notify();
    return person;
  }

  Future<void> deletePerson(String id) async {
    final db = await _db;
    await db.delete('people', where: 'id = ?', whereArgs: [id]);
    _notify();
  }

  Future<Person?> getById(String id) async {
    final db = await _db;
    final rows = await db.query('people', where: 'id = ?', whereArgs: [id], limit: 1);
    if (rows.isEmpty) return null;
    final row = rows.first;
    return Person(
      id: row['id'] as String,
      name: row['name'] as String,
      createdAt: row['created_at'] as int,
    );
  }

  Future<void> dispose() async {
    await _changes.close();
  }
}
