import 'dart:async';
import 'dart:convert';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../config.dart';
import '../models/api_models.dart';
import '../models/student.dart';

class ApiException implements Exception {
  final String message;
  final int? status;
  ApiException(this.message, [this.status]);

  @override
  String toString() => message;
}

/// Semua komunikasi ke backend Laravel ada di sini.
class ApiService {
  static const _tokenKey = 'auth_token';
  static String? _token;

  /// Dipanggil saat server menjawab 401 (token tidak berlaku lagi).
  static VoidCallback? onSessionExpired;

  static bool get hasToken => _token != null && _token!.isNotEmpty;

  // ---------- token ----------
  static Future<void> loadToken() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString(_tokenKey);
  }

  static Future<void> _setToken(String? token) async {
    _token = token;
    final prefs = await SharedPreferences.getInstance();
    if (token == null) {
      await prefs.remove(_tokenKey);
    } else {
      await prefs.setString(_tokenKey, token);
    }
  }

  // ---------- util ----------
  static Uri _uri(String path, [Map<String, String>? query]) =>
      Uri.parse('$apiBaseUrl/api$path').replace(queryParameters: query);

  static Map<String, String> _headers() => {
        'Accept': 'application/json',
        if (hasToken) 'Authorization': 'Bearer $_token',
      };

  static Future<http.Response> _run(
    Future<http.Response> Function() call, {
    int timeoutSeconds = 20,
  }) async {
    try {
      return await call().timeout(Duration(seconds: timeoutSeconds));
    } on TimeoutException {
      throw ApiException('Server tidak merespons. Periksa koneksi dan alamat server.');
    } catch (_) {
      throw ApiException('Tidak dapat terhubung ke server ($apiBaseUrl).');
    }
  }

  static dynamic _decode(http.Response res) {
    if (res.body.isEmpty) return null;
    try {
      return jsonDecode(res.body);
    } catch (_) {
      return null;
    }
  }

  static String _pesan(dynamic body, String fallback) {
    if (body is Map) {
      if (body['pesan'] is String) return body['pesan'] as String;
      if (body['message'] is String) return body['message'] as String;
    }
    return fallback;
  }

  static Future<Never> _sesiBerakhir() async {
    await _setToken(null);
    onSessionExpired?.call();
    throw ApiException('Sesi berakhir. Silakan login lagi.', 401);
  }

  static Future<dynamic> _handle(http.Response res, {bool auth = true}) async {
    final body = _decode(res);
    if (res.statusCode >= 200 && res.statusCode < 300) return body;
    if (res.statusCode == 401 && auth) await _sesiBerakhir();
    throw ApiException(
      _pesan(body, 'Terjadi kesalahan (${res.statusCode}).'),
      res.statusCode,
    );
  }

  static Future<dynamic> _get(String path, [Map<String, String>? query]) async {
    final res = await _run(() => http.get(_uri(path, query), headers: _headers()));
    return _handle(res);
  }

  // ---------- endpoint ----------
  static Future<Student> login(String username, String password) async {
    final res = await _run(
      () => http.post(
        _uri('/login'),
        headers: {'Accept': 'application/json', 'Content-Type': 'application/json'},
        body: jsonEncode({'username': username, 'password': password}),
      ),
    );
    final body = await _handle(res, auth: false) as Map<String, dynamic>;
    await _setToken(body['token'] as String);
    return Student.fromJson(body['user'] as Map<String, dynamic>);
  }

  static Future<void> logout() async {
    try {
      await _run(() => http.post(_uri('/logout'), headers: _headers()));
    } catch (_) {
      // abaikan: token lokal tetap dihapus
    }
    await _setToken(null);
  }

  static Future<Student> me() async =>
      Student.fromJson(await _get('/me') as Map<String, dynamic>);

  static Future<SesiAktif> sesiAktif() async =>
      SesiAktif.fromJson(await _get('/presensi/aktif') as Map<String, dynamic>);

  static Future<Rekap> rekap() async =>
      Rekap.fromJson(await _get('/rekap') as Map<String, dynamic>);

  static Future<List<Pengumuman>> pengumuman() async {
    final data = await _get('/pengumuman') as List<dynamic>;
    return data.map((e) => Pengumuman.fromJson(e as Map<String, dynamic>)).toList();
  }

  /// Kirim foto wajah untuk presensi.
  /// [simulasiGagal] hanya berpengaruh saat backend memakai mode 'stub'.
  static Future<PresensiResult> kirimPresensi({
    required int sesiId,
    required XFile foto,
    bool simulasiGagal = false,
  }) async {
    final req = http.MultipartRequest('POST', _uri('/presensi'))
      ..headers.addAll(_headers())
      ..fields['sesi_presensi_id'] = '$sesiId'
      ..files.add(await http.MultipartFile.fromPath('foto', foto.path));
    if (simulasiGagal) req.fields['simulasi_gagal'] = '1';

    final res = await _run(
      () async => http.Response.fromStream(await req.send()),
      timeoutSeconds: 40,
    );
    final body = _decode(res);

    if (res.statusCode == 201 && body is Map<String, dynamic>) {
      return PresensiResult.berhasil(body);
    }
    if (res.statusCode == 401) await _sesiBerakhir();

    if ([403, 409, 422].contains(res.statusCode)) {
      final penyebab = (body is Map && body['penyebab'] is List)
          ? (body['penyebab'] as List).map((e) => '$e').toList()
          : <String>[];
      return PresensiResult.gagal(
        _pesan(body, 'Presensi gagal. Silakan coba lagi.'),
        penyebab: penyebab,
      );
    }

    throw ApiException(
      _pesan(body, 'Terjadi kesalahan (${res.statusCode}).'),
      res.statusCode,
    );
  }

  static String _tgl(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  /// Jadwal pelajaran pada [tanggal].
  static Future<JadwalHari> jadwal(DateTime tanggal) async => JadwalHari.fromJson(
        await _get('/jadwal', {'tanggal': _tgl(tanggal)}) as Map<String, dynamic>,
      );

  /// Kalender pertemuan satu bulan (gunakan tanggal 1 pada bulan itu).
  static Future<KalenderBulan> kalender(DateTime bulan) async {
    final b = '${bulan.year.toString().padLeft(4, '0')}-${bulan.month.toString().padLeft(2, '0')}';
    return KalenderBulan.fromJson(
      await _get('/kalender', {'bulan': b}) as Map<String, dynamic>,
    );
  }
}
