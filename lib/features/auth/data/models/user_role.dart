enum UserRole {
  student(apiValue: 'siswa', label: 'Siswa', description: 'Belajar dan berlatih'),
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
}