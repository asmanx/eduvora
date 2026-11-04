class Validators {
  Validators._();

  static String? required(String? v, {String field = 'Kolom ini'}) {
    if (v == null || v.trim().isEmpty) return '$field wajib diisi.';
    return null;
  }

  /// Nama tampilan: bebas (boleh spasi/huruf besar), tidak harus unik.
  static String? displayName(String? v) {
    final r = required(v, field: 'Nama pengguna');
    if (r != null) return r;
    final length = v!.trim().length;
    if (length < 2 || length > 50) {
      return 'Nama pengguna harus 2-50 karakter.';
    }
    return null;
  }

  /// Sama dengan aturan backend: 3-30 karakter, diawali huruf, hanya huruf,
  /// angka, dan underscore, tidak diakhiri underscore.
  static String? username(String? v) {
    final r = required(v, field: 'Username');
    if (r != null) return r;
    final ok = RegExp(r'^[a-zA-Z][a-zA-Z0-9_]{1,28}[a-zA-Z0-9]$')
        .hasMatch(v!.trim());
    return ok
        ? null
        : 'Username 3-30 karakter, diawali huruf, hanya huruf, angka, dan '
              'underscore, dan tidak diakhiri underscore.';
  }

  static String? password(String? v) {
    final r = required(v, field: 'Password');
    if (r != null) return r;
    return v!.length < 8 ? 'Password minimal 8 karakter.' : null;
  }

  static String? confirmPassword(String? v, String original) {
    final r = required(v, field: 'Konfirmasi password');
    if (r != null) return r;
    return v != original ? 'Password tidak cocok.' : null;
  }
}
