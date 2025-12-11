import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../api/api_config.dart';

class AddNewsScreen extends StatefulWidget {
  const AddNewsScreen({super.key});

  @override
  State<AddNewsScreen> createState() => _AddNewsScreenState();
}

class _AddNewsScreenState extends State<AddNewsScreen> {
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  final _imageUrlController =
      TextEditingController(); // Controller baru untuk Gambar

  bool _isLoading = false;
  String _previewImageUrl = ''; // Variabel untuk menampung preview gambar

  // Fungsi Submit
  Future<void> _submitNews() async {
    if (_titleController.text.isEmpty || _contentController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Judul dan Konten wajib diisi!'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    try {
      final response = await http.post(
        Uri.parse(ApiConfig.news),
        body: {
          'title': _titleController.text,
          'content': _contentController.text,
          'image_url': _imageUrlController.text, // Kirim URL gambar ke backend
        },
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Berita berhasil dipublikasikan!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context, true); // Kembali & beritahu Home untuk refresh
      } else {
        throw Exception('Gagal posting: ${response.statusCode}');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  // Fungsi helper untuk update preview saat text berubah
  void _updatePreview() {
    setState(() {
      _previewImageUrl = _imageUrlController.text;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          'Tulis Berita',
          style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          // Tombol Post di pojok kanan atas (ala Twitter/X)
          Padding(
            padding: const EdgeInsets.only(right: 16.0, top: 10, bottom: 10),
            child: ElevatedButton(
              onPressed: _isLoading ? null : _submitNews,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blueAccent,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                elevation: 0,
              ),
              child: _isLoading
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Text('Posting'),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. INPUT JUDUL
            TextField(
              controller: _titleController,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              decoration: const InputDecoration(
                hintText: 'Apa Judul Beritanya?',
                hintStyle: TextStyle(color: Colors.grey, fontSize: 24),
                border: InputBorder.none, // Tanpa garis border agar bersih
              ),
              maxLines: null,
            ),

            const SizedBox(height: 10),

            // 2. INPUT GAMBAR (URL) + PREVIEW
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey[200]!),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      const Icon(Icons.link, color: Colors.blueAccent),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: _imageUrlController,
                          decoration: const InputDecoration(
                            hintText: 'Paste URL Gambar (https://...)',
                            border: InputBorder.none,
                            isDense: true,
                          ),
                          keyboardType: TextInputType.url,
                          onChanged: (value) =>
                              _updatePreview(), // Update preview real-time
                        ),
                      ),
                    ],
                  ),

                  // Area Preview Gambar
                  if (_previewImageUrl.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        _previewImageUrl,
                        height: 150,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            height: 40,
                            color: Colors.red[50],
                            child: const Center(
                              child: Text(
                                'Link gambar tidak valid/rusak',
                                style: TextStyle(color: Colors.red),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 20),

            // 3. INPUT KONTEN
            TextField(
              controller: _contentController,
              style: const TextStyle(fontSize: 16, height: 1.5),
              decoration: const InputDecoration(
                hintText: 'Mulai menulis cerita menarik di sini...',
                border: InputBorder.none,
              ),
              maxLines: null, // Bisa enter sebanyak mungkin
              minLines: 10, // Tinggi minimal
            ),
          ],
        ),
      ),
    );
  }
}
