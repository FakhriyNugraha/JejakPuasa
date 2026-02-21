<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Project;
use App\Models\Task;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class TaskController extends Controller
{
    /**
     * Ambil semua tugas dalam sebuah proyek.
     * Filter opsional: ?status=todo, pengurutan: ?sort=due_date
     */
    public function index(Request $request, string $projectId): JsonResponse
    {
        // Pastikan proyek dimiliki oleh user yang login
        $project = Project::where('user_id', $request->user()->id)
            ->findOrFail($projectId);

        $query = Task::where('project_id', $project->id);

        // Filter berdasarkan status
        if ($request->filled('status')) {
            $query->where('status', $request->status);
        }

        // Urutkan berdasarkan due_date jika diminta
        if ($request->filled('sort') && $request->sort === 'due_date') {
            $query->orderBy('due_date', 'asc');
        } else {
            $query->orderBy('created_at', 'desc');
        }

        $tasks = $query->get();

        return response()->json([
            'success' => true,
            'data' => $tasks,
        ]);
    }

    /**
     * Tambahkan tugas baru ke dalam proyek.
     * Validasi: due_date tidak boleh melewati end_date proyek.
     */
    public function store(Request $request, string $projectId): JsonResponse
    {
        // Pastikan proyek dimiliki oleh user yang login
        $project = Project::where('user_id', $request->user()->id)
            ->findOrFail($projectId);

        $validated = $request->validate([
            'title' => 'required|string|max:255',
            'description' => 'nullable|string',
            'status' => 'required|in:todo,in_progress,review,done',
            'priority' => 'required|in:low,medium,high,urgent',
            'due_date' => 'nullable|date',
        ]);

        // Validasi bisnis: due_date tidak boleh melebihi end_date proyek
        if (
            !empty($validated['due_date']) &&
            $project->end_date &&
            $validated['due_date'] > $project->end_date->format('Y-m-d')
        ) {
            return response()->json([
                'success' => false,
                'message' => 'Tanggal jatuh tempo tugas tidak boleh melewati tanggal selesai proyek (' . $project->end_date->format('d/m/Y') . ').',
            ], 422);
        }

        $task = Task::create([
            ...$validated,
            'project_id' => $project->id,
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Tugas berhasil ditambahkan.',
            'data' => $task,
        ], 201);
    }

    /**
     * Perbarui detail tugas (termasuk perubahan status di Kanban board).
     * URL disederhanakan tanpa projectId agar mudah dipakai di drag-and-drop.
     */
    public function update(Request $request, string $taskId): JsonResponse
    {
        // Cari task dan pastikan proyeknya milik user yang login
        $task = Task::whereHas('project', function ($q) use ($request) {
            $q->where('user_id', $request->user()->id);
        })->findOrFail($taskId);

        $validated = $request->validate([
            'title' => 'sometimes|string|max:255',
            'description' => 'nullable|string',
            'status' => 'sometimes|in:todo,in_progress,review,done',
            'priority' => 'sometimes|in:low,medium,high,urgent',
            'due_date' => 'nullable|date',
        ]);

        // Validasi bisnis: due_date tidak boleh melebihi end_date proyek
        if (!empty($validated['due_date'])) {
            $project = $task->project;
            if ($project->end_date && $validated['due_date'] > $project->end_date->format('Y-m-d')) {
                return response()->json([
                    'success' => false,
                    'message' => 'Tanggal jatuh tempo tugas tidak boleh melewati tanggal selesai proyek (' . $project->end_date->format('d/m/Y') . ').',
                ], 422);
            }
        }

        $task->update($validated);

        return response()->json([
            'success' => true,
            'message' => 'Tugas berhasil diperbarui.',
            'data' => $task,
        ]);
    }

    /**
     * Hapus satu tugas.
     */
    public function destroy(Request $request, string $taskId): JsonResponse
    {
        $task = Task::whereHas('project', function ($q) use ($request) {
            $q->where('user_id', $request->user()->id);
        })->findOrFail($taskId);

        $task->delete();

        return response()->json([
            'success' => true,
            'message' => 'Tugas berhasil dihapus.',
        ]);
    }
}
