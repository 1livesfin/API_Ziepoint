import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/siswa.dart';
import '../models/jenis_catatan.dart';

class ApiService {
  // ⚠️ SESUAIKAN DEVICE
  // Web       : http://localhost:3000
  // Emulator  : http://10.0.2.2:3000
  // HP Fisik  : http://192.168.x.x:3000

  static const String baseUrl = 'http://localhost:3000';

  // =========================
  // 🔹 SISWA
  // =========================

  static Future<List<Siswa>> getSiswa() async {
    final res = await http.get(Uri.parse('$baseUrl/siswa'));

    if (res.statusCode == 200) {
      final List data = jsonDecode(res.body);
      return data.map((e) => Siswa.fromJson(e)).toList();
    } else {
      throw Exception('Gagal memuat data siswa');
    }
  }

  static Future<void> addSiswa(Siswa siswa) async {
    final res = await http.post(
      Uri.parse('$baseUrl/siswa'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(siswa.toJson()),
    );

    if (res.statusCode != 200 && res.statusCode != 201) {
      throw Exception('Gagal menambahkan data siswa');
    }
  }

  static Future<void> updateSiswa(int id, Siswa siswa) async {
    final res = await http.put(
      Uri.parse('$baseUrl/siswa/$id'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(siswa.toJson()),
    );

    if (res.statusCode != 200) {
      throw Exception('Gagal memperbarui data siswa');
    }
  }

  static Future<void> deleteSiswa(int id) async {
    final res = await http.delete(
      Uri.parse('$baseUrl/siswa/$id'),
    );

    if (res.statusCode != 200) {
      throw Exception('Gagal menghapus data siswa');
    }
  }

  // =========================
  // 🔹 JENIS CATATAN
  // =========================

  static Future<List<JenisCatatan>> getJenisCatatan(String tipe) async {
    final res = await http.get(
      Uri.parse('$baseUrl/jenis_catatan/$tipe'),
    );

    if (res.statusCode == 200) {
      final List data = jsonDecode(res.body);
      return data.map((e) => JenisCatatan.fromJson(e)).toList();
    } else {
      throw Exception('Gagal memuat jenis catatan');
    }
  }
}