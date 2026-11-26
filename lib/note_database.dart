import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

import 'note.dart';

class NoteDatabase {
  static final instance = NoteDatabase();
  Database? _database;
  static const _key = 'semana13_notes_v1';

  Future<Database> get database async => _database ??= await openDatabase(
    join(await getDatabasesPath(), 'notes.db'),
    version: 1,
    onCreate: (db, version) => db.execute('''CREATE TABLE notes (
      _id INTEGER PRIMARY KEY AUTOINCREMENT, number INTEGER NOT NULL,
      title TEXT NOT NULL, content TEXT NOT NULL,
      is_favorite INTEGER NOT NULL, created_time TEXT NOT NULL)'''),
  );

  Future<List<NoteModel>> readAll() async {
    final List<NoteModel> notes;
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key);
      notes = raw == null
          ? []
          : (jsonDecode(raw) as List)
                .map(
                  (item) => NoteModel.fromJson(
                    Map<String, dynamic>.from(item as Map),
                  ),
                )
                .toList();
    } else {
      final db = await database;
      notes = (await db.query('notes')).map(NoteModel.fromJson).toList();
    }
    notes.sort((a, b) => b.createdTime.compareTo(a.createdTime));
    return notes;
  }

  Future<void> _writeWeb(List<NoteModel> notes) async {
    final prefs = await SharedPreferences.getInstance();
    final saved = await prefs.setString(
      _key,
      jsonEncode(notes.map((n) => n.toJson()).toList()),
    );
    if (!saved) throw StateError('No se pudieron guardar las notas.');
  }

  Future<void> save(NoteModel note) async {
    if (kIsWeb) {
      final notes = await readAll();
      if (note.id == null) {
        final nextId =
            notes.fold<int>(0, (value, n) => n.id! > value ? n.id! : value) + 1;
        notes.add(note.copy(id: nextId));
      } else {
        final index = notes.indexWhere((n) => n.id == note.id);
        if (index == -1) throw StateError('La nota ya no existe.');
        notes[index] = note;
      }
      await _writeWeb(notes);
    } else {
      final db = await database;
      if (note.id == null) {
        await db.insert('notes', note.toJson()..remove('_id'));
      } else {
        await db.update(
          'notes',
          note.toJson(),
          where: '_id = ?',
          whereArgs: [note.id],
        );
      }
    }
  }

  Future<void> delete(int id) async {
    if (kIsWeb) {
      await _writeWeb((await readAll())..removeWhere((n) => n.id == id));
    } else {
      await (await database).delete('notes', where: '_id = ?', whereArgs: [id]);
    }
  }
}
