<?php

namespace App\Http\Controllers;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use App\Models\User;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Auth;

class AuthController extends Controller
{
    // 1. REGISTER (Daftar Akun Baru)
    public function register(Request $request)
    {
        // Validasi input
        $validatedData = $request->validate([
            'name' => 'required|max:55',
            'email' => 'email|required|unique:users',
            'password' => 'required|confirmed' // Pastikan ada field password_confirmation di body
        ]);

        // Enkripsi password sebelum disimpan
        $validatedData['password'] = Hash::make($request->password);

        // Buat User
        $user = User::create($validatedData);

        // Langsung buat token agar user tidak perlu login ulang setelah daftar
        $accessToken = $user->createToken('authToken')->accessToken;

        return response()->json([
            'user' => $user,
            'access_token' => $accessToken,
            'message' => 'Register berhasil!'
        ], 201);
    }

    // 2. LOGIN (Masuk & Ambil Token)
    public function login(Request $request)
    {
        $loginData = $request->validate([
            'email' => 'email|required',
            'password' => 'required'
        ]);

        // Cek kredensial
        if (!auth()->attempt($loginData)) {
            return response()->json(['message' => 'Email atau Password salah'], 401);
        }

        // Jika berhasil, buat token
        $accessToken = auth()->user()->createToken('authToken')->accessToken;

        return response()->json([
            'user' => auth()->user(),
            'access_token' => $accessToken,
            'message' => 'Login berhasil!'
        ]);
    }

    // 3. LOGOUT (Hapus Token)
    public function logout(Request $request)
    {
        // Menghapus token dari database (revoke)
        $request->user()->token()->revoke();

        return response()->json([
            'message' => 'Logout berhasil, token dihapus.'
        ]);
    }
}