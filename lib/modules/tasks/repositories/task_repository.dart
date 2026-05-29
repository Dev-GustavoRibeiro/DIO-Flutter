import '../../../core/network/back4app_client.dart';
import '../../../core/network/dio_client.dart';
import '../models/task_model.dart';

class TaskRepository {
  final Back4AppClient _back4AppClient;

  TaskRepository({required Back4AppClient back4AppClient})
      : _back4AppClient = back4AppClient;

  Future<List<TaskModel>> getTasks() async {
    try {
      final response = await _back4AppClient.dio.get('/classes/Task');
      final results = response.data['results'] as List?;
      if (results == null) return [];
      return results.map((json) => TaskModel.fromJson(json)).toList();
    } catch (e) {
      throw DioClient.handleError(e);
    }
  }

  Future<TaskModel> createTask(TaskModel task) async {
    try {
      final response = await _back4AppClient.dio.post(
        '/classes/Task',
        data: task.toJson(),
      );
      final objectId = response.data['objectId'] as String;
      return task.copyWith(objectId: objectId);
    } catch (e) {
      throw DioClient.handleError(e);
    }
  }

  Future<TaskModel> updateTask(TaskModel task) async {
    if (task.objectId == null) {
      throw ArgumentError('ID da tarefa inválido para atualização.');
    }
    try {
      // Create JSON data without objectId to avoid error in Parse
      final data = task.toJson()..remove('objectId');
      await _back4AppClient.dio.put(
        '/classes/Task/${task.objectId}',
        data: data,
      );
      return task;
    } catch (e) {
      throw DioClient.handleError(e);
    }
  }

  Future<void> deleteTask(String objectId) async {
    try {
      await _back4AppClient.dio.delete('/classes/Task/$objectId');
    } catch (e) {
      throw DioClient.handleError(e);
    }
  }
}
