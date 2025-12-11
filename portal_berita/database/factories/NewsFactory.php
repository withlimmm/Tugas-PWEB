<?php

namespace Database\Factories;

use Illuminate\Database\Eloquent\Factories\Factory;
use App\Models\User; // Jangan lupa import ini

class NewsFactory extends Factory
{
    public function definition()
    {
        // Kita gunakan layanan picsum.photos untuk gambar acak
        // Tambahkan angka random di URL agar gambarnya beda-beda
        $randomId = rand(1, 1000); 
        
        return [
            'title' => $this->faker->sentence(6), // Judul 6 kata
            'content' => $this->faker->paragraph(10), // Konten 10 kalimat
            // URL Gambar Random ukuran 640x480
            'image_url' => "https://picsum.photos/seed/{$randomId}/640/480",
            
            // Ambil user acak dari database, atau buat baru jika kosong
            'user_id' => User::inRandomOrder()->first()->id ?? User::factory(),
        ];
    }
}