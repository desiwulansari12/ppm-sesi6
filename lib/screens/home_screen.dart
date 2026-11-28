import 'package:flutter/material.dart';

import '../main.dart' show AppColors;
import '../models/post.dart';
import '../services/post_service.dart';
import 'add_post_screen.dart';
import 'detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final PostService _postService = PostService();
  late Future<List<Post>> _postsFuture;

  @override
  void initState() {
    super.initState();
    // Future dipanggil di initState(), BUKAN di build().
    _postsFuture = _postService.getPosts();
  }

  /// Memuat ulang data (dipakai oleh pull-to-refresh, tombol refresh,
  /// tombol "Coba Lagi", dan setelah membuat pengumuman baru).
  Future<void> _refresh() async {
    final future = _postService.getPosts();
    setState(() {
      _postsFuture = future;
    });
    try {
      await future;
    } catch (_) {
      // Error ditampilkan oleh FutureBuilder.
    }
  }

  Future<void> _openAddPost() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const AddPostScreen()),
    );

    if (!mounted) return;

    if (result == true) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Pengumuman berhasil dibuat!'),
            backgroundColor: Color(0xFF1E8E5A),
            behavior: SnackBarBehavior.floating,
          ),
        );
      _refresh();
    }
  }

  void _openDetail(Post post) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => DetailScreen(post: post)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nusainfo'),
        actions: [
          IconButton(
            tooltip: 'Muat ulang',
            icon: const Icon(Icons.refresh_rounded, size: 28),
            onPressed: _refresh,
          ),
          const SizedBox(width: 4),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddPost,
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          'Buat Pengumuman',
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        color: AppColors.primary,
        child: FutureBuilder<List<Post>>(
          future: _postsFuture,
          builder: (context, snapshot) {
            // --- State: loading ---
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              );
            }

            // --- State: error ---
            if (snapshot.hasError) {
              final error = snapshot.error;
              final isConnection =
                  error is ApiException && error.isConnectionError;
              return _ScrollableMessage(
                icon: isConnection
                    ? Icons.wifi_off_rounded
                    : Icons.error_outline_rounded,
                title: isConnection ? 'Koneksi Terputus' : 'Terjadi Kesalahan',
                message: isConnection
                    ? 'Gagal memuat pengumuman.\nPeriksa koneksi internet Anda.'
                    : 'Gagal memuat pengumuman.\nSilakan coba beberapa saat lagi.',
                showRetry: true,
                onRetry: _refresh,
              );
            }

            final posts = snapshot.data ?? const <Post>[];

            // --- State: data kosong ---
            if (posts.isEmpty) {
              return _ScrollableMessage(
                icon: Icons.inbox_outlined,
                title: 'Belum Ada Pengumuman',
                message: 'Tarik ke bawah untuk memuat ulang\natau buat pengumuman baru.',
                showRetry: false,
                onRetry: _refresh,
              );
            }

            // --- State: data tersedia ---
            return ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
              itemCount: posts.length,
              itemBuilder: (context, index) {
                final post = posts[index];
                return _PostCard(post: post, onTap: () => _openDetail(post));
              },
            );
          },
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Kartu pengumuman
// -----------------------------------------------------------------------------
class _PostCard extends StatelessWidget {
  final Post post;
  final VoidCallback onTap;

  const _PostCard({required this.post, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Material(
        color: Colors.white,
        elevation: 2,
        shadowColor: Colors.black26,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 10, 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          _SourceChip(
                            label: post.sourceLabel,
                            isInstitution: post.isInstitution,
                          ),
                          const Spacer(),
                          Text(
                            post.publishedDateText,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        post.displayTitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 16.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textDark,
                          height: 1.25,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        post.previewBody,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13.5,
                          color: AppColors.textMuted,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.textMuted,
                  size: 28,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Chip kuning "ID: PEMKOT01" / "USER: DISDIK02".
class _SourceChip extends StatelessWidget {
  final String label;
  final bool isInstitution;

  const _SourceChip({required this.label, required this.isInstitution});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.chipYellow,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isInstitution ? Icons.account_balance : Icons.person,
            size: 15,
            color: AppColors.chipText,
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: AppColors.chipText,
            ),
          ),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Pesan error / kosong yang tetap bisa di-pull-to-refresh
// -----------------------------------------------------------------------------
class _ScrollableMessage extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final bool showRetry;
  final VoidCallback onRetry;

  const _ScrollableMessage({
    required this.icon,
    required this.title,
    required this.message,
    required this.showRetry,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height * 0.75;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        SizedBox(
          height: height,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 130,
                    height: 130,
                    decoration: const BoxDecoration(
                      color: Color(0xFFE6ECF7),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      icon,
                      size: 64,
                      color: showRetry
                          ? const Color(0xFFE5566D)
                          : AppColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 28),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 14.5,
                      color: AppColors.textMuted,
                      height: 1.4,
                    ),
                  ),
                  if (showRetry) ...[
                    const SizedBox(height: 28),
                    SizedBox(
                      width: 220,
                      height: 52,
                      child: ElevatedButton.icon(
                        onPressed: onRetry,
                        icon: const Icon(Icons.refresh_rounded),
                        label: const Text('Coba Lagi'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          elevation: 3,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                          textStyle: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
