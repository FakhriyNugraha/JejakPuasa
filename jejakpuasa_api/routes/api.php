<?php

use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\FastingRecordController;
use App\Http\Controllers\Api\ProjectController;
use App\Http\Controllers\Api\TaskController;
use Illuminate\Support\Facades\Route;

/*
|--------------------------------------------------------------------------
| API Routes - JejakPuasa
|--------------------------------------------------------------------------
*/

// =============================================
// Endpoint Autentikasi (Publik - tanpa token)
// =============================================
Route::post('/register', [AuthController::class, 'register']);
Route::post('/login', [AuthController::class, 'login']);

// =============================================
// Endpoint yang memerlukan token (auth:sanctum)
// =============================================
Route::middleware('auth:sanctum')->group(function () {

    // Auth
    Route::post('/logout', [AuthController::class, 'logout']);
    Route::get('/me', [AuthController::class, 'me']);

    // Catatan Puasa
    Route::get('/fasting-records', [FastingRecordController::class, 'index']);
    Route::post('/fasting-records', [FastingRecordController::class, 'store']);
    Route::put('/fasting-records/{id}', [FastingRecordController::class, 'update']);
    Route::delete('/fasting-records/{id}', [FastingRecordController::class, 'destroy']);

    // Manajemen Proyek
    Route::get('/projects', [ProjectController::class, 'index']);
    Route::post('/projects', [ProjectController::class, 'store']);
    Route::get('/projects/{id}', [ProjectController::class, 'show']);
    Route::put('/projects/{id}', [ProjectController::class, 'update']);
    Route::delete('/projects/{id}', [ProjectController::class, 'destroy']);

    // Tugas dalam Proyek
    Route::get('/projects/{projectId}/tasks', [TaskController::class, 'index']);
    Route::post('/projects/{projectId}/tasks', [TaskController::class, 'store']);

    // Update & hapus tugas langsung (tanpa projectId di URL)
    Route::put('/tasks/{taskId}', [TaskController::class, 'update']);
    Route::delete('/tasks/{taskId}', [TaskController::class, 'destroy']);
});
