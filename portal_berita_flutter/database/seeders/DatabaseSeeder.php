<?php

namespace Database\Seeders;

// use Illuminate\Database\Console\Seeds\WithoutModelEvents;
use Illuminate\Database\Seeder;
use App\Models\User;
use App\Models\News;
// use App\Models\Comment; // Uncomment jika nanti sudah membuat CommentFactory

class DatabaseSeeder extends Seeder
{
    /**
     * Seed the application's database.
     */
    public function run(): void
    {
        // 1. Buat 1 User KHUSUS (Agar Anda mudah Login saat testing)
        // Email: test@example.com, Password default biasanya: 'password'
        User::factory()->create([
            'name' => 'Test User',
            'email' => 'test@example.com',
        ]);

        // 2. Buat 5 User ACAK tambahan (Sebagai variasi penulis berita)
        User::factory(5)->create();

        // 3. Buat 50 Berita (News) dengan gambar URL otomatis
        // Pastikan NewsFactory sudah dibuat sesuai langkah sebelumnya
        News::factory(50)->create();
        
        // (Opsional) Jika nanti ada komentar
        // Comment::factory(20)->create(); 
    }
}