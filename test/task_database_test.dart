import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:app_13/database/database_helper.dart';
import 'package:app_13/models/task.dart';
import 'package:app_13/providers/task_provider.dart';
import 'package:app_13/repositories/task_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  late Directory temp;
  late DatabaseHelper db;
  late TaskProvider provider;
  setUp(() async {
    temp = await Directory.systemTemp.createTemp('taskflow-test-');
    db = DatabaseHelper(
      factory: databaseFactoryFfi,
      path: p.join(temp.path, 'taskflow.db'),
    );
    provider = TaskProvider(repository: TaskRepository(database: db));
    await provider.load();
  });
  tearDown(() async {
    provider.dispose();
    await db.close();
    await temp.delete(recursive: true);
  });

  test(
    'CRUD real SQLite, estadísticas y persistencia tras reabrir sin API',
    () async {
      expect(provider.total, 0);
      await provider.save(
        Task(
          title: 'Estudiar Flutter',
          description: 'CRUD sin internet',
          category: 'Estudio',
          priority: 'Alta',
          dueDate: DateTime(2026, 12, 1, 17, 30),
        ),
      );
      expect(provider.total, 1);
      expect(provider.pending, 1);
      var task = provider.tasks.single;
      final created = task.createdAt;
      await provider.save(
        task.copyWith(
          title: 'Estudiar SQLite',
          description: 'Actualizada',
          priority: 'Baja',
          category: 'Trabajo',
          dueDate: DateTime(2026, 12, 3, 9),
        ),
      );
      task = provider.tasks.single;
      expect(task.title, 'Estudiar SQLite');
      expect(task.dueDate, DateTime(2026, 12, 3, 9));
      expect(task.createdAt, created);
      expect(provider.categories['Trabajo'], 1);
      expect(provider.priorities['Baja'], 1);
      await provider.toggle(task);
      expect(provider.completed, 1);
      expect(provider.progress, 1);
      await db.close();
      final reopened = DatabaseHelper(
        factory: databaseFactoryFfi,
        path: p.join(temp.path, 'taskflow.db'),
      );
      final saved = (await reopened.readAll()).single;
      expect(saved.completed, true);
      expect(saved.description, 'Actualizada');
      expect(saved.title, 'Estudiar SQLite');
      await reopened.close();
      await provider.delete(provider.tasks.single);
      expect(provider.total, 0);
      expect(provider.progress, 0);
    },
  );

  test(
    'Importación múltiple atómica, ID único y edición local sin sobrescribir',
    () async {
      final remote = Task.fromApi({
        'id': 20,
        'title': 'Tarea externa',
        'completed': false,
      });
      expect(await provider.importTasks([remote, remote]), 1);
      expect(provider.importedIds, {20});
      await provider.save(
        provider.tasks.single.copyWith(title: 'Edición local', completed: true),
      );
      expect(await provider.importTasks([remote]), 0);
      expect(provider.tasks.single.title, 'Edición local');
      expect(provider.completed, 1);
      await provider.delete(provider.tasks.single);
      expect(provider.importedIds, isEmpty);
      expect(await provider.importTasks([remote]), 1);
      await provider.save(Task(title: 'Manual A'));
      await provider.save(Task(title: 'Manual B'));
      expect(provider.total, 3); // varios api_id nulos permitidos
      final schema = await (await db.database).rawQuery(
        'PRAGMA table_info(tasks)',
      );
      expect(
        schema.map((c) => c['name']),
        containsAll([
          'id',
          'title',
          'description',
          'due_date',
          'category',
          'priority',
          'completed',
          'api_id',
          'created_at',
          'updated_at',
        ]),
      );
    },
  );

  test('Bloquea doble pulsación y no permite título vacío', () async {
    final first = provider.save(Task(title: 'Una sola tarea'));
    await expectLater(
      provider.save(Task(title: 'Duplicada')),
      throwsStateError,
    );
    await first;
    expect(provider.total, 1);
    await expectLater(provider.save(Task(title: '  ')), throwsArgumentError);
    expect(provider.busy, false);
  });
}
