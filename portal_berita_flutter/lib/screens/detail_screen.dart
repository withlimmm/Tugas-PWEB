import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import '../api/api_config.dart';

class DetailScreen extends StatefulWidget {
  final Map newsData;

  const DetailScreen({super.key, required this.newsData});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  final _commentController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  List _commentsList = [];
  bool _isLoadingComments = true;
  bool _isPostingComment = false;

  @override
  void initState() {
    super.initState();
    _fetchComments();
  }

  @override
  void dispose() {
    _commentController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  // --- LOGIC AREA ---

  String _formatDate(String dateString) {
    try {
      DateTime date = DateTime.parse(dateString);
      return DateFormat('d MMMM yyyy').format(date);
    } catch (e) {
      return '-';
    }
  }

  Future<void> _fetchComments() async {
    setState(() => _isLoadingComments = true);
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    final newsId = widget.newsData['id'];

    try {
      final response = await http.get(
        Uri.parse(ApiConfig.newsCommentEndpoint(newsId)),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        List fetchedList = [];

        // Handle format response Laravel (bisa langsung list atau dibungkus 'data')
        if (data is List) {
          fetchedList = data;
        } else if (data is Map) {
          if (data.containsKey('data') && data['data'] is List) {
            fetchedList = data['data'];
          } else {
            fetchedList = data['comments'] ?? [];
          }
        }

        if (mounted) {
          setState(() {
            _commentsList = fetchedList;
          });
        }
      }
    } catch (e) {
      print('Error fetching comments: $e');
    } finally {
      if (mounted) setState(() => _isLoadingComments = false);
    }
  }

  // --- FUNGSI POST KOMENTAR (YANG DIPERBAIKI) ---
  Future<void> _postComment() async {
    // 1. Validasi Input Kosong
    if (_commentController.text.trim().isEmpty) return;

    // 2. Tutup Keyboard agar UX lebih enak
    FocusScope.of(context).unfocus();

    setState(() => _isPostingComment = true);

    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    final newsId = widget.newsData['id'];

    try {
      final response = await http.post(
        Uri.parse(ApiConfig.newsCommentEndpoint(newsId)),
        // PERBAIKAN: Kirim sebagai JSON String
        body: jsonEncode({'body': _commentController.text.trim()}),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
          // PERBAIKAN: Wajib ada Content-Type JSON
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        _commentController.clear();
        await _fetchComments(); // Refresh list

        // Auto scroll ke komentar paling baru (paling bawah)
        if (_scrollController.hasClients) {
          Future.delayed(const Duration(milliseconds: 100), () {
            _scrollController.animateTo(
              _scrollController.position.maxScrollExtent,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOut,
            );
          });
        }

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Komentar berhasil dikirim!'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        // Handle Error dari Server
        String errorMsg = 'Gagal mengirim komentar.';
        try {
          final errBody = jsonDecode(response.body);
          errorMsg = errBody['message'] ?? errorMsg;
        } catch (_) {}

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('$errorMsg (Code: ${response.statusCode})'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Koneksi Error: $e')));
      }
    } finally {
      if (mounted) setState(() => _isPostingComment = false);
    }
  }

  Future<void> _deleteNews(BuildContext context) async {
    final confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Berita'),
        content: const Text('Yakin ingin menghapus?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    final id = widget.newsData['id'];

    try {
      final response = await http.delete(
        Uri.parse('${ApiConfig.news}/$id'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );
      if (response.statusCode == 200 && context.mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      // ignore error
    }
  }

  // --- UI BUILDER ---
  @override
  Widget build(BuildContext context) {
    final String imageUrl = widget.newsData['image_url'] ?? '';
    final String authorName = widget.newsData['user'] != null
        ? widget.newsData['user']['name']
        : 'Penulis';
    final String authorInitial = authorName.isNotEmpty ? authorName[0] : 'A';

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          Expanded(
            child: CustomScrollView(
              controller: _scrollController,
              slivers: [
                // 1. SLIVER APP BAR (Header Gambar Parallax)
                SliverAppBar(
                  expandedHeight: 300.0,
                  pinned: true,
                  backgroundColor: Colors.white,
                  elevation: 0,
                  iconTheme: const IconThemeData(color: Colors.black87),
                  actions: [
                    IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                      onPressed: () => _deleteNews(context),
                    ),
                  ],
                  flexibleSpace: FlexibleSpaceBar(
                    background: imageUrl.isNotEmpty
                        ? Image.network(
                            imageUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (ctx, err, stack) =>
                                Container(color: Colors.grey[300]),
                          )
                        : Container(
                            color: Colors.blueAccent,
                            child: const Center(
                              child: Icon(
                                Icons.article,
                                size: 80,
                                color: Colors.white54,
                              ),
                            ),
                          ),
                  ),
                ),

                // 2. KONTEN BERITA
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.blue[50],
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                'NEWS',
                                style: TextStyle(
                                  color: Colors.blue[800],
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              widget.newsData['created_at'] != null
                                  ? _formatDate(widget.newsData['created_at'])
                                  : '',
                              style: TextStyle(
                                color: Colors.grey[500],
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 12),

                        Text(
                          widget.newsData['title'] ?? 'Tanpa Judul',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            height: 1.3,
                            color: Colors.black87,
                          ),
                        ),

                        const SizedBox(height: 20),

                        Row(
                          children: [
                            CircleAvatar(
                              radius: 18,
                              backgroundColor: Colors.black12,
                              child: Text(
                                authorInitial,
                                style: const TextStyle(color: Colors.black87),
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
                                    fontSize: 14,
                                  ),
                                ),
                                const Text(
                                  'Verified Author',
                                  style: TextStyle(
                                    color: Colors.blue,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),

                        const SizedBox(height: 25),
                        const Divider(height: 1),
                        const SizedBox(height: 25),

                        Text(
                          widget.newsData['content'] ?? '',
                          style: const TextStyle(
                            fontSize: 16,
                            height: 1.8,
                            color: Colors.black87,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // 3. HEADER KOMENTAR
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 10,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Divider(thickness: 4, color: Color(0xFFF5F5F5)),
                        const SizedBox(height: 20),
                        Text(
                          'Komentar (${_commentsList.length})',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 15),
                      ],
                    ),
                  ),
                ),

                // 4. LIST KOMENTAR
                _commentsList.isEmpty
                    ? SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.all(40.0),
                          child: Center(
                            child: Text(
                              'Belum ada komentar. Jadilah yang pertama!',
                              style: TextStyle(color: Colors.grey[400]),
                            ),
                          ),
                        ),
                      )
                    : SliverList(
                        delegate: SliverChildBuilderDelegate((context, index) {
                          final comment = _commentsList[index];
                          return _buildCommentItem(comment);
                        }, childCount: _commentsList.length),
                      ),

                const SliverToBoxAdapter(child: SizedBox(height: 20)),
              ],
            ),
          ),

          // 5. INPUT BAR (STICKY DI BAWAH)
          _buildInputBar(),
        ],
      ),
    );
  }

  // WIDGET ITEM KOMENTAR
  Widget _buildCommentItem(Map comment) {
    final userName = comment['user']?['name'] ?? 'User';
    final initial = userName.isNotEmpty ? userName[0].toUpperCase() : 'U';
    final date = comment['created_at'] != null
        ? DateFormat('d MMM').format(DateTime.parse(comment['created_at']))
        : '';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: Colors.grey[200],
            child: Text(
              initial,
              style: TextStyle(fontSize: 12, color: Colors.grey[800]),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      userName,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    Text(
                      date,
                      style: TextStyle(fontSize: 11, color: Colors.grey[500]),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  comment['body'] ?? '',
                  style: const TextStyle(fontSize: 14, color: Colors.black87),
                ),
                const SizedBox(height: 8),
                const Divider(height: 1, color: Color(0xFFEEEEEE)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // WIDGET INPUT BAR
  Widget _buildInputBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            offset: const Offset(0, -2),
            blurRadius: 10,
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0F2F5),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: TextField(
                  controller: _commentController,
                  decoration: const InputDecoration(
                    hintText: 'Tulis komentar...',
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(vertical: 10),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            _isPostingComment
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : IconButton(
                    onPressed: _postComment,
                    icon: const Icon(
                      Icons.send_rounded,
                      color: Colors.blueAccent,
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}
