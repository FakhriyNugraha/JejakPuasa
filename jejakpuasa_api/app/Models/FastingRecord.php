<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class FastingRecord extends Model
{
    use HasFactory;

    // Field yang boleh diisi via mass assignment
    protected $fillable = [
        'user_id',
        'fasting_date',
        'fasting_type',
        'status',
        'notes',
    ];

    // Cast tipe data otomatis
    protected $casts = [
        'fasting_date' => 'date',
    ];

    /**
     * Relasi: satu catatan puasa dimiliki oleh satu user.
     */
    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }
}
