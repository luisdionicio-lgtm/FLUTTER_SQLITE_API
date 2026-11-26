import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../models/task.dart';
import '../providers/task_provider.dart';
import '../widgets/empty_state.dart';
import '../widgets/task_card.dart';

class TasksScreen extends StatefulWidget {
  const TasksScreen({
    super.key,
    required this.provider,
    required this.onCreate,
    required this.onOpen,
    required this.onEdit,
    required this.onDelete,
    required this.onToggle,
  });
  final TaskProvider provider;
  final VoidCallback onCreate;
  final void Function(Task) onOpen, onEdit, onDelete, onToggle;
  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  String _query = '',
      _state = 'Todas',
      _category = 'Todas',
      _priority = 'Todas';
  final _search = TextEditingController();
  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tasks = widget.provider.tasks
        .where(
          (t) =>
              t.title.toLowerCase().contains(_query.toLowerCase()) &&
              (_state == 'Todas' ||
                  (_state == 'Completadas' ? t.completed : !t.completed)) &&
              (_category == 'Todas' || t.category == _category) &&
              (_priority == 'Todas' || t.priority == _priority),
        )
        .toList();
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  key: const Key('task-search'),
                  controller: _search,
                  onChanged: (v) => setState(() => _query = v),
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    hintText: 'Buscar por título',
                  ),
                ),
                const SizedBox(height: 16),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: ['Todas', 'Pendientes', 'Completadas']
                        .map(
                          (s) => Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(s),
                              selected: _state == s,
                              onSelected: (_) => setState(() => _state = s),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ),
                const SizedBox(height: 12),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final category = DropdownButtonFormField<String>(
                      key: ValueKey('category-$_category'),
                      initialValue: _category,
                      isExpanded: true,
                      decoration: const InputDecoration(labelText: 'Categoría'),
                      items: ['Todas', ...Task.categories]
                          .map(
                            (v) => DropdownMenuItem(value: v, child: Text(v)),
                          )
                          .toList(),
                      onChanged: (v) => setState(() => _category = v!),
                    );
                    final priority = DropdownButtonFormField<String>(
                      key: ValueKey('priority-$_priority'),
                      initialValue: _priority,
                      isExpanded: true,
                      decoration: const InputDecoration(labelText: 'Prioridad'),
                      items: ['Todas', ...Task.priorities]
                          .map(
                            (v) => DropdownMenuItem(value: v, child: Text(v)),
                          )
                          .toList(),
                      onChanged: (v) => setState(() => _priority = v!),
                    );
                    return constraints.maxWidth < 300
                        ? Column(
                            children: [
                              category,
                              const SizedBox(height: 12),
                              priority,
                            ],
                          )
                        : Row(
                            children: [
                              Expanded(child: category),
                              const SizedBox(width: 12),
                              Expanded(child: priority),
                            ],
                          );
                  },
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${tasks.length} tareas',
                        style: const TextStyle(color: AppColors.muted),
                      ),
                    ),
                    if (_query.isNotEmpty ||
                        _state != 'Todas' ||
                        _category != 'Todas' ||
                        _priority != 'Todas')
                      TextButton(
                        onPressed: () => setState(() {
                          _query = '';
                          _search.clear();
                          _state = 'Todas';
                          _category = 'Todas';
                          _priority = 'Todas';
                        }),
                        child: const Text('Limpiar filtros'),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
              ],
            ),
          ),
        ),
        if (tasks.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: EmptyState(
                title: widget.provider.total == 0
                    ? 'Tu lista empieza aquí'
                    : 'Sin coincidencias',
                message: widget.provider.total == 0
                    ? 'Crea tu primera tarea o importa una desde la API.'
                    : 'Prueba otro título o cambia los filtros.',
                action: widget.provider.total == 0
                    ? FilledButton.icon(
                        onPressed: widget.onCreate,
                        icon: const Icon(Icons.add),
                        label: const Text('Crear tarea'),
                      )
                    : null,
              ),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
            sliver: SliverList.builder(
              itemCount: tasks.length,
              itemBuilder: (_, index) {
                final t = tasks[index];
                return TaskCard(
                  task: t,
                  busy: widget.provider.busy,
                  onOpen: () => widget.onOpen(t),
                  onEdit: () => widget.onEdit(t),
                  onDelete: () => widget.onDelete(t),
                  onToggle: () => widget.onToggle(t),
                );
              },
            ),
          ),
      ],
    );
  }
}
