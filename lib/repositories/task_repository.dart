import '../database/database_helper.dart';
import '../models/task.dart';

class TaskRepository {
  TaskRepository({DatabaseHelper? database})
    : database = database ?? DatabaseHelper.instance;
  final DatabaseHelper database;
  Future<List<Task>> readAll() => database.readAll();
  Future<void> save(Task task) => database.save(task);
  Future<void> delete(int id) => database.delete(id);
  Future<int> importTasks(List<Task> tasks) => database.importTasks(tasks);
}
