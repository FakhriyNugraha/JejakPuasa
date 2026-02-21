class TaskModel {
  final int id;
  final int projectId;
  final String title;
  final String? description;
  final String status;
  final String priority;
  final String? dueDate;

  TaskModel({
    required this.id,
    required this.projectId,
    required this.title,
    this.description,
    required this.status,
    required this.priority,
    this.dueDate,
  });

  factory TaskModel.fromJson(Map<String, dynamic> json) => TaskModel(
        id: json['id'],
        projectId: json['project_id'],
        title: json['title'] ?? '',
        description: json['description'],
        status: json['status'] ?? 'todo',
        priority: json['priority'] ?? 'medium',
        dueDate: json['due_date'],
      );

  Map<String, dynamic> toJson() => {
        'title': title,
        'description': description,
        'status': status,
        'priority': priority,
        'due_date': dueDate,
      };

  // Label status dalam bahasa Indonesia
  String get statusLabel {
    const labels = {
      'todo': 'Belum Mulai',
      'in_progress': 'Sedang Berjalan',
      'review': 'Review',
      'done': 'Selesai',
    };
    return labels[status] ?? status;
  }

  // Label prioritas
  String get priorityLabel {
    const labels = {
      'low': 'Rendah',
      'medium': 'Sedang',
      'high': 'Tinggi',
      'urgent': 'Mendesak',
    };
    return labels[priority] ?? priority;
  }
}
