import 'package:flutter/material.dart';
import '../models/task_model.dart';
import '../repositories/task_repository.dart';

enum TaskFilter { all, pending, completed }

class TaskController extends ChangeNotifier {
  final TaskRepository _taskRepository;

  TaskController({required TaskRepository taskRepository})
      : _taskRepository = taskRepository;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  List<TaskModel> _tasks = [];
  List<TaskModel> get tasks => _tasks;

  TaskFilter _filter = TaskFilter.all;
  TaskFilter get filter => _filter;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  TaskModel? _selectedTask;
  TaskModel? get selectedTask => _selectedTask;

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String? message) {
    _errorMessage = message;
    notifyListeners();
  }

  void selectTask(TaskModel? task) {
    _selectedTask = task;
    notifyListeners();
  }

  void changeFilter(TaskFilter filter) {
    _filter = filter;
    notifyListeners();
  }

  Future<void> loadTasks() async {
    _setLoading(true);
    _setError(null);
    try {
      _tasks = await _taskRepository.getTasks();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> createTask(TaskModel task) async {
    _setLoading(true);
    _setError(null);
    try {
      final saved = await _taskRepository.createTask(task);
      _tasks.add(saved);
      notifyListeners();
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> updateTask(TaskModel task) async {
    _setLoading(true);
    _setError(null);
    try {
      final updated = await _taskRepository.updateTask(task);
      final index = _tasks.indexWhere((t) => t.objectId == updated.objectId);
      if (index != -1) {
        _tasks[index] = updated;
      }
      notifyListeners();
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> toggleTaskStatus(TaskModel task) async {
    _setError(null);
    final toggled = task.copyWith(isDone: !task.isDone);
    
    // Optimistic update
    final index = _tasks.indexWhere((t) => t.objectId == task.objectId);
    if (index != -1) {
      _tasks[index] = toggled;
      notifyListeners();
    }

    try {
      await _taskRepository.updateTask(toggled);
      return true;
    } catch (e) {
      // Revert optimistic update
      if (index != -1) {
        _tasks[index] = task;
        notifyListeners();
      }
      _setError(e.toString());
      return false;
    }
  }

  Future<bool> deleteTask(String objectId) async {
    _setLoading(true);
    _setError(null);
    try {
      await _taskRepository.deleteTask(objectId);
      _tasks.removeWhere((t) => t.objectId == objectId);
      notifyListeners();
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }
}
