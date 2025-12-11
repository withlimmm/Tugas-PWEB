import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import '../api/api_config.dart';
import 'add_news_screen.dart';
import 'detail_screen.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List _newsList = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchNews();
  }

  // --- LOGIC FETCH DATA (Sama seperti sebelumnya) ---
  Future<void> _fetchNews() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    if (token == null) {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const LoginScreen()),
        );
      }
      return;
    }

    try {
      final response = await http.get(
        Uri.parse(ApiConfig.news),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        List fetchedList = [];

        if (data is List) {
          fetchedList = data;
        } else if (data is Map) {
          fetchedList = data['data'] ?? data['items'] ?? [];
        }

        setState(() {
          _newsList = fetchedList;
          _isLoading = false;
        });
      } else if (response.statusCode == 401) {
        _logout();
      } else {
        setState(() => _isLoading = false);
      }
    } catch (e) {
      print('Fetch News Error: $e');
      setState(() => _isLoading = false);
    }
  }

  String _formatDate(String dateString) {
    try {
      DateTime date = DateTime.parse(dateString);
      // Format lebih singkat ala Sosmed: "12 Dec" atau "10:30"
      return DateFormat('d MMM yyyy').format(date);
    } catch (e) {
      return '-';
    }
  }

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
    );
  }

  // --- UI BUILDER ---
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(
        0xFFF0F2F5,
      ), // Warna background ala Facebook/LinkedIn
      appBar: AppBar(
        title: const Text(
          'News Feed',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black87),
        ),
        backgroundColor: Colors.white,
        elevation: 0.5,
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: Colors.black54),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.redAccent),
            onPressed: _logout,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _newsList.isEmpty
          ? _buildEmptyState()
          : RefreshIndicator(
              onRefresh: _fetchNews,
              child: ListView.builder(
                padding: const EdgeInsets.only(top: 8, bottom: 80),
                itemCount: _newsList.length,
                itemBuilder: (context, index) {
                  final news = _newsList[index];
                  return _buildNewsCard(news);
                },
              ),
            ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.blueAccent,
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddNewsScreen()),
          ).then((_) => _fetchNews());
        },
        child: const Icon(Icons.create, color: Colors.white),
      ),
    );
  }

  // Widget Tampilan Kosong
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.feed_outlined, size: 80, color: Colors.grey[400]),
          const SizedBox(height: 10),
          Text(
            'Belum ada berita terbaru',
            style: TextStyle(color: Colors.grey[600], fontSize: 16),
          ),
          TextButton(onPressed: _fetchNews, child: const Text('Refresh Feed')),
        ],
      ),
    );
  }

  // Widget KARTU BERITA (STYLE ALA SOSMED)
  Widget _buildNewsCard(Map news) {
    // Ambil data user/penulis jika ada
    final String authorName = news['user'] != null
        ? news['user']['name']
        : 'Admin';
    // Ambil inisial untuk avatar
    final String initial = authorName.isNotEmpty
        ? authorName[0].toUpperCase()
        : 'A';

    // Ambil URL gambar
    final String? imageUrl = news['image_url'];

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      color: Colors.white, // Card background putih bersih
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => DetailScreen(newsData: news),
            ),
          ).then((_) => _fetchNews());
        },
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. HEADER: Avatar, Nama, Tanggal
              Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: Colors.blueAccent.withOpacity(0.2),
                    child: Text(
                      initial,
                      style: const TextStyle(
                        color: Colors.blueAccent,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        authorName,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      Text(
                        news['created_at'] != null
                            ? _formatDate(news['created_at'])
                            : 'Baru saja',
                        style: TextStyle(color: Colors.grey[600], fontSize: 12),
                      ),
                    ],
                  ),
                  const Spacer(),
                  const Icon(Icons.more_horiz, color: Colors.grey),
                ],
              ),

              const SizedBox(height: 12),

              // 2. JUDUL BERITA
              Text(
                news['title'] ?? 'Tanpa Judul',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  height: 1.2, // Jarak antar baris judul
                  color: Colors.black87,
                ),
              ),

              const SizedBox(height: 8),

              // 3. ISI SINGKAT (Excerpt)
              Text(
                news['content'] ?? '',
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.black54,
                  height: 1.4,
                ),
              ),

              const SizedBox(height: 12),

              // 4. GAMBAR (Jika ada URL-nya)
              if (imageUrl != null && imageUrl.isNotEmpty)
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    imageUrl,
                    width: double.infinity, // Lebar penuh
                    height: 200, // Tinggi fix
                    fit: BoxFit.cover, // Crop agar rapi
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        height: 200,
                        width: double.infinity,
                        color: Colors.grey[200],
                        child: const Icon(
                          Icons.broken_image,
                          color: Colors.grey,
                        ),
                      );
                    },
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return Container(
                        height: 200,
                        width: double.infinity,
                        color: Colors.grey[100],
                        child: Center(
                          child: CircularProgressIndicator(
                            value: loadingProgress.expectedTotalBytes != null
                                ? loadingProgress.cumulativeBytesLoaded /
                                      loadingProgress.expectedTotalBytes!
                                : null,
                          ),
                        ),
                      );
                    },
                  ),
                ),

              const SizedBox(height: 12),
              const Divider(height: 1),
              const SizedBox(height: 8),

              // 5. FOOTER (Action Buttons ala Sosmed)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildActionButton(Icons.favorite_border, "Like"),
                  _buildActionButton(Icons.chat_bubble_outline, "Comment"),
                  _buildActionButton(Icons.share_outlined, "Share"),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Helper untuk tombol footer
  Widget _buildActionButton(IconData icon, String label) {
    return InkWell(
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$label clicked! (Fitur Coming Soon)')),
        );
      },
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.grey[600]),
          const SizedBox(width: 5),
          Text(label, style: TextStyle(color: Colors.grey[600], fontSize: 13)),
        ],
      ),
    );
  }
}
