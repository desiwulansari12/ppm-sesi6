import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/post.dart';

/// Exception khusus dengan pesan yang ramah pengguna.
class ApiException implements Exception {
  final String message;
  final int? statusCode;

  /// true jika penyebabnya masalah koneksi (offline / timeout).
  final bool isConnectionError;

  const ApiException(
    this.message, {
    this.statusCode,
    this.isConnectionError = false,
  });

  @override
  String toString() => message;
}

/// Semua request HTTP ke JSONPlaceholder.
///
/// Urutan logika setiap method:
///   1. Buat alamat URI
///   2. Kirim request HTTP
///   3. Cek status code
///   4. Ubah JSON menjadi objek Dart (atau lempar Exception yang jelas)
class PostService {
  static const String baseUrl = 'https://jsonplaceholder.typicode.com';
  static const Duration _timeout = Duration(seconds: 15);

  final http.Client _client;

  PostService({http.Client? client}) : _client = client ?? http.Client();

  // ---------------------------------------------------------------------------
  // GET /posts
  // ---------------------------------------------------------------------------
  Future<List<Post>> getPosts() async {
    // (1) Buat URI
    final uri = Uri.parse('$baseUrl/posts');

    // (2) Kirim request
    final response = await _send(
      () => _client.get(uri, headers: {'Accept': 'application/json'}),
    );

    // (3) Cek status code
    _ensureStatus(response, const [200], 'Gagal memuat pengumuman.');

    // (4) JSON -> objek Dart
    return _parse(response.body, 'Format data pengumuman tidak valid.', (data) {
      final list = data as List<dynamic>;
      return list
          .map((item) => Post.fromJson(item as Map<String, dynamic>))
          .toList();
    });
  }

  // ---------------------------------------------------------------------------
  // GET /posts/{id}/comments
  // ---------------------------------------------------------------------------
  Future<List<Comment>> getComments(int postId) async {
    // (1) Buat URI
    final uri = Uri.parse('$baseUrl/posts/$postId/comments');

    // (2) Kirim request
    final response = await _send(
      () => _client.get(uri, headers: {'Accept': 'application/json'}),
    );

    // (3) Cek status code
    _ensureStatus(response, const [200], 'Gagal memuat komentar.');

    // (4) JSON -> objek Dart
    return _parse(response.body, 'Format data komentar tidak valid.', (data) {
      final list = data as List<dynamic>;
      return list
          .map((item) => Comment.fromJson(item as Map<String, dynamic>))
          .toList();
    });
  }

  // ---------------------------------------------------------------------------
  // POST /posts
  // ---------------------------------------------------------------------------
  Future<Post> createPost(Post post) async {
    // (1) Buat URI
    final uri = Uri.parse('$baseUrl/posts');

    // (2) Kirim request (body di-encode dengan jsonEncode)
    final response = await _send(
      () => _client.post(
        uri,
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
          'Accept': 'application/json',
        },
        body: jsonEncode(post.toJson()),
      ),
    );

    // (3) Cek status code (201 Created)
    _ensureStatus(response, const [200, 201], 'Gagal mengirim pengumuman.');

    // (4) JSON -> objek Dart
    return _parse(response.body, 'Respons server tidak valid.', (data) {
      return Post.fromJson(data as Map<String, dynamic>);
    });
  }

  // ---------------------------------------------------------------------------
  // Helper privat
  // ---------------------------------------------------------------------------

  /// Menjalankan request dan mengubah error jaringan menjadi [ApiException].
  Future<http.Response> _send(Future<http.Response> Function() request) async {
    try {
      return await request().timeout(_timeout);
    } on SocketException {
      throw const ApiException(
        'Koneksi terputus. Periksa koneksi internet Anda.',
        isConnectionError: true,
      );
    } on TimeoutException {
      throw const ApiException(
        'Koneksi terlalu lama. Periksa koneksi internet Anda.',
        isConnectionError: true,
      );
    } on http.ClientException {
      throw const ApiException(
        'Koneksi terputus. Periksa koneksi internet Anda.',
        isConnectionError: true,
      );
    }
  }

  /// Memastikan status code sesuai harapan, jika tidak lempar Exception.
  void _ensureStatus(
    http.Response response,
    List<int> expected,
    String failureMessage,
  ) {
    if (!expected.contains(response.statusCode)) {
      throw ApiException(
        '$failureMessage (kode ${response.statusCode})',
        statusCode: response.statusCode,
      );
    }
  }

  /// Decode JSON + konversi ke objek Dart dengan penanganan error format.
  T _parse<T>(String body, String errorMessage, T Function(dynamic) convert) {
    try {
      return convert(jsonDecode(body));
    } on FormatException {
      throw ApiException(errorMessage);
    } on TypeError {
      throw ApiException(errorMessage);
    }
  }

  void dispose() => _client.close();
}
