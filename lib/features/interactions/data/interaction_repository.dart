import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

import '../../people/data/person_repository.dart';
import '../../people/domain/person.dart';
import '../domain/interaction.dart';

final interactionRepositoryProvider = Provider<InteractionRepository>((ref) {
  return InteractionRepository(
    ref.watch(databaseProvider),
    ref.watch(personRepositoryProvider),
  );
});

final interactionsStreamProvider = StreamProvider<List<Interaction>>((ref) {
  return ref.watch(interactionRepositoryProvider).watchInteractions();
});

class InteractionRepository {
  InteractionRepository(this._databaseFuture, this._personRepository) {
    _notify();
  }

  final Future<Database> _databaseFuture;
  final PersonRepository _personRepository;
  final _uuid = const Uuid();
  final StreamController<void> _changes = StreamController<void>.broadcast();

  Future<Database> get _db async => _databaseFuture;
  Stream<void> get changes => _changes.stream;

  void _notify() {
    if (!_changes.isClosed) {
      _changes.add(null);
    }
  }

  Future<List<Interaction>> getInteractions() async {
    final db = await _db;
    final rows = await db.rawQuery('''
      SELECT i.*, p.name AS person_name
      FROM interactions i
      LEFT JOIN people p ON p.id = i.person_id
      ORDER BY i.date DESC, i.created_at DESC
    ''');

    return rows.map(_mapRow).toList();
  }

  Stream<List<Interaction>> watchInteractions() async* {
    yield await getInteractions();
    await for (final _ in changes) {
      yield await getInteractions();
    }
  }

  Future<Interaction> addInteraction({
    String? personId,
    required DateTime date,
    required int energyDelta,
    String? note,
    int? durationMinutes,
    String? context,
  }) async {
    final db = await _db;
    final interaction = Interaction(
      id: _uuid.v4(),
      date: date,
      personId: personId?.isEmpty == true ? null : personId,
      energyDelta: Interaction.clampEnergy(energyDelta),
      note: note?.trim().isEmpty == true ? null : note?.trim(),
      createdAt: DateTime.now().millisecondsSinceEpoch,
      durationMinutes: durationMinutes,
      context: context?.trim().isEmpty == true ? null : context?.trim(),
    );

    await db.insert('interactions', {
      'id': interaction.id,
      'date': interaction.date.millisecondsSinceEpoch,
      'person_id': interaction.personId,
      'energy_delta': interaction.energyDelta,
      'note': interaction.note,
      'created_at': interaction.createdAt,
      'duration_minutes': interaction.durationMinutes,
      'context': interaction.context,
    });

    _notify();
    return interaction;
  }

  Future<void> deleteInteraction(String id) async {
    final db = await _db;
    await db.delete('interactions', where: 'id = ?', whereArgs: [id]);
    _notify();
  }

  Future<Interaction?> getById(String id) async {
    final db = await _db;
    final rows = await db.rawQuery('''
      SELECT i.*, p.name AS person_name
      FROM interactions i
      LEFT JOIN people p ON p.id = i.person_id
      WHERE i.id = ?
      LIMIT 1
    ''', [id]);
    if (rows.isEmpty) return null;
    return _mapRow(rows.first);
  }

  Future<List<Person>> peopleForDropdown() => _personRepository.getPeople();

  Interaction _mapRow(Map<String, Object?> row) {
    return Interaction(
      id: row['id'] as String,
      date: DateTime.fromMillisecondsSinceEpoch(row['date'] as int),
      personId: row['person_id'] as String?,
      personName: row['person_name'] as String?,
      energyDelta: row['energy_delta'] as int,
      note: row['note'] as String?,
      createdAt: row['created_at'] as int,
      durationMinutes: row['duration_minutes'] as int?,
      context: row['context'] as String?,
    );
  }

  Future<void> dispose() async {
    await _changes.close();
  }
}
