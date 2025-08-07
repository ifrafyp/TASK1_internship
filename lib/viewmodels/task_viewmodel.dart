import 'package:flutter/material.dart';
import '../models/task_model.dart';
import '../services/task_service.dart';

class TaskViewModel extends ChangeNotifier {
  final TaskService _taskService = TaskService();
  List<TaskModel> tasks = [];
  bool isLoading = false;

  Future<void> addTask(TaskModel task, String userId) async {
    isLoading = true;
    notifyListeners();
    await _taskService.addTask(task, userId);
    isLoading = false;
    notifyListeners();
  }

  Future<void> updateTask(TaskModel task, String userId) async {
    await _taskService.updateTask(task, userId);
    notifyListeners();
  }

  Future<void> deleteTask(String taskId, String userId) async {
    await _taskService.deleteTask(taskId, userId);
    notifyListeners();
  }

  void listenToTasks(String userId) {
    _taskService.getTasks(userId).listen((taskList) {
      tasks = taskList;
      notifyListeners();
    });
  }
}
