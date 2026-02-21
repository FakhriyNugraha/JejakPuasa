import 'task_model.dart';

class ProjectModel {
  final int id;
  final int userId;
  final String name;
  final String? description;
  final String status;
  final String? startDate;
  final String? endDate;
  final double completionPercentage;
  final List<TaskModel> tasks;

  ProjectModel({
    required this.id,
    required this.userId,
    required this.name,
    this.description,
    required this.status,
    this.startDate,
    this.endDate,
    this.completionPercentage = 0.0,
    this.tasks = const [],
  });

  factory ProjectModel.fromJson(Map<String, dynamic> json) => ProjectModel(
        id: json['id'],
        userId: json['user_id'],
        name: json['name'] ?? '',
        description: json['description'],
        status: json['status'] ?? 'planning',
        startDate: json['start_date'],
        endDate: json['end_date'],
        completionPercentage:
            (json['completion_percentage'] as num?)?.toDouble() ?? 0.0,
        tasks: (json['tasks'] as List<dynamic>?)
                ?.map((t) => TaskModel.fromJson(t))
                .toList() ??
            [],
      );

  // Label status dalam bahasa Indonesia
  String get statusLabel {
    const labels = {
      'planning': 'Perencanaan',
      'active': 'Aktif',
      'on_hold': 'Ditunda',
      'completed': 'Selesai',
    };
    return labels[status] ?? status;
  }
}
