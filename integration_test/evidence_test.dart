import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:app_13/main.dart';
import 'package:app_13/providers/task_provider.dart';
import 'package:app_13/services/api_service.dart';
import 'package:app_13/widgets/task_card.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('Evidencia académica en Motorola con base SQLite de la app', (
    tester,
  ) async {
    final provider = TaskProvider();
    final api = ApiService();
    final scroll = find.byWidgetPredicate(
      (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
    );
    Future<void> visible(Finder target, [double delta = 200]) async {
      await tester.scrollUntilVisible(target, delta, scrollable: scroll.last);
      await Scrollable.ensureVisible(tester.element(target), alignment: .5);
      await tester.pumpAndSettle();
    }

    Future<void> shot(String name) async {
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      await binding.takeScreenshot(name);
    }

    Future<void> save() async {
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      await visible(find.byKey(const Key('save-task')));
      await tester.tap(find.byKey(const Key('save-task')));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
    }

    Future<void> newTask(
      String title,
      String description, {
      DateTime? due,
      String? capture,
    }) async {
      final old = provider.tasks.where((t) => t.title == title).firstOrNull;
      if (old != null) return;
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('task-title')), title);
      await tester.enterText(
        find.byKey(const Key('task-description')),
        description,
      );
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      if (capture != null) await shot('${capture}_formulario');
      if (due != null) {
        await visible(find.text('Elegir fecha'));
        await tester.tap(find.text('Elegir fecha'));
        await tester.pumpAndSettle();
        var loc = MaterialLocalizations.of(
          tester.element(find.byType(DatePickerDialog)),
        );
        await tester.tap(find.byTooltip(loc.inputDateModeButtonLabel));
        await tester.pumpAndSettle();
        await tester.enterText(
          find.descendant(
            of: find.byType(DatePickerDialog),
            matching: find.byType(TextField),
          ),
          '02/12/2026',
        );
        await shot('03_fecha_pretesis');
        await tester.tap(find.text(loc.okButtonLabel));
        await tester.pumpAndSettle();
        await visible(find.text('18:00'));
        await tester.tap(find.text('18:00'));
        await tester.pumpAndSettle();
        loc = MaterialLocalizations.of(
          tester.element(find.byType(TimePickerDialog)),
        );
        await tester.tap(find.byTooltip(loc.inputTimeModeButtonLabel));
        await tester.pumpAndSettle();
        final fields = find.descendant(
          of: find.byType(TimePickerDialog),
          matching: find.byType(TextField),
        );
        await tester.enterText(fields.at(0), '9');
        await tester.enterText(fields.at(1), '00');
        await tester.tap(find.text(loc.okButtonLabel));
        await tester.pumpAndSettle();
      }
      await visible(
        find.byWidgetPredicate((w) => w is DropdownButtonFormField<String>),
      );
      await tester.tap(
        find.byWidgetPredicate((w) => w is DropdownButtonFormField<String>),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Estudio').last);
      await tester.pumpAndSettle();
      await visible(find.text('Alta'));
      await tester.tap(find.text('Alta'));
      await tester.pumpAndSettle();
      if (capture != null) await shot('${capture}_fecha_prioridad');
      await save();
      final task = provider.tasks.firstWhere((t) => t.title == title);
      expect(task.category, 'Estudio');
      expect(task.priority, 'Alta');
      if (due != null) expect(task.dueDate, due);
    }

    await tester.pumpWidget(TaskFlowApp(provider: provider, api: api));
    await tester.pumpAndSettle();
    await binding.convertFlutterSurfaceToImage();
    await tester.pumpAndSettle();
    await shot('01_inicio_motorola');
    await newTask(
      'Exposición de pretesis',
      'Exponer la pretesis el miércoles 2 de diciembre de 2026 a las 9:00 a. m. Preparar diapositivas y practicar la explicación de la app.',
      due: DateTime(2026, 12, 2, 9),
      capture: '02_pretesis',
    );
    await newTask(
      'Trabajo final del viernes 4 de diciembre',
      'Entregar el trabajo final el viernes 4 de diciembre de 2026. Hora de entrega por confirmar.',
    );
    await newTask(
      'Trabajo final del sábado 5 de diciembre',
      'Entregar el trabajo final el sábado 5 de diciembre de 2026. Hora de entrega por confirmar.',
    );
    await tester.tap(find.text('Mis tareas').last);
    await tester.pumpAndSettle();
    await shot('04_tareas_academicas_guardadas');
    await tester.enterText(find.byKey(const Key('task-search')), 'pretesis');
    await tester.pumpAndSettle();
    await shot('05_busqueda_pretesis');
    await tester.tap(find.text('Exposición de pretesis'));
    await tester.pumpAndSettle();
    await shot('06_detalle_pretesis');
    await visible(find.text('Editar tarea'));
    await tester.tap(find.text('Editar tarea'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('task-description')),
      'Exponer la pretesis el miércoles 2 de diciembre de 2026 a las 9:00 a. m. Revisar diapositivas, practicar la demostración de Flutter, SQLite y API REST.',
    );
    await save();
    await shot('07_edicion_guardada');
    await tester.tap(find.byTooltip('Atrás'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('task-search')), '');
    await tester.pumpAndSettle();
    await newTask(
      'Prueba temporal de eliminación',
      'Registro de prueba para evidenciar completar y eliminar.',
    );
    await tester.enterText(
      find.byKey(const Key('task-search')),
      'Prueba temporal',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();
    await shot('08_completar_tarea_prueba');
    await tester.tap(find.text('Prueba temporal de eliminación'));
    await tester.pumpAndSettle();
    await visible(find.text('Eliminar tarea'));
    await tester.tap(find.text('Eliminar tarea'));
    await tester.pumpAndSettle();
    await shot('09_confirmacion_eliminar');
    await tester.tap(find.text('Eliminar').last);
    await tester.pumpAndSettle();
    expect(
      provider.tasks.any((t) => t.title == 'Prueba temporal de eliminación'),
      false,
    );
    await shot('10_tarea_eliminada');
    await tester.enterText(find.byKey(const Key('task-search')), '');
    await tester.pumpAndSettle();
    final remote = await api.fetchTasks();
    final candidate = remote.firstWhere(
      (t) => !provider.importedIds.contains(t.apiId),
    );
    await tester.tap(find.text('Importar').last);
    await tester.pumpAndSettle();
    await shot('11_importar_antes_consulta');
    await tester.tap(find.text('Consultar API'));
    await tester.pumpAndSettle();
    await shot('12_respuesta_api_real');
    final search = find.widgetWithText(TextField, 'Buscar tareas de la API');
    await visible(search, -200);
    await tester.enterText(search, candidate.title);
    await tester.pumpAndSettle();
    await visible(find.byType(CheckboxListTile).first);
    await tester.tap(find.byType(CheckboxListTile).first);
    await tester.pumpAndSettle();
    await shot('13_seleccion_api');
    await tester.tap(find.text('Importar seleccionadas (1)'));
    await tester.pumpAndSettle();
    expect(provider.importedIds.contains(candidate.apiId), true);
    await shot('14_api_guardada_sqlite');
    expect(await provider.importTasks([candidate]), 0);
    await tester.tap(find.text('Mis tareas').last);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('task-search')),
      candidate.title,
    );
    await tester.pumpAndSettle();
    await visible(
      find.descendant(
        of: find.byType(TaskCard),
        matching: find.text(candidate.title),
      ),
    );
    await tester.tap(
      find.descendant(
        of: find.byType(TaskCard),
        matching: find.text(candidate.title),
      ),
    );
    await tester.pumpAndSettle();
    await visible(find.text('Editar tarea'));
    await tester.tap(find.text('Editar tarea'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('task-title')),
      'Ensayo de pretesis desde tarea API',
    );
    await tester.enterText(
      find.byKey(const Key('task-description')),
      'Tarea importada de JSONPlaceholder con API ID ${candidate.apiId}. Título original: ${candidate.title}. Adaptada localmente para ensayar la exposición de pretesis.',
    );
    await save();
    await shot('15_tarea_api_editada_localmente');
    await tester.tap(find.byTooltip('Atrás'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('task-search')), '');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Estadísticas').last);
    await tester.pumpAndSettle();
    await shot('16_estadisticas_reales');
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await provider.repository.database.close();
    final reopened = TaskProvider();
    await tester.pumpWidget(TaskFlowApp(provider: reopened, api: api));
    await tester.pumpAndSettle();
    expect(
      reopened.tasks.any(
        (t) =>
            t.title == 'Exposición de pretesis' &&
            t.dueDate == DateTime(2026, 12, 2, 9),
      ),
      true,
    );
    expect(
      reopened.tasks.any(
        (t) =>
            t.apiId == candidate.apiId &&
            t.title == 'Ensayo de pretesis desde tarea API',
      ),
      true,
    );
    await shot('17_reapertura_datos_persistentes');
    await tester.tap(find.text('Mis tareas').last);
    await tester.pumpAndSettle();
    await shot('18_lista_final_motorola');
    binding.reportData ??= {};
    binding.reportData!['evidencia'] = {
      'fecha': DateTime.now().toIso8601String(),
      'api': 'https://jsonplaceholder.typicode.com/todos',
      'recibidas': remote.length,
      'api_importada': candidate.apiId,
      'total_final': reopened.total,
      'duplicado_omitido': true,
      'persistencia_verificada': true,
      'tareas': reopened.tasks.map((t) => t.toMap()).toList(),
    };
  }, timeout: const Timeout(Duration(minutes: 8)));
}
