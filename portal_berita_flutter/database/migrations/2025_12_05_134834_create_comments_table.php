<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * Run the migrations.
     */
    public function up(): void
    {
        Schema::create('comments', function (Blueprint $table) {
            $table->id();
            $table->text('body'); // Isi komentar
            
            // Relasi: Siapa yang berkomentar
            $table->foreignId('user_id')->constrained()->onDelete('cascade');
            
            // Relasi: Komentar ini untuk berita yang mana
            // Karena nama tabelnya 'news', kita harus spesifik
            $table->foreignId('news_id')->constrained('news')->onDelete('cascade');
            
            $table->timestamps();
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('comments');
    }
};
