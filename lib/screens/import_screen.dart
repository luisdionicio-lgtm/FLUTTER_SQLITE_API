import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../models/task.dart';
import '../providers/task_provider.dart';
import '../services/api_service.dart';
import '../widgets/empty_state.dart';

class ImportScreen extends StatefulWidget {
  const ImportScreen({super.key, required this.provider, required this.api});
  final TaskProvider provider;
  final ApiService api;
  @override
  State<ImportScreen> createState() => _ImportScreenState();
}

class _ImportScreenState extends State<ImportScreen> {
  List<Task> _remote = [];
  final Set<int> _selected = {};
  bool _loading = false;
  bool _requested = false;
  bool _importing = false;
  String? _error;
  String _query = '';

  Future<void> _fetch() async {
    if (_loading || _importing) return;
    setState(() {
      _loading = true;
      _error = null;
      _requested = true;
    });
    try {
      final tasks = await widget.api.fetchTasks();
      if (mounted) {
        setState(() {
          _remote = tasks;
          _selected.clear();
        });
      }
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _import() async {
    if (_importing || _selected.isEmpty) return;
    setState(() => _importing = true);
    try {
      final count = await widget.provider.importTasks(
        _remote.where((t) => _selected.contains(t.apiId)).toList(),
      );
      if (mounted) {
        setState(() => _selected.clear());
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('$count tareas importadas y guardadas localmente.'),
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'No se pudieron importar las tareas. Puedes reintentar.',
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _importing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final imported = widget.provider.importedIds;
    final visible = _remote
        .where((t) => t.title.toLowerCase().contains(_query.toLowerCase()))
        .toList();
    final available = visible
        .where((t) => !imported.contains(t.apiId))
        .toList();
    return Column(
      children: [
        Expanded(
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.all(20),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Conecta nuevas ideas',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Consulta JSONPlaceholder y elige qué tareas guardar. Después podrás editarlas sin internet.',
                        style: TextStyle(color: AppColors.muted),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Solo consulta GET · Los cambios son locales',
                        style: TextStyle(color: AppColors.blue, fontSize: 12),
                      ),
                      const SizedBox(height: 18),
                      FilledButton.icon(
                        onPressed: _loading || _importing ? null : _fetch,
                        icon: const Icon(Icons.cloud_download_outlined),
                        label: Text(
                          _requested
                              ? 'Volver a consultar API'
                              : 'Consultar API',
                        ),
                      ),
                      if (_remote.isNotEmpty &&
                          !_loading &&
                          _error == null) ...[
                        const SizedBox(height: 20),
                        TextField(
                          onChanged: (v) => setState(() => _query = v),
                          decoration: const InputDecoration(
                            hintText: 'Buscar tareas de la API',
                            prefixIcon: Icon(Icons.search),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              '${visible.length} resultados',
                              style: const TextStyle(color: AppColors.muted),
                            ),
                            TextButton(
                              onPressed: _importing
                                  ? null
                                  : () => setState(() {
                                      if (available.every(
                                        (t) => _selected.contains(t.apiId),
                                      )) {
                                        _selected.removeAll(
                                          available.map((t) => t.apiId!),
                                        );
                                      } else {
                                        _selected.addAll(
                                          available.map((t) => t.apiId!),
                                        );
                                      }
                                    }),
                              child: const Text('Seleccionar visibles'),
                            ),
                            if (_selected.isNotEmpty)
                              TextButton(
                                onPressed: _importing
                                    ? null
                                    : () => setState(_selected.clear),
                                child: const Text('Limpiar selección'),
                              ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              if (_loading)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (_error != null)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: EmptyState(
                      icon: Icons.cloud_off_outlined,
                      title: 'No pudimos consultar la API',
                      message: _error!,
                      action: OutlinedButton(
                        onPressed: _fetch,
                        child: const Text('Reintentar'),
                      ),
                    ),
                  ),
                )
              else if (_remote.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: EmptyState(
                      icon: Icons.cloud_sync_outlined,
                      title: _requested
                          ? 'Sin resultados'
                          : 'Tú eliges qué importar',
                      message: _requested
                          ? 'El servicio devolvió una lista vacía.'
                          : 'No se importa nada automáticamente. Pulsa Consultar API para comenzar.',
                    ),
                  ),
                )
              else if (visible.isEmpty)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Text('No hay resultados para esta búsqueda.'),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                  sliver: SliverList.builder(
                    itemCount: visible.length,
                    itemBuilder: (context, index) {
                      final task = visible[index];
                      final exists = imported.contains(task.apiId);
                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: CheckboxListTile(
                          value: exists || _selected.contains(task.apiId),
                          onChanged: exists || _importing
                              ? null
                              : (value) => setState(() {
                                  if (value == true) {
                                    _selected.add(task.apiId!);
                                  } else {
                                    _selected.remove(task.apiId);
                                  }
                                }),
                          controlAffinity: ListTileControlAffinity.leading,
                          title: Text(
                            task.title,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              exists
                                  ? 'Ya importada · API #${task.apiId}'
                                  : 'API #${task.apiId} · ${task.completed ? 'Completada' : 'Pendiente'}',
                              style: TextStyle(
                                fontSize: 12,
                                color: exists
                                    ? AppColors.green
                                    : AppColors.muted,
                              ),
                            ),
                          ),
                          secondary: exists
                              ? const Icon(
                                  Icons.cloud_done_outlined,
                                  color: AppColors.green,
                                )
                              : null,
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
        if (_remote.isNotEmpty && !_loading && _error == null)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed:
                    _selected.isEmpty || _importing || widget.provider.busy
                    ? null
                    : _import,
                icon: _importing
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.download_done),
                label: Text('Importar seleccionadas (${_selected.length})'),
              ),
            ),
          ),
      ],
    );
  }
}
