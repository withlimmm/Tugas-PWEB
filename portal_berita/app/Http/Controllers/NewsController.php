<?php

namespace App\Http\Controllers;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use App\Models\News;
use App\Models\Comment;
use Illuminate\Support\Facades\Auth;

class NewsController extends Controller
{
    // ==========================================================
    // 1. INDEX: Tampilkan semua berita (Public)
    // ==========================================================
    public function index()
    {
        // Mengambil berita terbaru beserta data penulisnya (user)
        // 'latest()' mengurutkan dari yang paling baru dibuat
        $news = News::with('user')->latest()->get();
        
        return response()->json($news);
    }

    // ==========================================================
    // 2. SHOW: Tampilkan detail 1 berita (Public)
    // ==========================================================
    public function show($id)
    {
        // Cari berita berdasarkan ID beserta user dan komentar
        $news = News::with(['user', 'comments.user'])->find($id);

        if (!$news) {
            return response()->json(['message' => 'Berita tidak ditemukan'], 404);
        }

        return response()->json($news);
    }

    // ==========================================================
    // 3. STORE: Tambah berita baru (Wajib Token)
    // ==========================================================
    public function store(Request $request)
    {
        // Validasi input
        $request->validate([
            'title' => 'required|string|max:255',
            'content' => 'required',
            'image_url' => 'nullable|url', // Format harus URL valid jika diisi
        ]);

        // Simpan ke Database
        $news = News::create([
            'title' => $request->title,
            'content' => $request->content,
            'image_url' => $request->image_url,
            // Mengambil ID user dari token yang sedang login
            'user_id' => auth()->id(), 
        ]);

        return response()->json([
            'message' => 'Berita berhasil dibuat!',
            'data' => $news
        ], 201);
    }

    // ==========================================================
    // 4. DESTROY: Hapus berita (Wajib Token) - FUNGSI BARU
    // ==========================================================
    public function destroy($id)
    {
        $news = News::find($id);

        // 1. Cek apakah berita ada
        if (!$news) {
            return response()->json(['message' => 'Berita tidak ditemukan'], 404);
        }

        // 2. Cek apakah user yang login adalah pemilik berita?
        // (Agar user A tidak bisa menghapus berita user B)
        if ($news->user_id != auth()->id()) {
            return response()->json([
                'message' => 'Anda tidak berhak menghapus berita ini'
            ], 403); // 403 Forbidden
        }

        // 3. Hapus Berita
        $news->delete();

        return response()->json([
            'message' => 'Berita berhasil dihapus'
        ], 200);
    }

    // ==========================================================
    // 5. STORE COMMENT: Simpan komentar user (Wajib Token)
    // ==========================================================
    public function storeComment(Request $request, $id)
    {
        $request->validate([
            'body' => 'required|string'
        ]);

        $news = News::find($id);
        if (!$news) {
            return response()->json(['message' => 'Berita tidak ditemukan'], 404);
        }

        $comment = Comment::create([
            'body' => $request->body,
            'user_id' => auth()->id(),
            'news_id' => $id
        ]);

        // Load data user agar Flutter bisa langsung menampilkan nama pengomentar
        $comment->load('user');

        return response()->json([
            'message' => 'Komentar berhasil dikirim',
            'data' => $comment
        ], 201);
    }
    
    // ==========================================================
    // 6. INDEX COMMENTS: Ambil list komentar (Public)
    // ==========================================================
    public function indexComments($id)
    {
        $news = News::find($id);
        
        if (!$news) {
            return response()->json(['message' => 'Berita tidak ditemukan'], 404);
        }
        
        // Ambil komentar urut dari yang terlama ke terbaru (default) atau latest()
        $comments = $news->comments()->with('user')->latest()->get();
        
        // Return dalam wrapper 'data' agar konsisten
        return response()->json(['data' => $comments], 200); 
    }
}