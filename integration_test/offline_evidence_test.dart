import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:app_13/main.dart';
import 'package:app_13/models/task.dart';
import 'package:app_13/providers/task_provider.dart';
import 'package:app_13/services/api_service.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('Capturas Motorola sin internet con SQLite de la app', (
    tester,
  ) async {
    final provider = TaskProvider();
    final api = ApiService(timeout: const Duration(seconds: 5));
    int? id;
    await tester.pumpWidget(TaskFlowApp(provider: provider, api: api));
    await tester.pumpAndSettle();
    await binding.convertFlutterSurfaceToImage();
    await tester.pumpAndSettle();
    final initial = provider.total;
    try {
      await tester.tap(find.text('Importar').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Consultar API'));
      await tester.pumpAndSettle();
      expect(find.text('No pudimos consultar la API'), findsOneWidget);
      await binding.takeScreenshot('19_api_error_sin_internet_motorola');
      await tester.tap(find.text('Mis tareas').last);
      await tester.pumpAndSettle();
      await provider.save(
        Task(
          title: 'Prueba SQLite sin internet',
          description: 'Registro temporal de verificación offline.',
          category: 'Estudio',
        ),
      );
      var task = provider.tasks.firstWhere(
        (t) => t.title == 'Prueba SQLite sin internet',
      );
      id = task.id;
      await provider.save(
        task.copyWith(title: 'Prueba offline editada', completed: true),
      );
      task = provider.tasks.firstWhere((t) => t.id == id);
      expect(task.completed, true);
      await tester.enterText(
        find.byKey(const Key('task-search')),
        'Prueba offline',
      );
      await tester.pumpAndSettle();
      await binding.takeScreenshot(
        '20_sqlite_crear_editar_completar_sin_internet',
      );
      await provider.delete(task);
      await tester.pumpAndSettle();
      expect(provider.total, initial);
      await tester.enterText(find.byKey(const Key('task-search')), '');
      await tester.pumpAndSettle();
      await binding.takeScreenshot('21_tareas_reales_disponibles_sin_internet');
      binding.reportData ??= {};
      binding.reportData!['offline'] = {
        'api_error_verificado': true,
        'crear_editar_completar_eliminar': true,
        'registros_antes': initial,
        'registros_despues': provider.total,
      };
    } finally {
      if (id != null) await provider.repository.database.delete(id);
    }
  });
}
