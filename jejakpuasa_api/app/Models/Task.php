<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class Task extends Model
{
    use HasFactory;

    // Field yang boleh diisi via mass assignment
    protected $fillable = [
        'project_id',
        'title',
        'description',
        'status',
        'priority',
        'due_date',
    ];

    // Cast tipe data otomatis
    protected $casts = [
        'due_date' => 'date',
    ];

    /**
     * Relasi: satu tugas dimiliki oleh satu proyek.
     */
    public function project(): BelongsTo
    {
        return $this->belongsTo(Project::class);
    }
}
