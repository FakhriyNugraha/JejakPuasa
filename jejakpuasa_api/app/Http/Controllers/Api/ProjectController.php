<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Project;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class ProjectController extends Controller
{
    /**
     * Ambil semua proyek milik user yang login.
     * Filter opsional: ?status=active
     */
    public function index(Request $request): JsonResponse
    {
        $query = Project::where('user_id', $request->user()->id)
            ->withCount([
                'tasks',
                'tasks as done_tasks_count' => function ($q) {
                    $q->where('status', 'done');
                }
            ]);

        // Filter berdasarkan status
        if ($request->filled('status')) {
            $query->where('status', $request->status);
        }

        $projects = $query->get()->map(function ($project) {
            $project->completion_percentage = $project->completion_percentage;
            return $project;
        });

        return response()->json([
            'success' => true,
            'data' => $projects,
        ]);
    }

    /**
     * Simpan proyek baru.
     */
    public function store(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'name' => 'required|string|max:255',
            'description' => 'nullable|string',
            'status' => 'nullable|in:planning,active,on_hold,completed',
            'start_date' => 'nullable|date',
            'end_date' => 'nullable|date|after_or_equal:start_date',
        ]);

        $project = Project::create([
            ...$validated,
            'user_id' => $request->user()->id,
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Proyek berhasil dibuat.',
            'data' => $project,
        ], 201);
    }

    /**
     * Tampilkan detail satu proyek beserta persentase penyelesaian dan daftar tugas.
     */
    public function show(Request $request, string $id): JsonResponse
    {
        $project = Project::where('user_id', $request->user()->id)
            ->with('tasks')
            ->findOrFail($id);

        return response()->json([
            'success' => true,
            'data' => [
                ...$project->toArray(),
                'completion_percentage' => $project->completion_percentage,
            ],
        ]);
    }

    /**
     * Perbarui detail proyek.
     */
    public function update(Request $request, string $id): JsonResponse
    {
        $project = Project::where('user_id', $request->user()->id)
            ->findOrFail($id);

        $validated = $request->validate([
            'name' => 'sometimes|string|max:255',
            'description' => 'nullable|string',
            'status' => 'sometimes|in:planning,active,on_hold,completed',
            'start_date' => 'nullable|date',
            'end_date' => 'nullable|date|after_or_equal:start_date',
        ]);

        $project->update($validated);

        return response()->json([
            'success' => true,
            'message' => 'Proyek berhasil diperbarui.',
            'data' => $project,
        ]);
    }

    /**
     * Hapus proyek (beserta tugas-tugasnya via cascade).
     */
    public function destroy(Request $request, string $id): JsonResponse
    {
        $project = Project::where('user_id', $request->user()->id)
            ->findOrFail($id);

        $project->delete();

        return response()->json([
            'success' => true,
            'message' => 'Proyek berhasil dihapus.',
        ]);
    }
}
