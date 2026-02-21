import 'package:jejakpuasa_app/models/task_model.dart';
import 'package:jejakpuasa_app/services/api_service.dart';

/// TaskService: Mengelola semua operasi tugas di dalam proyek.
class TaskService {
  /// Ambil daftar tugas dalam proyek (bisa filter dan sort).
  static Future<List<TaskModel>> getTasks(
    int projectId, {
    String? status,
    String? sort,
  }) async {
    String endpoint = '/projects/$projectId/tasks';
    List<String> params = [];
    if (status != null) params.add('status=$status');
    if (sort != null) params.add('sort=$sort');
    if (params.isNotEmpty) endpoint += '?${params.join('&')}';

    final response = await ApiService.get(endpoint);
    final List<dynamic> data = response['data'];
    return data.map((json) => TaskModel.fromJson(json)).toList();
  }

  /// Buat tugas baru di dalam proyek.
  static Future<TaskModel> createTask(
    int projectId, {
    required String title,
    String? description,
    required String status,
    required String priority,
    String? dueDate,
  }) async {
    final body = <String, dynamic>{
      'title': title,
      'status': status,
      'priority': priority,
    };
    if (description != null) body['description'] = description;
    if (dueDate != null) body['due_date'] = dueDate;

    final response = await ApiService.post('/projects/$projectId/tasks', body);
    return TaskModel.fromJson(response['data']);
  }

  /// Perbarui tugas (misalnya drag-and-drop Kanban).
  static Future<TaskModel> updateTask(int taskId, Map<String, dynamic> data) async {
    final response = await ApiService.put('/tasks/$taskId', data);
    return TaskModel.fromJson(response['data']);
  }

  /// Hapus satu tugas.
  static Future<void> deleteTask(int taskId) async {
    await ApiService.delete('/tasks/$taskId');
  }
}
