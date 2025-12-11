<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class News extends Model
{
    use HasFactory;

    // HAPUS atau KOMENTARI baris ini:
    // protected $guarded = [];

    // GANTI DENGAN INI (agar lebih aman dan spesifik):
    protected $fillable = [
        'title',
        'content',
        'image_url', // <--- PENTING: Kolom ini wajib ada di sini
        'user_id',
    ];

    /**
     * Relasi: Berita dimiliki oleh satu User (penulis)
     */
    public function user()
    {
        return $this->belongsTo(User::class);
    }

    /**
     * Relasi: Berita memiliki banyak Komentar
     */
    public function comments()
    {
        return $this->hasMany(Comment::class);
    }
}