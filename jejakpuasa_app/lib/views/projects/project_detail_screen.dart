import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:jejakpuasa_app/config/app_theme.dart';
import 'package:jejakpuasa_app/models/task_model.dart';
import 'package:jejakpuasa_app/providers/project_provider.dart';
import 'package:provider/provider.dart';

class ProjectDetailScreen extends StatefulWidget {
  final int projectId;

  const ProjectDetailScreen({super.key, required this.projectId});

  @override
  State<ProjectDetailScreen> createState() => _ProjectDetailScreenState();
}

class _ProjectDetailScreenState extends State<ProjectDetailScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<ProjectProvider>().loadProjectDetail(widget.projectId));
  }

  Color _getPriorityColor(String priority) {
    switch (priority) {
      case 'urgent': return Colors.red;
      case 'high': return Colors.orange;
      case 'medium': return Colors.blue;
      case 'low': return Colors.grey;
      default: return Colors.grey;
    }
  }

  Future<void> _showAddTaskDialog() async {
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    String selectedStatus = 'todo';
    String selectedPriority = 'medium';
    DateTime? dueDate;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text('Tambah Tugas', style: GoogleFonts.inter(fontWeight: FontWeight.w700)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleCtrl,
                  decoration: InputDecoration(labelText: 'Judul Tugas *', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: descCtrl,
                  maxLines: 2,
                  decoration: InputDecoration(labelText: 'Deskripsi', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: selectedStatus,
                  decoration: InputDecoration(labelText: 'Status', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
                  items: const [
                    DropdownMenuItem(value: 'todo', child: Text('Belum Mulai')),
                    DropdownMenuItem(value: 'in_progress', child: Text('Sedang Berjalan')),
                    DropdownMenuItem(value: 'review', child: Text('Review')),
                    DropdownMenuItem(value: 'done', child: Text('Selesai')),
                  ],
                  onChanged: (v) => setS(() => selectedStatus = v!),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: selectedPriority,
                  decoration: InputDecoration(labelText: 'Prioritas', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
                  items: const [
                    DropdownMenuItem(value: 'low', child: Text('Rendah')),
                    DropdownMenuItem(value: 'medium', child: Text('Sedang')),
                    DropdownMenuItem(value: 'high', child: Text('Tinggi')),
                    DropdownMenuItem(value: 'urgent', child: Text('Mendesak')),
                  ],
                  onChanged: (v) => setS(() => selectedPriority = v!),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  icon: const Icon(Icons.calendar_today_outlined),
                  label: Text(dueDate != null ? 'Jatuh Tempo: ${dueDate!.day}/${dueDate!.month}/${dueDate!.year}' : 'Pilih Tanggal Jatuh Tempo'),
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: ctx, initialDate: DateTime.now().add(const Duration(days: 7)),
                      firstDate: DateTime.now(), lastDate: DateTime(2030),
                    );
                    if (picked != null) setS(() => dueDate = picked);
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
            ElevatedButton(
              onPressed: () async {
                if (titleCtrl.text.trim().isEmpty) return;
                Navigator.pop(ctx);
                final success = await context.read<ProjectProvider>().createTask(
                  widget.projectId,
                  title: titleCtrl.text.trim(),
                  description: descCtrl.text.isEmpty ? null : descCtrl.text,
                  status: selectedStatus,
                  priority: selectedPriority,
                  dueDate: dueDate?.toIso8601String().substring(0, 10),
                );
                if (!success && mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(context.read<ProjectProvider>().errorMessage ?? 'Gagal menambah tugas'),
                      backgroundColor: AppTheme.errorRed,
                    ),
                  );
                }
              },
              child: const Text('Tambah'),
            ),
          ],
        ),
      ),
    );
  }

  List<TaskModel> _getTasksByStatus(List<TaskModel> tasks, String status) {
    return tasks.where((t) => t.status == status).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ProjectProvider>(
      builder: (ctx, provider, _) {
        final project = provider.selectedProject;

        return Scaffold(
          backgroundColor: AppTheme.background,
          appBar: AppBar(
            title: Text(project?.name ?? 'Detail Proyek'),
            actions: [
              if (project != null)
                Padding(
                  padding: const EdgeInsets.only(right: 16),
                  child: Center(
                    child: Text(
                      '${project.completionPercentage.toStringAsFixed(0)}%',
                      style: GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
            ],
          ),
          body: provider.isLoading && project == null
              ? const Center(child: CircularProgressIndicator(color: AppTheme.primaryGreen))
              : Column(
                  children: [
                    // Progress bar proyek
                    if (project != null) ...[
                      Container(
                        padding: const EdgeInsets.all(16),
                        color: Colors.white,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('Progres Penyelesaian', style: GoogleFonts.inter(fontSize: 13, color: Colors.grey.shade600)),
                                Text('${project.tasks.length} tugas', style: GoogleFonts.inter(fontSize: 13, color: Colors.grey.shade600)),
                              ],
                            ),
                            const SizedBox(height: 8),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: project.completionPercentage / 100,
                                backgroundColor: Colors.grey.shade200,
                                valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.primaryGreen),
                                minHeight: 10,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    // Kanban columns
                    Expanded(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildKanbanColumn('Belum Mulai', 'todo', Colors.blue),
                            const SizedBox(width: 12),
                            _buildKanbanColumn('Berjalan', 'in_progress', Colors.orange),
                            const SizedBox(width: 12),
                            _buildKanbanColumn('Review', 'review', Colors.purple),
                            const SizedBox(width: 12),
                            _buildKanbanColumn('Selesai', 'done', AppTheme.primaryGreen),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: _showAddTaskDialog,
            backgroundColor: AppTheme.primaryGreen,
            icon: const Icon(Icons.add_task, color: Colors.white),
            label: Text('Tugas Baru', style: GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.w600)),
          ),
        );
      },
    );
  }

  Widget _buildKanbanColumn(String title, String status, Color color) {
    final provider = context.read<ProjectProvider>();
    final tasks = _getTasksByStatus(provider.tasks, status);

    return Container(
      width: 240,
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          // Header kolom
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(title, style: GoogleFonts.inter(fontWeight: FontWeight.w700, color: color)),
                Container(
                  width: 24, height: 24,
                  decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                  child: Center(child: Text('${tasks.length}', style: GoogleFonts.inter(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700))),
                ),
              ],
            ),
          ),
          // Daftar tugas
          ...tasks.map((task) => _buildTaskCard(task, color)),
          if (tasks.isEmpty)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text('Kosong', style: GoogleFonts.inter(color: Colors.grey.shade400, fontSize: 13)),
            ),
        ],
      ),
    );
  }

  Widget _buildTaskCard(TaskModel task, Color statusColor) {
    return Card(
      margin: const EdgeInsets.fromLTRB(8, 0, 8, 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(task.title, style: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 13)),
            if (task.description != null && task.description!.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(task.description!, style: GoogleFonts.inter(fontSize: 12, color: Colors.grey.shade600), maxLines: 2, overflow: TextOverflow.ellipsis),
            ],
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: _getPriorityColor(task.priority).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(task.priorityLabel, style: GoogleFonts.inter(fontSize: 10, color: _getPriorityColor(task.priority), fontWeight: FontWeight.w600)),
                ),
                // Tombol ubah status cepat
                PopupMenuButton<String>(
                  iconSize: 18,
                  onSelected: (newStatus) => context.read<ProjectProvider>().updateTask(task.id, {'status': newStatus}),
                  itemBuilder: (_) => [
                    const PopupMenuItem(value: 'todo', child: Text('Belum Mulai')),
                    const PopupMenuItem(value: 'in_progress', child: Text('Berjalan')),
                    const PopupMenuItem(value: 'review', child: Text('Review')),
                    const PopupMenuItem(value: 'done', child: Text('Selesai')),
                  ],
                  child: Icon(Icons.swap_horiz, size: 18, color: Colors.grey.shade500),
                ),
              ],
            ),
            if (task.dueDate != null) ...[
              const SizedBox(height: 4),
              Row(
                children: [
                  Icon(Icons.schedule, size: 12, color: Colors.grey.shade500),
                  const SizedBox(width: 4),
                  Text(task.dueDate!, style: GoogleFonts.inter(fontSize: 11, color: Colors.grey.shade500)),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
