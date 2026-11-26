import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:app_13/database/database_helper.dart';
import 'package:app_13/models/task.dart';
import 'package:app_13/providers/task_provider.dart';
import 'package:app_13/repositories/task_repository.dart';
import 'package:app_13/services/api_service.dart';

// Ejecutar con el acceso a internet del teléfono desactivado.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('Sin internet: error API gestionado y CRUD SQLite operativo', (
    tester,
  ) async {
    final path = join(await getDatabasesPath(), 'taskflow_offline_test.db');
    final db = DatabaseHelper(path: path);
    final provider = TaskProvider(repository: TaskRepository(database: db));
    final api = ApiService(timeout: const Duration(seconds: 5));
    try {
      await expectLater(api.fetchTasks(), throwsA(isA<ApiException>()));
      await provider.load();
      await provider.save(Task(title: 'Creada sin conexión'));
      var task = provider.tasks.single;
      await provider.save(
        task.copyWith(title: 'Editada sin conexión', completed: true),
      );
      expect(provider.completed, 1);
      expect(provider.progress, 1);
      await db.close();
      await provider.load();
      task = provider.tasks.single;
      expect(task.title, 'Editada sin conexión');
      expect(task.completed, true);
      await provider.delete(task);
      expect(provider.total, 0);
    } finally {
      api.close();
      provider.dispose();
      await db.close();
      await deleteDatabase(path);
    }
  });
}
