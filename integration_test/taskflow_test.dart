import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:app_13/database/database_helper.dart';
import 'package:app_13/models/task.dart';
import 'package:app_13/providers/task_provider.dart';
import 'package:app_13/repositories/task_repository.dart';
import 'package:app_13/services/api_service.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets(
    'Android: SQLite real, API GET, importación, edición y persistencia',
    (tester) async {
      final db = DatabaseHelper();
      final provider = TaskProvider(repository: TaskRepository(database: db));
      final api = ApiService();
      final ids = <int>{};
      try {
        await provider.load();
        final initial = provider.total;
        final title = 'Prueba ${DateTime.now().microsecondsSinceEpoch}';
        await provider.save(
          Task(title: title, category: 'Estudio', priority: 'Alta'),
        );
        var manual = provider.tasks.firstWhere((t) => t.title == title);
        ids.add(manual.id!);
        expect(provider.total, initial + 1);
        await provider.save(
          manual.copyWith(title: '$title editada', completed: true),
        );
        await db.close();
        await provider.load();
        manual = provider.tasks.firstWhere((t) => ids.contains(t.id));
        expect(manual.completed, true);
        expect(manual.title, '$title editada');
        final remote = await api.fetchTasks();
        expect(remote, isNotEmpty);
        final candidate = remote.firstWhere(
          (t) => !provider.importedIds.contains(t.apiId),
        );
        expect(await provider.importTasks([candidate]), 1);
        final imported = provider.tasks.firstWhere(
          (t) => t.apiId == candidate.apiId,
        );
        ids.add(imported.id!);
        expect(await provider.importTasks([candidate]), 0);
        await provider.save(
          imported.copyWith(title: 'Importada editada', completed: true),
        );
        await db.close();
        await provider.load();
        expect(
          provider.tasks.firstWhere((t) => t.id == imported.id).title,
          'Importada editada',
        );
        for (final id in ids) {
          await db.delete(id);
        }
        await provider.load();
        expect(provider.total, initial);
      } finally {
        for (final id in ids) {
          await db.delete(id);
        }
        await db.close();
        provider.dispose();
        api.close();
      }
    },
  );
}
