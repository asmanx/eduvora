import '../models/assessment_item.dart';

class AssessmentDemoRepository {
  AssessmentDemoRepository._();

  static final List<AssessmentItem> _items = [
    AssessmentItem(
      id: 'quiz-001',
      title: 'Evaluasi Basis Data',
      description: 'Materi ERD, normalisasi, dan SQL dasar.',
      questionCount: 4,
      durationMinutes: 45,
      participantCount: 32,
      submissionCount: 24,
      status: AssessmentStatus.published,
      createdAt: DateTime(2026, 11, 5),
      dueDate: DateTime(2026, 11, 15),
      instruction:
          'Pilih jawaban yang paling tepat. Jawablah soal esai dengan jelas.',
      questions: [
        AssessmentQuestion(
          id: 'db-q1',
          prompt: 'Apa fungsi utama primary key dalam sebuah tabel database?',
          type: AssessmentQuestionType.multipleChoice,
          options: [
            AssessmentOption(id: 'a', text: 'Menghubungkan semua tabel'),
            AssessmentOption(
              id: 'b',
              text: 'Mengidentifikasi setiap record secara unik',
            ),
            AssessmentOption(
              id: 'c',
              text: 'Menghapus data duplikat secara otomatis',
            ),
            AssessmentOption(
              id: 'd',
              text: 'Menyimpan seluruh data dalam satu kolom',
            ),
          ],
          correctOptionIndex: 1,
          points: 10,
        ),
        AssessmentQuestion(
          id: 'db-q2',
          prompt: 'Apa tujuan normalisasi database?',
          type: AssessmentQuestionType.multipleChoice,
          options: [
            AssessmentOption(id: 'a', text: 'Memperbesar ukuran database'),
            AssessmentOption(
              id: 'b',
              text: 'Menghilangkan seluruh relasi tabel',
            ),
            AssessmentOption(
              id: 'c',
              text: 'Mengurangi redundansi dan anomali data',
            ),
            AssessmentOption(
              id: 'd',
              text: 'Mengubah semua kolom menjadi primary key',
            ),
          ],
          correctOptionIndex: 2,
          points: 10,
        ),
        AssessmentQuestion(
          id: 'db-q3',
          prompt: 'Perintah SQL untuk mengambil data dari tabel adalah?',
          type: AssessmentQuestionType.multipleChoice,
          options: [
            AssessmentOption(id: 'a', text: 'SELECT'),
            AssessmentOption(id: 'b', text: 'UPDATE'),
            AssessmentOption(id: 'c', text: 'DELETE'),
            AssessmentOption(id: 'd', text: 'INSERT'),
          ],
          correctOptionIndex: 0,
          points: 10,
        ),
        AssessmentQuestion(
          id: 'db-q4',
          prompt: 'Jelaskan perbedaan primary key dan foreign key beserta contohnya.',
          type: AssessmentQuestionType.essay,
          points: 20,
        ),
      ],
    ),
    AssessmentItem(
      id: 'quiz-002',
      title: 'Kuis Pemrograman Web',
      description: 'HTML, CSS, dan dasar JavaScript.',
      questionCount: 4,
      durationMinutes: 30,
      participantCount: 32,
      submissionCount: 32,
      status: AssessmentStatus.published,
      createdAt: DateTime(2026, 11, 2),
      dueDate: DateTime(2026, 11, 7),
      instruction:
          'Bacalah setiap pertanyaan dengan teliti sebelum memilih jawaban.',
      questions: [
        AssessmentQuestion(
          id: 'web-q1',
          prompt: 'Apa fungsi HTML dalam pengembangan web?',
          type: AssessmentQuestionType.multipleChoice,
          options: [
            AssessmentOption(id: 'a', text: 'Mengatur struktur halaman'),
            AssessmentOption(id: 'b', text: 'Mengatur koneksi database'),
            AssessmentOption(id: 'c', text: 'Mengelola server'),
            AssessmentOption(id: 'd', text: 'Mengatur sistem operasi'),
          ],
          correctOptionIndex: 0,
          points: 10,
        ),
        AssessmentQuestion(
          id: 'web-q2',
          prompt: 'Bahasa yang umum digunakan untuk mengatur tampilan halaman web adalah?',
          type: AssessmentQuestionType.multipleChoice,
          options: [
            AssessmentOption(id: 'a', text: 'SQL'),
            AssessmentOption(id: 'b', text: 'CSS'),
            AssessmentOption(id: 'c', text: 'Python'),
            AssessmentOption(id: 'd', text: 'PHP'),
          ],
          correctOptionIndex: 1,
          points: 10,
        ),
        AssessmentQuestion(
          id: 'web-q3',
          prompt: 'Manakah deklarasi variabel JavaScript yang benar?',
          type: AssessmentQuestionType.multipleChoice,
          options: [
            AssessmentOption(id: 'a', text: 'variable nama = "Andi";'),
            AssessmentOption(id: 'b', text: 'String nama = "Andi";'),
            AssessmentOption(id: 'c', text: 'let nama = "Andi";'),
            AssessmentOption(id: 'd', text: 'define nama = "Andi";'),
          ],
          correctOptionIndex: 2,
          points: 10,
        ),
        AssessmentQuestion(
          id: 'web-q4',
          prompt: 'Jelaskan hubungan HTML, CSS, dan JavaScript dalam membangun halaman web.',
          type: AssessmentQuestionType.essay,
          points: 20,
        ),
      ],
    ),
    AssessmentItem(
      id: 'assignment-001',
      title: 'Tugas Praktik Pemrograman Web',
      description:
          'Implementasi halaman web sederhana menggunakan HTML, CSS, dan JavaScript.',
      questionCount: 0,
      durationMinutes: 0,
      participantCount: 32,
      submissionCount: 0,
      status: AssessmentStatus.published,
      createdAt: DateTime(2026, 11, 10),
      dueDate: DateTime(2026, 11, 20),
      type: AssessmentType.assignment,
      instruction:
          'Buatlah sebuah halaman website sederhana dengan ketentuan berikut:\n\n'
          '1. Gunakan HTML untuk menyusun struktur halaman.\n'
          '2. Gunakan CSS untuk mempercantik tampilan.\n'
          '3. Tambahkan minimal satu interaksi menggunakan JavaScript.\n'
          '4. Pastikan halaman dapat ditampilkan dengan baik pada perangkat desktop dan mobile.\n\n'
          'Kumpulkan file source code dan screenshot hasil pengerjaan.',
      assignmentPoints: 100,
      attachments: [
        AssessmentAttachment(
          name: 'Panduan_Tugas_Web.pdf',
          extension: 'pdf',
          sizeBytes: 245760,
        ),
        AssessmentAttachment(
          name: 'Contoh_Layout.png',
          extension: 'png',
          sizeBytes: 184320,
        ),
      ],
    ),
    AssessmentItem(
      id: 'quiz-003',
      title: 'Latihan Sistem Informasi',
      description: 'Konsep dasar sistem informasi.',
      questionCount: 10,
      durationMinutes: 20,
      participantCount: 0,
      submissionCount: 0,
      status: AssessmentStatus.draft,
      createdAt: DateTime(2026, 11, 7),
      dueDate: null,
    ),
    AssessmentItem(
      id: 'quiz-004',
      title: 'Evaluasi Analisis Sistem',
      description: 'Analisis kebutuhan dan pemodelan sistem.',
      questionCount: 25,
      durationMinutes: 60,
      participantCount: 32,
      submissionCount: 28,
      status: AssessmentStatus.closed,
      createdAt: DateTime(2026, 10, 20),
      dueDate: DateTime(2026, 10, 30),
    ),
  ];

  static List<AssessmentItem> getAssessments(String classId) {
    final results = _items
        .where((item) => item.classId == null || item.classId == classId)
        .toList();

    return List.unmodifiable(results);
  }

  static AssessmentItem? getAssessmentById(String assessmentId) {
    for (final item in _items) {
      if (item.id == assessmentId) {
        return item;
      }
    }

    return null;
  }

  static void addAssessment(AssessmentItem assessment) {
    final exists = _items.any((item) => item.id == assessment.id);

    if (exists) {
      throw ArgumentError('ID Assessment sudah digunakan.');
    }

    _items.insert(0, assessment);
  }

  static bool updateAssessment(AssessmentItem assessment) {
    final index = _items.indexWhere((item) => item.id == assessment.id);

    if (index == -1) return false;

    _items[index] = assessment;
    return true;
  }

  static bool updateAssessmentStatus(
    String assessmentId,
    AssessmentStatus status,
  ) {
    final index = _items.indexWhere((item) => item.id == assessmentId);

    if (index == -1) return false;

    _items[index] = _items[index].copyWith(status: status);
    return true;
  }
}

