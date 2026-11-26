import 'package:flutter/foundation.dart';

import '../models/task.dart';
import '../repositories/task_repository.dart';

class TaskProvider extends ChangeNotifier {
  TaskProvider({TaskRepository? repository})
    : repository = repository ?? TaskRepository();
  final TaskRepository repository;
  List<Task> _tasks = [];
  List<Task> get tasks => List.unmodifiable(_tasks);
  bool loading = true;
  bool busy = false;
  String? error;
  int get total => _tasks.length;
  int get completed => _tasks.where((t) => t.completed).length;
  int get pending => total - completed;
  double get progress => total == 0 ? 0 : completed / total;
  Set<int> get importedIds =>
      _tasks.map((t) => t.apiId).whereType<int>().toSet();
  Map<String, int> get categories => {
    for (final category in Task.categories)
      category: _tasks.where((t) => t.category == category).length,
  };
  Map<String, int> get priorities => {
    for (final priority in Task.priorities)
      priority: _tasks.where((t) => t.priority == priority).length,
  };
  List<Task> get upcoming {
    final list = _tasks
        .where((t) => !t.completed && t.dueDate != null)
        .toList();
    list.sort((a, b) => a.dueDate!.compareTo(b.dueDate!));
    return list.take(4).toList();
  }

  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      _tasks = await repository.readAll();
    } catch (_) {
      error = 'No se pudieron cargar las tareas. Reintenta para abrir tu base local.';
    }
    loading = false;
    notifyListeners();
  }

  Future<T> _mutate<T>(Future<T> Function() action) async {
    if (busy) throw StateError('Espera a que termine la operación anterior.');
    busy = true;
    notifyListeners();
    try {
      final result = await action();
      _tasks = await repository.readAll();
      error = null;
      return result;
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<void> save(Task task) => _mutate(() => repository.save(task));
  Future<void> delete(Task task) => _mutate(() => repository.delete(task.id!));
  Future<void> toggle(Task task) =>
      save(task.copyWith(completed: !task.completed));
  Future<int> importTasks(List<Task> tasks) =>
      _mutate(() => repository.importTasks(tasks));
}
