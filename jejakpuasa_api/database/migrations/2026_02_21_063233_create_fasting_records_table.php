<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * Buat tabel fasting_records untuk menyimpan riwayat puasa pengguna.
     */
    public function up(): void
    {
        Schema::create('fasting_records', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained('users')->onDelete('cascade');
            $table->date('fasting_date');
            $table->enum('fasting_type', [
                'ramadhan',
                'senin-kamis',
                'daud',
                'ayyamul-bidh',
                'qadha',
                'other'
            ]);
            $table->enum('status', ['planned', 'completed', 'broken'])->default('planned');
            $table->text('notes')->nullable();
            $table->timestamps();
        });
    }

    /**
     * Hapus tabel fasting_records.
     */
    public function down(): void
    {
        Schema::dropIfExists('fasting_records');
    }
};
