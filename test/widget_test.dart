import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:app_13/main.dart';
import 'package:app_13/models/task.dart';
import 'package:app_13/providers/task_provider.dart';
import 'package:app_13/repositories/task_repository.dart';
import 'package:app_13/services/api_service.dart';

class MemoryRepository extends TaskRepository {
  final List<Task> items = [];
  int nextId = 0;
  @override
  Future<List<Task>> readAll() async => List.of(items);
  @override
  Future<void> save(Task task) async {
    if (task.id == null) {
      items.add(task.copyWith(id: ++nextId));
    } else {
      items[items.indexWhere((t) => t.id == task.id)] = task;
    }
  }

  @override
  Future<void> delete(int id) async => items.removeWhere((t) => t.id == id);
  @override
  Future<int> importTasks(List<Task> tasks) async {
    var count = 0;
    for (final task in tasks) {
      if (items.any((t) => t.apiId == task.apiId)) continue;
      await save(task);
      count++;
    }
    return count;
  }
}

void main() {
  testWidgets(
    'Flujo móvil: validar, crear, completar, buscar, editar y eliminar',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final provider = TaskProvider(repository: MemoryRepository());
      final api = ApiService(
        client: MockClient((_) async => http.Response('[]', 200)),
      );
      await tester.pumpWidget(TaskFlowApp(provider: provider, api: api));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(FloatingActionButton));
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
      final provider = TaskProvider(repository: MemoryRepository());
      final api = ApiService(
        client: MockClient(
          (_) async => http.Response(
            '[{"id":1,"title":"Tarea externa","completed":false},{"id":2,"title":"Otra tarea","completed":true}]',
            200,
          ),
        ),
      );
      await tester.pumpWidget(TaskFlowApp(provider: provider, api: api));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Importar').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Consultar API'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Seleccionar visibles'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Importar seleccionadas (2)'));
      await tester.pumpAndSettle();
      expect(provider.total, 2);
      expect(provider.completed, 1);
      expect(provider.progress, 0.5);
      expect(find.text('Ya importada · API #1'), findsOneWidget);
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
