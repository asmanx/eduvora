/// Galat dari backend (code + message sesuai kontrak API) atau dari jaringan.
class ApiException implements Exception {
  const ApiException({
    required this.code,
    required this.message,
    this.statusCode,
    this.fields = const {},
  });

  final String code;
  final String message;
  final int? statusCode;

  /// Pesan per kolom untuk VALIDATION_ERROR, mis. {'username': '...'}.
  final Map<String, String> fields;

  bool get isInvalidToken => code == 'INVALID_TOKEN';
  bool get isNetworkError => code == 'NETWORK_ERROR';

  /// Layar yang menampilkan error.toString() langsung mendapat pesan bersih.
  @override
  String toString() => message;
}
