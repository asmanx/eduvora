enum UserRole {
  student(
    apiValue: 'siswa',
    label: 'Siswa',
    description: 'Belajar dan berlatih',
  ),
  teacher(apiValue: 'guru', label: 'Guru', description: 'Kelola kelas');

  const UserRole({
    required this.apiValue,
    required this.label,
    required this.description,
  });

  /// Nilai yang dikirim ke backend.
  final String apiValue;
  final String label;
  final String description;

  /// Membaca peran dari respons backend. Nilai tak dikenal = FormatException.
  static UserRole fromApi(String value) {
    for (final role in UserRole.values) {
      if (role.apiValue == value) return role;
    }
    throw FormatException('Peran tidak dikenal: $value');
  }
}
