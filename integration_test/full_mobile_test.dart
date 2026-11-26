import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:integration_test/integration_test.dart';
import 'package:app_13/database/database_helper.dart';

import '../test/api_service_test.dart' as api_errors;

import 'package:app_13/main.dart';
import 'package:app_13/providers/task_provider.dart';
import 'package:app_13/repositories/task_repository.dart';
import 'package:app_13/services/api_service.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  late DatabaseHelper mobileDb;
  late String dbPath;
  setUp(() async {
    dbPath = join(await getDatabasesPath(), 'taskflow_ui_test.db');
    await deleteDatabase(dbPath);
    mobileDb = DatabaseHelper(path: dbPath);
  });
  tearDown(() async {
    await mobileDb.close();
    await deleteDatabase(dbPath);
  });
  api_errors.main();
  testWidgets(
    'Flujo móvil: validar, crear, completar, buscar, editar y eliminar',
    (tester) async {
      final provider = TaskProvider(
        repository: TaskRepository(database: mobileDb),
      );
      final api = ApiService();
      await tester.pumpWidget(TaskFlowApp(provider: provider, api: api));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.byKey(const Key('save-task')),
        250,
        scrollable: find
            .byWidgetPredicate(
              (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
            )
            .last,
      );
      await tester.ensureVisible(find.byKey(const Key('save-task')));
      await tester.tap(find.byKey(const Key('save-task')));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.byKey(const Key('task-title')),
        -250,
        scrollable: find
            .byWidgetPredicate(
              (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
            )
            .last,
      );
      await tester.ensureVisible(find.byKey(const Key('task-title')));
      expect(find.text('Escribe un título para la tarea.'), findsOneWidget);
      await tester.enterText(
        find.byKey(const Key('task-title')),
        'Estudiar Flutter',
      );
      await tester.enterText(
        find.byKey(const Key('task-description')),
        'Con base local',
      );
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.byKey(const Key('save-task')),
        250,
        scrollable: find
            .byWidgetPredicate(
              (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
            )
            .last,
      );
      await tester.ensureVisible(find.byKey(const Key('save-task')));
      await tester.tap(find.byKey(const Key('save-task')));
      await tester.pumpAndSettle();
      expect(provider.total, 1);
      await tester.tap(find.text('Mis tareas').last);
      await tester.pumpAndSettle();
      expect(find.text('Estudiar Flutter'), findsOneWidget);
      await tester.tap(find.byType(Checkbox));
      await tester.pumpAndSettle();
      expect(provider.completed, 1);
      await tester.enterText(
        find.byKey(const Key('task-search')),
        'sin coincidencias',
      );
      await tester.pumpAndSettle();
      expect(find.text('Sin coincidencias'), findsOneWidget);
      await tester.enterText(find.byKey(const Key('task-search')), '');
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 5));
      await tester.tap(find.text('Estudiar Flutter'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Editar tarea'),
        250,
        scrollable: find
            .byWidgetPredicate(
              (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
            )
            .last,
      );
      await tester.ensureVisible(find.text('Editar tarea'));
      await tester.tap(find.text('Editar tarea'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('task-title')),
        'Estudiar SQLite',
      );
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.byKey(const Key('save-task')),
        250,
        scrollable: find
            .byWidgetPredicate(
              (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
            )
            .last,
      );
      await tester.ensureVisible(find.byKey(const Key('save-task')));
      await tester.tap(find.byKey(const Key('save-task')));
      await tester.pumpAndSettle();
      expect(provider.tasks.single.title, 'Estudiar SQLite');
      await tester.ensureVisible(find.text('Eliminar tarea'));
      await tester.tap(find.text('Eliminar tarea'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Eliminar').last);
      await tester.pumpAndSettle();
      expect(provider.total, 0);
      expect(tester.takeException(), isNull);
      api.close();
    },
  );

  testWidgets(
    'Importar selección múltiple y evitar duplicados desde la interfaz',
    (tester) async {
      final provider = TaskProvider(
        repository: TaskRepository(database: mobileDb),
      );
      final api = ApiService();
      final remote = await api.fetchTasks();
      await tester.pumpWidget(TaskFlowApp(provider: provider, api: api));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Importar').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Consultar API'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text(remote[0].title),
        150,
        scrollable: find
            .byWidgetPredicate(
              (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
            )
            .last,
      );
      await tester.tap(find.text(remote[0].title));
      await tester.scrollUntilVisible(
        find.text(remote[1].title),
        150,
        scrollable: find
            .byWidgetPredicate(
              (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
            )
            .last,
      );
      await tester.tap(find.text(remote[1].title));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Importar seleccionadas (2)'));
      await tester.pumpAndSettle();
      expect(provider.total, 2);
      expect(
        provider.completed,
        remote.take(2).where((t) => t.completed).length,
      );
      expect(
        provider.importedIds,
        containsAll([remote[0].apiId, remote[1].apiId]),
      );
      await tester.scrollUntilVisible(
        find.text('Volver a consultar API'),
        -250,
        scrollable: find
            .byWidgetPredicate(
              (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
            )
            .last,
      );
      await Scrollable.ensureVisible(
        tester.element(find.text('Volver a consultar API')),
        alignment: 0.5,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Volver a consultar API'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Ya importada · API #2'),
        200,
        scrollable: find
            .byWidgetPredicate(
              (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
            )
            .last,
      );
      expect(find.text('Ya importada · API #2'), findsOneWidget);
      expect(tester.takeException(), isNull);
      api.close();
    },
  );
}
