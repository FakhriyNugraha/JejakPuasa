import 'package:flutter/foundation.dart';
import 'package:jejakpuasa_app/models/project_model.dart';
import 'package:jejakpuasa_app/models/task_model.dart';
import 'package:jejakpuasa_app/services/project_service.dart';
import 'package:jejakpuasa_app/services/task_service.dart';

/// ProjectProvider: Mengelola state daftar proyek dan tugas secara global.
class ProjectProvider extends ChangeNotifier {
  List<ProjectModel> _projects = [];
  ProjectModel? _selectedProject;
  List<TaskModel> _tasks = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<ProjectModel> get projects => _projects;
  ProjectModel? get selectedProject => _selectedProject;
  List<TaskModel> get tasks => _tasks;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void _setLoading(bool v) { _isLoading = v; notifyListeners(); }
  void _setError(String? v) { _errorMessage = v; notifyListeners(); }

  // ========================
  // Operasi Proyek
  // ========================

  Future<void> loadProjects({String? status}) async {
    _setLoading(true);
    _setError(null);
    try {
      _projects = await ProjectService.getProjects(status: status);
    } catch (e) {
      _setError(e.toString().replaceAll('Exception: ', ''));
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loadProjectDetail(int projectId) async {
    _setLoading(true);
    try {
      _selectedProject = await ProjectService.getProject(projectId);
      _tasks = _selectedProject!.tasks;
    } catch (e) {
      _setError(e.toString().replaceAll('Exception: ', ''));
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> createProject({
    required String name,
    String? description,
    String status = 'planning',
    String? startDate,
    String? endDate,
  }) async {
    try {
      final project = await ProjectService.createProject(
        name: name,
        description: description,
        status: status,
        startDate: startDate,
        endDate: endDate,
      );
      _projects.insert(0, project);
      notifyListeners();
      return true;
    } catch (e) {
      _setError(e.toString().replaceAll('Exception: ', ''));
      return false;
    }
  }

  Future<bool> updateProject(int id, Map<String, dynamic> data) async {
    try {
      final updated = await ProjectService.updateProject(id, data);
      final index = _projects.indexWhere((p) => p.id == id);
      if (index != -1) {
        _projects[index] = updated;
        notifyListeners();
      }
      return true;
    } catch (e) {
      _setError(e.toString().replaceAll('Exception: ', ''));
      return false;
    }
  }

  Future<bool> deleteProject(int id) async {
    try {
      await ProjectService.deleteProject(id);
      _projects.removeWhere((p) => p.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      _setError(e.toString().replaceAll('Exception: ', ''));
      return false;
    }
  }

  // ========================
  // Operasi Tugas
  // ========================

  Future<void> loadTasks(int projectId, {String? status, String? sort}) async {
    _setLoading(true);
    try {
      _tasks = await TaskService.getTasks(projectId, status: status, sort: sort);
    } catch (e) {
      _setError(e.toString().replaceAll('Exception: ', ''));
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> createTask(
    int projectId, {
    required String title,
    String? description,
    required String status,
    required String priority,
    String? dueDate,
  }) async {
    try {
      final task = await TaskService.createTask(
        projectId,
        title: title,
        description: description,
        status: status,
        priority: priority,
        dueDate: dueDate,
      );
      _tasks.insert(0, task);
      notifyListeners();
      return true;
    } catch (e) {
      _setError(e.toString().replaceAll('Exception: ', ''));
      return false;
    }
  }

  Future<bool> updateTask(int taskId, Map<String, dynamic> data) async {
    try {
      final updated = await TaskService.updateTask(taskId, data);
      final index = _tasks.indexWhere((t) => t.id == taskId);
      if (index != -1) {
        _tasks[index] = updated;
        notifyListeners();
      }
      return true;
    } catch (e) {
      _setError(e.toString().replaceAll('Exception: ', ''));
      return false;
    }
  }

  Future<bool> deleteTask(int taskId) async {
    try {
      await TaskService.deleteTask(taskId);
      _tasks.removeWhere((t) => t.id == taskId);
      notifyListeners();
      return true;
    } catch (e) {
      _setError(e.toString().replaceAll('Exception: ', ''));
      return false;
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
