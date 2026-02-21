<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\FastingRecord;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class FastingRecordController extends Controller
{
    /**
     * Ambil semua catatan puasa milik user yang sedang login.
     * Mendukung filter: ?month=2&year=2025
     */
    public function index(Request $request): JsonResponse
    {
        $query = FastingRecord::where('user_id', $request->user()->id)
            ->orderBy('fasting_date', 'desc');

        // Filter berdasarkan bulan
        if ($request->filled('month')) {
            $query->whereMonth('fasting_date', $request->month);
        }

        // Filter berdasarkan tahun
        if ($request->filled('year')) {
            $query->whereYear('fasting_date', $request->year);
        }

        $records = $query->get();

        return response()->json([
            'success' => true,
            'data' => $records,
        ]);
    }

    /**
     * Simpan catatan puasa baru.
     */
    public function store(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'fasting_date' => 'required|date',
            'fasting_type' => 'required|in:ramadhan,senin-kamis,daud,ayyamul-bidh,qadha,other',
            'status' => 'required|in:planned,completed,broken',
            'notes' => 'nullable|string|max:1000',
        ]);

        $record = FastingRecord::create([
            ...$validated,
            'user_id' => $request->user()->id,
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Catatan puasa berhasil disimpan.',
            'data' => $record,
        ], 201);
    }

    /**
     * Perbarui status catatan puasa.
     */
    public function update(Request $request, string $id): JsonResponse
    {
        $record = FastingRecord::where('user_id', $request->user()->id)
            ->findOrFail($id);

        $validated = $request->validate([
            'fasting_date' => 'sometimes|date',
            'fasting_type' => 'sometimes|in:ramadhan,senin-kamis,daud,ayyamul-bidh,qadha,other',
            'status' => 'sometimes|in:planned,completed,broken',
            'notes' => 'nullable|string|max:1000',
        ]);

        $record->update($validated);

        return response()->json([
            'success' => true,
            'message' => 'Catatan puasa berhasil diperbarui.',
            'data' => $record,
        ]);
    }

    /**
     * Hapus catatan puasa berdasarkan ID.
     */
    public function destroy(Request $request, string $id): JsonResponse
    {
        $record = FastingRecord::where('user_id', $request->user()->id)
            ->findOrFail($id);

        $record->delete();

        return response()->json([
            'success' => true,
            'message' => 'Catatan puasa berhasil dihapus.',
        ]);
    }
}
