import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../constants/app_config.dart';
import '../errors/api_exception.dart';

/// Klien HTTP tipis ke backend Eduvora. Tidak tahu apa pun soal fitur.
class ApiClient {
  ApiClient({http.Client? client, String? baseUrl})
    : _client = client ?? http.Client(),
      _baseUrl = baseUrl ?? AppConfig.apiBaseUrl;

  static const _timeout = Duration(seconds: 15);

  final http.Client _client;
  final String _baseUrl;

  Future<Map<String, dynamic>> get(String path, {String? token}) =>
      _send('GET', path, token: token);

  Future<Map<String, dynamic>> post(
    String path, {
    Map<String, dynamic>? body,
    String? token,
  }) => _send('POST', path, body: body, token: token);

  Future<Map<String, dynamic>> patch(
    String path, {
    required Map<String, dynamic> body,
    String? token,
  }) => _send('PATCH', path, body: body, token: token);

  Future<Map<String, dynamic>> delete(String path, {String? token}) =>
      _send('DELETE', path, token: token);

  /// Mengunggah beberapa file menggunakan multipart/form-data.
  /// Backend menerima setiap file melalui field bernama `files`.
  Future<Map<String, dynamic>> postFiles(
    String path, {
    required List<({String name, Uint8List bytes})> files,
    String? token,
    String fieldName = 'files',
  }) async {
    final uri = Uri.parse('$_baseUrl$path');
    final request = http.MultipartRequest('POST', uri);

    request.headers.addAll({
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    });

    request.files.addAll(
      files.map(
        (file) => http.MultipartFile.fromBytes(
          fieldName,
          file.bytes,
          filename: file.name,
        ),
      ),
    );

    final http.Response response;

    try {
      final streamedResponse = await _client.send(request).timeout(_timeout);
      response = await http.Response.fromStream(streamedResponse);
    } on TimeoutException {
      throw const ApiException(
        code: 'NETWORK_ERROR',
        message: 'Server tidak merespons. Coba lagi sebentar lagi.',
      );
    } on http.ClientException {
      throw const ApiException(
        code: 'NETWORK_ERROR',
        message:
            'Tidak bisa terhubung ke server. Periksa koneksi dan coba lagi.',
      );
    }

    Map<String, dynamic> data = {};

    try {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is Map<String, dynamic>) {
        data = decoded;
      }
    } on FormatException {
      // Respons non-JSON ditangani melalui pesan umum.
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return data;
    }

    throw ApiException(
      code: data['code'] as String? ?? 'SERVER_ERROR',
      message: data['message'] as String? ?? 'File gagal diunggah.',
      statusCode: response.statusCode,
      fields: _parseFields(data['fields']),
    );
  }

  /// Mengambil file biner dari backend menggunakan autentikasi.
  Future<Uint8List> getBytes(String path, {String? token}) async {
    final uri = Uri.parse('$_baseUrl$path');

    final headers = <String, String>{
      'Accept': '*/*',
      if (token != null) 'Authorization': 'Bearer $token',
    };

    final http.Response response;

    try {
      response = await _client.get(uri, headers: headers).timeout(_timeout);
    } on TimeoutException {
      throw const ApiException(
        code: 'NETWORK_ERROR',
        message: 'Server tidak merespons. Coba lagi sebentar lagi.',
      );
    } on http.ClientException {
      throw const ApiException(
        code: 'NETWORK_ERROR',
        message:
            'Tidak bisa terhubung ke server. Periksa koneksi dan coba lagi.',
      );
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return Uint8List.fromList(response.bodyBytes);
    }

    Map<String, dynamic> data = {};

    try {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is Map<String, dynamic>) {
        data = decoded;
      }
    } on FormatException {
      // Respons non-JSON ditangani menggunakan pesan umum.
    }

    throw ApiException(
      code: data['code'] as String? ?? 'SERVER_ERROR',
      message: data['message'] as String? ?? 'File gagal diunduh.',
      statusCode: response.statusCode,
      fields: _parseFields(data['fields']),
    );
  }

  Future<Map<String, dynamic>> _send(
    String method,
    String path, {
    Map<String, dynamic>? body,
    String? token,
  }) async {
    final uri = Uri.parse('$_baseUrl$path');
    final headers = <String, String>{
      'Accept': 'application/json',
      if (body != null) 'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };

    final http.Response response;
    try {
      late final Future<http.Response> request;

      switch (method) {
        case 'GET':
          request = _client.get(uri, headers: headers);
        case 'POST':
          request = _client.post(
            uri,
            headers: headers,
            body: jsonEncode(body ?? {}),
          );
        case 'PATCH':
          request = _client.patch(
            uri,
            headers: headers,
            body: jsonEncode(body ?? {}),
          );
        case 'DELETE':
          request = _client.delete(uri, headers: headers);
        default:
          throw ArgumentError.value(
            method,
            'method',
            'Metode HTTP tidak didukung.',
          );
      }

      response = await request.timeout(_timeout);
    } on TimeoutException {
      throw const ApiException(
        code: 'NETWORK_ERROR',
        message: 'Server tidak merespons. Coba lagi sebentar lagi.',
      );
    } on http.ClientException {
      throw const ApiException(
        code: 'NETWORK_ERROR',
        message:
            'Tidak bisa terhubung ke server. Periksa koneksi dan coba lagi.',
      );
    }

    Map<String, dynamic> data = {};
    try {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is Map<String, dynamic>) data = decoded;
    } on FormatException {
      // Badan kosong atau bukan JSON: ditangani lewat status di bawah.
    }

    if (response.statusCode >= 200 && response.statusCode < 300) return data;

    throw ApiException(
      code: data['code'] as String? ?? 'SERVER_ERROR',
      message: data['message'] as String? ?? 'Terjadi kesalahan pada server.',
      statusCode: response.statusCode,
      fields: _parseFields(data['fields']),
    );
  }

  static Map<String, String> _parseFields(Object? raw) {
    if (raw is! Map) return const {};
    return raw.map((k, v) => MapEntry(k.toString(), v.toString()));
  }
}
