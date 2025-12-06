import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/komputer.dart';

class ApiService {
  // GANTI dengan URL API CodeIgniter 4 Anda
  // Jika menggunakan emulator Android: http://10.0.2.2:8080
  // Jika menggunakan device fisik: http://192.168.x.x:8080
  // Jika menggunakan localhost web: http://localhost:8080
  static const String baseUrl = 'http://10.0.2.2:8080';

  // ==================== AUTH ====================
  
  // Fungsi Login
  // Method: POST
  // Endpoint: /api/login
  // Parameter: username, password
  // Response: {status: 'success', message: '...', token: '...', user: {...}}
  static Future<Map<String, dynamic>> login(String username, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'username': username,
          'password': password,
        }),
      );

      final data = jsonDecode(response.body);
      
      // Simpan token jika login berhasil
      if (data['status'] == 'success') {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('token', data['token']);
        await prefs.setString('username', data['user']['username']);
        await prefs.setInt('user_id', data['user']['id']);
      }
      
      return data;
    } catch (e) {
      return {
        'status': 'error',
        'message': 'Gagal terhubung ke server: $e'
      };
    }
  }

  // Fungsi Register
  // Method: POST
  // Endpoint: /api/register
  // Parameter: username, password, nama_lengkap
  // Response: {status: 'success', message: '...'}
  static Future<Map<String, dynamic>> register(
    String username,
    String password,
    String namaLengkap,
  ) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'username': username,
          'password': password,
          'nama_lengkap': namaLengkap,
        }),
      );

      return jsonDecode(response.body);
    } catch (e) {
      return {
        'status': 'error',
        'message': 'Gagal terhubung ke server: $e'
      };
    }
  }

  // Fungsi Logout
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  // ==================== CRUD KOMPUTER ====================

  // Fungsi untuk mendapatkan token dari SharedPreferences
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  // CREATE - Tambah Data Komputer
  // Method: POST
  // Endpoint: /api/inventaris
  // Parameter: nama, harga, jumlah, tanggal_masuk
  // Header: Authorization: Bearer {token}
  // Response: {status: 'success', message: '...'}
  static Future<Map<String, dynamic>> createKomputer(Komputer komputer) async {
    try {
      final token = await getToken();
      
      final response = await http.post(
        Uri.parse('$baseUrl/api/inventaris'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'nama': komputer.nama,
          'harga': komputer.harga,
          'jumlah': komputer.jumlah,
          'tanggal_masuk': komputer.tanggalMasuk,
        }),
      );

      return jsonDecode(response.body);
    } catch (e) {
      return {
        'status': 'error',
        'message': 'Gagal terhubung ke server: $e'
      };
    }
  }

  // READ - Ambil Semua Data Komputer
  // Method: GET
  // Endpoint: /api/inventaris
  // Header: Authorization: Bearer {token}
  // Response: {status: 'success', data: [{...}, {...}]}
  static Future<List<Komputer>> getKomputer() async {
    try {
      final token = await getToken();
      
      final response = await http.get(
        Uri.parse('$baseUrl/api/inventaris'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      final data = jsonDecode(response.body);
      
      if (data['status'] == 'success') {
        List<Komputer> komputers = [];
        for (var item in data['data']) {
          komputers.add(Komputer.fromJson(item));
        }
        return komputers;
      }
      
      return [];
    } catch (e) {
      print('Error getting komputer: $e');
      return [];
    }
  }

  // UPDATE - Edit Data Komputer
  // Method: PUT
  // Endpoint: /api/inventaris/{id}
  // Parameter: id, nama, harga, jumlah, tanggal_masuk
  // Header: Authorization: Bearer {token}
  // Response: {status: 'success', message: '...'}
  static Future<Map<String, dynamic>> updateKomputer(int id, Komputer komputer) async {
    try {
      final token = await getToken();
      
      final response = await http.put(
        Uri.parse('$baseUrl/api/inventaris/${komputer.id}'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'nama': komputer.nama,
          'harga': komputer.harga,
          'jumlah': komputer.jumlah,
          'tanggal_masuk': komputer.tanggalMasuk,
        }),
      );

      return jsonDecode(response.body);
    } catch (e) {
      return {
        'status': 'error',
        'message': 'Gagal terhubung ke server: $e'
      };
    }
  }

  // DELETE - Hapus Data Komputer
  // Method: DELETE
  // Endpoint: /api/inventaris/{id}
  // Parameter: id
  // Header: Authorization: Bearer {token}
  // Response: {status: 'success', message: '...'}
  static Future<Map<String, dynamic>> deleteKomputer(int id) async {
    try {
      final token = await getToken();
      
      final response = await http.delete(
        Uri.parse('$baseUrl/api/inventaris/$id'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      return jsonDecode(response.body);
    } catch (e) {
      return {
        'status': 'error',
        'message': 'Gagal terhubung ke server: $e'
      };
    }
  }
}
