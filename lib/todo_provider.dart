import 'package:flutter/material.dart';
import 'task_model.dart';

class TodoProvider extends ChangeNotifier {
  final List<TodoTask> _tasks = [];

  List<TodoTask> get tasks => _tasks;

  void addTask(String title, String desc) {
    _tasks.add(TodoTask(
      id: DateTime.now().toString(),
      title: title,
      description: desc,
      dateTime: DateTime.now(),
    ));
    notifyListeners();
  }

  void toggleDone(String id) {
    int index = _tasks.indexWhere((t) => t.id == id);
    _tasks[index].isDone = !_tasks[index].isDone;
    notifyListeners();
  }

  void deleteTask(String id) {
    _tasks.removeWhere((t) => t.id == id);
    notifyListeners();
  }

  void editTask(String id, String newTitle, String newDesc) {
    int index = _tasks.indexWhere((t) => t.id == id);
    _tasks[index].title = newTitle;
    _tasks[index].description = newDesc;
    notifyListeners();
  }
}