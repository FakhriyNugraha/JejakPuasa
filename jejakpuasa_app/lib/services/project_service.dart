import 'package:jejakpuasa_app/models/project_model.dart';
import 'package:jejakpuasa_app/services/api_service.dart';

/// ProjectService: Mengelola semua operasi proyek.
class ProjectService {
  /// Ambil semua proyek milik user (bisa difilter berdasarkan status).
  static Future<List<ProjectModel>> getProjects({String? status}) async {
    String endpoint = '/projects';
    if (status != null) endpoint += '?status=$status';

    final response = await ApiService.get(endpoint);
    final List<dynamic> data = response['data'];
    return data.map((json) => ProjectModel.fromJson(json)).toList();
  }

  /// Ambil detail satu proyek beserta daftar tasknya.
  static Future<ProjectModel> getProject(int id) async {
    final response = await ApiService.get('/projects/$id');
    return ProjectModel.fromJson(response['data']);
  }

  /// Buat proyek baru.
  static Future<ProjectModel> createProject({
    required String name,
    String? description,
    String status = 'planning',
    String? startDate,
    String? endDate,
  }) async {
    final body = <String, dynamic>{'name': name, 'status': status};
    if (description != null) body['description'] = description;
    if (startDate != null) body['start_date'] = startDate;
    if (endDate != null) body['end_date'] = endDate;

    final response = await ApiService.post('/projects', body);
    return ProjectModel.fromJson(response['data']);
  }

  /// Perbarui proyek.
  static Future<ProjectModel> updateProject(int id, Map<String, dynamic> data) async {
    final response = await ApiService.put('/projects/$id', data);
    return ProjectModel.fromJson(response['data']);
  }

  /// Hapus proyek (beserta semua task di dalamnya).
  static Future<void> deleteProject(int id) async {
    await ApiService.delete('/projects/$id');
  }
}
