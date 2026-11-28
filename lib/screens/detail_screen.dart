import 'package:flutter/material.dart';

import '../main.dart' show AppColors;
import '../models/post.dart';
import '../services/post_service.dart';

class DetailScreen extends StatefulWidget {
  final Post post;

  const DetailScreen({super.key, required this.post});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  final PostService _postService = PostService();
  late Future<List<Comment>> _commentsFuture;

  @override
  void initState() {
    super.initState();
    // Future dipanggil di initState(), BUKAN di build().
    _commentsFuture = _postService.getComments(widget.post.id);
  }

  void _reloadComments() {
    setState(() {
      _commentsFuture = _postService.getComments(widget.post.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    final post = widget.post;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Nusainfo'),
        actions: [
          IconButton(icon: const Icon(Icons.more_vert), onPressed: () {}),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Chip ID + tanggal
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
                    fontSize: 12.5,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Judul
            Text(
              post.displayTitle,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: AppColors.textDark,
                height: 1.25,
              ),
            ),
            const SizedBox(height: 16),

            // Penulis
            Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: const BoxDecoration(
                    color: AppColors.chipYellow,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.person,
                    color: AppColors.chipText,
                    size: 26,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        post.authorLabel,
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'dipublikasikan pada ${post.publishedDateText}',
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),

            // Isi lengkap
            Text(
              post.displayBody,
              style: const TextStyle(
                fontSize: 15,
                color: Color(0xFF3D4A66),
                height: 1.55,
              ),
            ),
            const SizedBox(height: 22),
            const Divider(height: 1, color: Color(0xFFD5DCEA)),
            const SizedBox(height: 18),

            // Komentar
            FutureBuilder<List<Comment>>(
              future: _commentsFuture,
              builder: (context, snapshot) {
                // --- loading ---
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      _CommentHeader(title: 'Komentar'),
                      SizedBox(height: 32),
                      Center(
                        child: CircularProgressIndicator(
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  );
                }

                // --- error ---
                if (snapshot.hasError) {
                  final error = snapshot.error;
                  final message =
                      error is ApiException && error.isConnectionError
                      ? 'Gagal memuat komentar. Periksa koneksi internet Anda.'
                      : 'Gagal memuat komentar. Silakan coba lagi.';
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _CommentHeader(title: 'Komentar'),
                      const SizedBox(height: 16),
                      Text(
                        message,
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: _reloadComments,
                        icon: const Icon(Icons.refresh_rounded),
                        label: const Text('Coba Lagi'),
                      ),
                    ],
                  );
                }

                final comments = snapshot.data ?? const <Comment>[];

                // --- kosong ---
                if (comments.isEmpty) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      _CommentHeader(title: 'Komentar (0)'),
                      SizedBox(height: 16),
                      Text(
                        'Belum ada komentar.',
                        style: TextStyle(color: AppColors.textMuted),
                      ),
                    ],
                  );
                }

                // --- data ---
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _CommentHeader(title: 'Komentar (${comments.length})'),
                    const SizedBox(height: 12),
                    for (int i = 0; i < comments.length; i++)
                      _CommentCard(comment: comments[i], index: i),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _CommentHeader extends StatelessWidget {
  final String title;

  const _CommentHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w800,
        color: AppColors.textDark,
      ),
    );
  }
}

class _CommentCard extends StatelessWidget {
  final Comment comment;
  final int index;

  const _CommentCard({required this.comment, required this.index});

  @override
  Widget build(BuildContext context) {
    // Avatar bergantian biru muda / kuning seperti pada desain.
    final isBlue = index.isEven;
    final avatarBg = isBlue ? const Color(0xFFCFDDF5) : AppColors.chipYellow;
    final avatarFg = isBlue ? AppColors.primary : AppColors.chipText;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: avatarBg, shape: BoxShape.circle),
            child: Text(
              comment.initials,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 15,
                color: avatarFg,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        comment.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textDark,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      comment.dateText,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  comment.email,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: AppColors.textMuted,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  comment.displayBody,
                  style: const TextStyle(
                    fontSize: 13.5,
                    color: Color(0xFF2E3A59),
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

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
