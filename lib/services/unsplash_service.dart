import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/photo.dart';

class UnsplashService {
  // Daftarkan di https://unsplash.com/developers untuk dapat API key gratis
  // Ganti YOUR_ACCESS_KEY dengan API key kamu
  static const String _accessKey = 'AFA20d0Qi7tbsr2pn5pzW7iJyHppOZ0jPUAtfHDYp1M';
  static const String _baseUrl = 'https://api.unsplash.com';

  static Future<List<Photo>> getPhotos({
    int page = 1,
    int perPage = 20,
    String orderBy = 'latest',
  }) async {
    final uri = Uri.parse(
      '$_baseUrl/photos?page=$page&per_page=$perPage&order_by=$orderBy',
    );

    final response = await http.get(uri, headers: {
      'Authorization': 'Client-ID $_accessKey',
      'Accept-Version': 'v1',
    });

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Photo.fromJson(json)).toList();
    } else {
      throw Exception('Gagal memuat foto: ${response.statusCode}');
    }
  }

  static Future<List<Photo>> searchPhotos({
    required String query,
    int page = 1,
    int perPage = 20,
  }) async {
    final uri = Uri.parse(
      '$_baseUrl/search/photos?query=$query&page=$page&per_page=$perPage',
    );

    final response = await http.get(uri, headers: {
      'Authorization': 'Client-ID $_accessKey',
      'Accept-Version': 'v1',
    });

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);
      final List<dynamic> results = data['results'] ?? [];
      return results.map((json) => Photo.fromJson(json)).toList();
    } else {
      throw Exception('Gagal mencari foto: ${response.statusCode}');
    }
  }

  static Future<Photo> getPhotoDetail(String id) async {
    final uri = Uri.parse('$_baseUrl/photos/$id');

    final response = await http.get(uri, headers: {
      'Authorization': 'Client-ID $_accessKey',
      'Accept-Version': 'v1',
    });

    if (response.statusCode == 200) {
      return Photo.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Gagal memuat detail foto: ${response.statusCode}');
    }
  }

  // Cek apakah API key sudah dikonfigurasi
  static bool get isConfigured => _accessKey != 'YOUR_ACCESS_KEY';
}
