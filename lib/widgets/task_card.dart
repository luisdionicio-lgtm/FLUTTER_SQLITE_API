import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../core/constants/app_colors.dart';
import '../models/task.dart';
import 'priority_badge.dart';

class TaskCard extends StatelessWidget {
  const TaskCard({
    super.key,
    required this.task,
    required this.onOpen,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
    this.busy = false,
  });
  final Task task;
  final VoidCallback onOpen, onToggle, onEdit, onDelete;
  final bool busy;
  @override
  Widget build(BuildContext context) {
    final overdue =
        !task.completed &&
        task.dueDate != null &&
        task.dueDate!.isBefore(DateTime.now());
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: busy ? null : onOpen,
        child: Container(
          decoration: BoxDecoration(
            border: Border(
              left: BorderSide(
                width: 3,
                color: task.completed
                    ? AppColors.green
                    : priorityColor(task.priority),
              ),
            ),
          ),
          padding: const EdgeInsets.fromLTRB(6, 12, 4, 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Checkbox(
                value: task.completed,
                onChanged: busy ? null : (_) => onToggle(),
                semanticLabel: 'Completar ${task.title}',
                activeColor: AppColors.green,
                shape: const CircleBorder(),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        task.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                          color: task.completed
                              ? AppColors.muted
                              : AppColors.text,
                          decoration: task.completed
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(
                            overdue ? Icons.schedule : Icons.event_outlined,
                            size: 13,
                            color: overdue ? AppColors.red : AppColors.muted,
                          ),
                          const SizedBox(width: 5),
                          Expanded(
                            child: Text(
                              task.dueDate == null
                                  ? 'Sin fecha límite'
                                  : DateFormat(
                                      'd MMM · HH:mm',
                                      'es',
                                    ).format(task.dueDate!),
                              style: TextStyle(
                                fontSize: 12,
                                color: overdue
                                    ? AppColors.red
                                    : AppColors.muted,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            task.category,
                            style: const TextStyle(
                              color: AppColors.blue,
                              fontSize: 12,
                            ),
                          ),
                          PriorityBadge(task.priority),
                          if (task.apiId != null)
                            const Tooltip(
                              message: 'Importada desde la API y guardada localmente',
                              child: Icon(
                                Icons.cloud_done_outlined,
                                size: 17,
                                color: AppColors.blue,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              PopupMenuButton<String>(
                enabled: !busy,
                tooltip: 'Opciones de tarea',
                onSelected: (value) => value == 'edit' ? onEdit() : onDelete(),
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'edit', child: Text('Editar')),
                  PopupMenuItem(value: 'delete', child: Text('Eliminar')),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
