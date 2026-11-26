import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../core/constants/app_colors.dart';
import '../models/task.dart';
import '../providers/task_provider.dart';

class TaskFormScreen extends StatefulWidget {
  const TaskFormScreen({super.key, required this.provider, this.task});
  final TaskProvider provider;
  final Task? task;
  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _title, _description;
  late String _category, _priority;
  late bool _completed;
  DateTime? _due;
  bool _saving = false, _dirty = false, _allowPop = false;
  @override
  void initState() {
    super.initState();
    final t = widget.task;
    _title = TextEditingController(text: t?.title);
    _description = TextEditingController(text: t?.description);
    _category = t?.category ?? 'Personal';
    _priority = t?.priority ?? 'Media';
    _completed = t?.completed ?? false;
    _due = t?.dueDate;
    _title.addListener(_changed);
    _description.addListener(_changed);
  }

  void _changed() {
    if (!_dirty) setState(() => _dirty = true);
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _back() async {
    if (_saving) return;
    final discard =
        !_dirty ||
        await showDialog<bool>(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('¿Descartar cambios?'),
                content: const Text('Los cambios sin guardar se perderán.'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: const Text('Seguir editando'),
                  ),
                  FilledButton(
                    onPressed: () => Navigator.pop(context, true),
                    child: const Text('Descartar'),
                  ),
                ],
              ),
            ) ==
            true;
    if (discard && mounted) {
      setState(() => _allowPop = true);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Navigator.pop(context);
      });
    }
  }

  Future<void> _date() async {
    final initial = _due ?? DateTime.now();
    final result = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2000),
      lastDate: DateTime(2200),
    );
    if (result != null && mounted) {
      setState(() {
        _due = DateTime(
          result.year,
          result.month,
          result.day,
          _due?.hour ?? 18,
          _due?.minute ?? 0,
        );
        _dirty = true;
      });
    }
  }

  Future<void> _time() async {
    final result = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_due ?? DateTime.now()),
    );
    if (result != null && mounted) {
      setState(() {
        final date = _due ?? DateTime.now();
        _due = DateTime(
          date.year,
          date.month,
          date.day,
          result.hour,
          result.minute,
        );
        _dirty = true;
      });
    }
  }

  Future<void> _save() async {
    if (_saving || !_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _saving = true);
    final task = widget.task;
    try {
      await widget.provider.save(
        task == null
            ? Task(
                title: _title.text.trim(),
                description: _description.text.trim(),
                dueDate: _due,
                category: _category,
                priority: _priority,
                completed: _completed,
              )
            : task.copyWith(
                title: _title.text.trim(),
                description: _description.text.trim(),
                dueDate: _due,
                clearDueDate: _due == null,
                category: _category,
                priority: _priority,
                completed: _completed,
              ),
      );
      if (!mounted) return;
      setState(() {
        _allowPop = true;
        _saving = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            task == null
                ? 'Tarea guardada en este dispositivo.'
                : 'Tarea actualizada.',
          ),
        ),
      );
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Navigator.pop(context);
      });
    } catch (_) {
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'No se pudo guardar. Tus cambios siguen aquí; reintenta.',
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: _allowPop || (!_dirty && !_saving),
    onPopInvokedWithResult: (didPop, result) {
      if (!didPop) _back();
    },
    child: Scaffold(
      appBar: AppBar(
        title: Text(widget.task == null ? 'Nueva tarea' : 'Editar tarea'),
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Form(
              key: _form,
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  SizedBox(
                    height: 98,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        const Icon(
                          Icons.assignment_rounded,
                          size: 96,
                          color: AppColors.blue,
                        ),
                        Positioned(
                          right: 66,
                          bottom: 0,
                          child: Transform.rotate(
                            angle: -0.25,
                            child: const Icon(
                              Icons.edit_rounded,
                              size: 45,
                              color: Color(0xFF82CFFF),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.task == null
                        ? 'Dale espacio a tu próxima meta.'
                        : 'Ajusta tu plan, sigue avanzando.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppColors.muted),
                  ),
                  const SizedBox(height: 28),
                  TextFormField(
                    key: const Key('task-title'),
                    controller: _title,
                    enabled: !_saving,
                    textCapitalization: TextCapitalization.sentences,
                    maxLength: 200,
                    decoration: const InputDecoration(
                      labelText: 'Título *',
                      hintText: '¿Qué necesitas hacer?',
                    ),
                    validator: (v) => v == null || v.trim().isEmpty
                        ? 'Escribe un título para la tarea.'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    key: const Key('task-description'),
                    controller: _description,
                    enabled: !_saving,
                    minLines: 3,
                    maxLines: 8,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      labelText: 'Descripción',
                      alignLabelWithHint: true,
                      hintText:
                          'Añade detalles o pasos para completar tu tarea',
                    ),
                  ),
                  const SizedBox(height: 22),
                  Wrap(
                    spacing: 12,
                    runSpacing: 10,
                    children: [
                      OutlinedButton.icon(
                        onPressed: _saving ? null : _date,
                        icon: const Icon(Icons.calendar_today_outlined),
                        label: Text(
                          _due == null
                              ? 'Elegir fecha'
                              : DateFormat('d MMM yyyy', 'es').format(_due!),
                        ),
                      ),
                      OutlinedButton.icon(
                        onPressed: _saving ? null : _time,
                        icon: const Icon(Icons.schedule),
                        label: Text(
                          _due == null
                              ? 'Elegir hora'
                              : DateFormat('HH:mm').format(_due!),
                        ),
                      ),
                      if (_due != null)
                        TextButton(
                          onPressed: _saving
                              ? null
                              : () => setState(() {
                                  _due = null;
                                  _dirty = true;
                                }),
                          child: const Text('Quitar fecha'),
                        ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  DropdownButtonFormField<String>(
                    initialValue: _category,
                    decoration: const InputDecoration(
                      labelText: 'Categoría',
                      prefixIcon: Icon(Icons.sell_outlined),
                    ),
                    items: Task.categories
                        .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                        .toList(),
                    onChanged: _saving
                        ? null
                        : (v) => setState(() {
                            _category = v!;
                            _dirty = true;
                          }),
                  ),
                  const SizedBox(height: 22),
                  const Text(
                    'Prioridad',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    children: Task.priorities
                        .map(
                          (p) => ChoiceChip(
                            label: Text(p),
                            selected: _priority == p,
                            onSelected: _saving
                                ? null
                                : (_) => setState(() {
                                    _priority = p;
                                    _dirty = true;
                                  }),
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: 12),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Tarea completada'),
                    subtitle: const Text(
                      'Puedes cambiar el estado cuando quieras.',
                    ),
                    value: _completed,
                    onChanged: _saving
                        ? null
                        : (v) => setState(() {
                            _completed = v;
                            _dirty = true;
                          }),
                  ),
                  const SizedBox(height: 22),
                  FilledButton.icon(
                    key: const Key('save-task'),
                    onPressed: _saving ? null : _save,
                    icon: _saving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.check_rounded),
                    label: Text(
                      widget.task == null
                          ? 'Guardar tarea'
                          : 'Actualizar tarea',
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
