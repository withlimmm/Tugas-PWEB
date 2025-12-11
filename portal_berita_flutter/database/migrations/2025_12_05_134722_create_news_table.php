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
        Schema::create('news', function (Blueprint $table) {
            $table->id();
            $table->string('title'); // Judul berita
            $table->text('content'); // Isi lengkap berita
            $table->string('image_url')->nullable(); // URL Gambar (boleh kosong/nullable)
            
            // Relasi: Berita ditulis oleh User (author)
            // onDelete('cascade') artinya jika user dihapus, beritanya ikut terhapus
            $table->foreignId('user_id')->constrained()->onDelete('cascade');
            
            $table->timestamps();
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('news');
    }
};
