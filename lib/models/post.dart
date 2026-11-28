/// Model pengumuman (Post) dari JSONPlaceholder.
class Post {
  final int id;
  final int userId;
  final String title;
  final String body;

  const Post({
    required this.id,
    required this.userId,
    required this.title,
    required this.body,
  });

  factory Post.fromJson(Map<String, dynamic> json) {
    return Post(
      id: json['id'] as int,
      userId: json['userId'] as int,
      title: json['title'] as String,
      body: json['body'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'userId': userId, 'title': title, 'body': body};
  }

  // ---------------------------------------------------------------------------
  // Helper tampilan (API tidak menyediakan tanggal & kode instansi, sehingga
  // nilainya diturunkan secara konsisten dari id / userId agar sesuai desain).
  // ---------------------------------------------------------------------------

  String get _code => userId.toString().padLeft(2, '0');

  /// Pengguna ganjil -> instansi (ikon gedung), genap -> user (ikon orang).
  bool get isInstitution => userId.isOdd;

  /// Label chip kuning, contoh: "ID: PEMKOT01" atau "USER: DISDIK02".
  String get sourceLabel =>
      isInstitution ? 'ID: PEMKOT$_code' : 'USER: DISDIK$_code';

  /// Label pembuat di halaman detail, contoh: "User: DISDIK02".
  String get authorLabel => 'User: DISDIK$_code';

  /// Judul dengan huruf pertama kapital (data API berupa huruf kecil).
  String get displayTitle => _capitalize(title);

  /// Isi dengan huruf pertama kapital dan tanpa baris baru (untuk cuplikan).
  String get displayBody => _capitalize(body);

  String get previewBody => displayBody.replaceAll('\n', ' ');

  /// Tanggal terbit (simulasi) dan versi terformat.
  DateTime get publishedDate => simulatedPostDate(id);
  String get publishedDateText => formatDate(publishedDate);
}

/// Model komentar dari `GET /posts/{id}/comments`.
class Comment {
  final int postId;
  final int id;
  final String name;
  final String email;
  final String body;

  const Comment({
    required this.postId,
    required this.id,
    required this.name,
    required this.email,
    required this.body,
  });

  factory Comment.fromJson(Map<String, dynamic> json) {
    return Comment(
      postId: json['postId'] as int,
      id: json['id'] as int,
      name: json['name'] as String,
      email: json['email'] as String,
      body: json['body'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'postId': postId,
      'id': id,
      'name': name,
      'email': email,
      'body': body,
    };
  }

  /// Inisial 2 huruf untuk avatar, contoh: "Andi Pratama" -> "AP".
  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }

  String get displayBody => _capitalize(body).replaceAll('\n', ' ');

  /// Tanggal komentar (simulasi): sama atau 1-2 hari setelah tanggal post.
  String get dateText {
    final date = simulatedPostDate(postId).add(Duration(days: (id - 1) % 3));
    return formatDate(date);
  }
}

// -----------------------------------------------------------------------------
// Fungsi pendukung
// -----------------------------------------------------------------------------

const List<String> _monthsId = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'Mei',
  'Jun',
  'Jul',
  'Agu',
  'Sep',
  'Okt',
  'Nov',
  'Des',
];

/// Tanggal simulasi: post terbaru 12 Apr 2025, lalu mundur per id.
DateTime simulatedPostDate(int id) {
  final base = DateTime(2025, 4, 12);
  return base.subtract(Duration(days: (id - 1) % 30));
}

/// Format "12 Apr 2025".
String formatDate(DateTime date) {
  return '${date.day} ${_monthsId[date.month - 1]} ${date.year}';
}

String _capitalize(String text) {
  final trimmed = text.trim();
  if (trimmed.isEmpty) return trimmed;
  return trimmed[0].toUpperCase() + trimmed.substring(1);
}
