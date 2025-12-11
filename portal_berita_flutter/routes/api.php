<?php

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;
use App\Http\Controllers\AuthController;
use App\Http\Controllers\NewsController;

/*
|--------------------------------------------------------------------------
| API Routes
|--------------------------------------------------------------------------
*/

// ========================================================================
// 1. ROUTE PUBLIK (Bisa diakses tanpa Token/Login)
// ========================================================================

// Auth: Daftar & Masuk
Route::post('/register', [AuthController::class, 'register']);
Route::post('/login', [AuthController::class, 'login']);

// Berita: Lihat daftar & detail
Route::get('/news', [NewsController::class, 'index']);
Route::get('/news/{id}', [NewsController::class, 'show']);

// Komentar: Lihat daftar komentar (Sebaiknya publik agar orang bisa baca)
// PERBAIKAN: URL menggunakan 'comments' (jamak) agar sesuai dengan Flutter ApiConfig
Route::get('/news/{id}/comments', [NewsController::class, 'indexComments']);


// ========================================================================
// 2. ROUTE PRIVATE (Wajib Login / Header Authorization: Bearer <token>)
// ========================================================================

// Gunakan 'auth:sanctum' (Default Laravel Modern) 
// Jika Anda menggunakan Passport, ubah kembali ke 'auth:api'
Route::middleware('auth:api')->group(function () {

    // User: Cek data diri sendiri (untuk debug/profil)
    Route::get('/user', function (Request $request) {
        return $request->user();
    });

    // Auth: Keluar
    Route::post('/logout', [AuthController::class, 'logout']);

    // Berita: Tambah Berita Baru
    Route::post('/news', [NewsController::class, 'store']);
    
    // Berita: Hapus Berita (PENTING: Di Flutter ada tombol hapus, jadi ini wajib ada)
    Route::delete('/news/{id}', [NewsController::class, 'destroy']); // Pastikan fungsi destroy ada di Controller

    // Komentar: Kirim Komentar
    // PERBAIKAN: URL disamakan menjadi 'comments'
    Route::post('/news/{id}/comments', [NewsController::class, 'storeComment']);

});