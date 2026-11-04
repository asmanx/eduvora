import 'dart:async';
import 'dart:convert';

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
      final request = method == 'GET'
          ? _client.get(uri, headers: headers)
          : _client.post(uri, headers: headers, body: jsonEncode(body ?? {}));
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
