import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../core/constants/app_colors.dart';
import '../models/task.dart';
import '../providers/task_provider.dart';
import '../widgets/priority_badge.dart';
import 'task_form_screen.dart';

Future<bool> confirmDelete(BuildContext context, Task task) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Eliminar tarea?'),
        content: Text(
          'Se eliminará “${task.title}” de este dispositivo. Esta acción no se puede deshacer.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    ) ??
    false;

class TaskDetailScreen extends StatelessWidget {
  const TaskDetailScreen({
    super.key,
    required this.provider,
    required this.taskId,
  });
  final TaskProvider provider;
  final int taskId;
  Future<void> _delete(BuildContext context, Task task) async {
    if (!await confirmDelete(context, task)) return;
    try {
      await provider.delete(task);
      if (context.mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Tarea eliminada.')));
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No se pudo eliminar la tarea.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: provider,
    builder: (context, _) {
      final task = provider.tasks.where((t) => t.id == taskId).firstOrNull;
      return Scaffold(
        appBar: AppBar(title: const Text('Detalle de tarea')),
        body: task == null
            ? const Center(child: Text('Esta tarea ya no está disponible.'))
            : SafeArea(
                child: Align(
                  alignment: Alignment.topCenter,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 720),
                    child: ListView(
                      padding: const EdgeInsets.all(24),
                      children: [
                        Wrap(
                          spacing: 10,
                          runSpacing: 8,
                          children: [
                            PriorityBadge(task.priority),
                            Chip(label: Text(task.category)),
                            if (task.apiId != null)
                              Chip(
                                avatar: const Icon(
                                  Icons.cloud_done_outlined,
                                  size: 18,
                                ),
                                label: Text('API #${task.apiId}'),
                              ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        Text(
                          task.title,
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                        const SizedBox(height: 20),
                        Text(
                          task.description.isEmpty
                              ? 'Sin descripción.'
                              : task.description,
                          style: const TextStyle(
                            fontSize: 16,
                            height: 1.7,
                            color: AppColors.muted,
                          ),
                        ),
                        const SizedBox(height: 28),
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.event_outlined),
                          title: const Text('Vencimiento'),
                          subtitle: Text(
                            task.dueDate == null
                                ? 'Sin fecha límite'
                                : DateFormat(
                                    'EEEE d MMMM yyyy · HH:mm',
                                    'es',
                                  ).format(task.dueDate!),
                          ),
                        ),
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.history),
                          title: const Text('Última actualización'),
                          subtitle: Text(
                            DateFormat(
                              'd MMM yyyy · HH:mm',
                              'es',
                            ).format(task.updatedAt),
                          ),
                        ),
                        if (task.apiId != null)
                          const Text(
                            'Importada de JSONPlaceholder. Todos tus cambios se guardan solo en este dispositivo.',
                            style: TextStyle(color: AppColors.muted),
                          ),
                        const SizedBox(height: 24),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Completada'),
                          value: task.completed,
                          onChanged: provider.busy
                              ? null
                              : (_) async {
                                  try {
                                    await provider.toggle(task);
                                  } catch (_) {
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                            const SnackBar(
                                              content: Text(
                                                'No se pudo cambiar el estado.',
                                              ),
                                            ),
                                          );
                                    }
                                  }
                                },
                        ),
                        const SizedBox(height: 20),
                        FilledButton.icon(
                          onPressed: provider.busy
                              ? null
                              : () => Navigator.push(
                                  context,
                                  MaterialPageRoute<void>(
                                    builder: (_) => TaskFormScreen(
                                      provider: provider,
                                      task: task,
                                    ),
                                  ),
                                ),
                          icon: const Icon(Icons.edit_outlined),
                          label: const Text('Editar tarea'),
                        ),
                        const SizedBox(height: 12),
                        TextButton.icon(
                          onPressed: provider.busy
                              ? null
                              : () => _delete(context, task),
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.red,
                          ),
                          icon: const Icon(Icons.delete_outline),
                          label: const Text('Eliminar tarea'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
      );
    },
  );
}
