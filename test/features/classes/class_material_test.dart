import 'package:flutter_test/flutter_test.dart';
import 'package:eduvora/features/classes/data/models/class_material.dart';

void main() {
  group('ClassMaterial.fromJson', () {
    test('membaca materi tanpa lampiran', () {
      final material = ClassMaterial.fromJson({
        'id': 'material-001',
        'classId': 'class-001',
        'authorId': 'teacher-001',
        'title': 'Pengenalan Basis Data',
        'body': 'Materi pengantar basis data.',
        'createdAt': '2026-11-07T08:00:00.000Z',
        'attachments': [],
      });

      expect(material.id, 'material-001');
      expect(material.classId, 'class-001');
      expect(material.authorId, 'teacher-001');
      expect(material.title, 'Pengenalan Basis Data');
      expect(material.body, 'Materi pengantar basis data.');
      expect(material.attachments, isEmpty);
    });

    test('membaca lampiran file dan tautan', () {
      final material = ClassMaterial.fromJson({
        'id': 'material-002',
        'classId': 'class-001',
        'authorId': 'teacher-001',
        'title': 'Referensi Pembelajaran',
        'body': null,
        'createdAt': '2026-11-07T08:00:00.000Z',
        'attachments': [
          {
            'id': 'attachment-001',
            'kind': 'file',
            'name': 'modul.pdf',
            'mimeType': 'application/pdf',
            'sizeBytes': 2048,
            'createdAt': '2026-11-07T08:01:00.000Z',
          },
          {
            'id': 'attachment-002',
            'kind': 'link',
            'name': 'Dokumentasi',
            'url': 'https://example.com/docs',
            'createdAt': '2026-11-07T08:02:00.000Z',
          },
        ],
      });

      expect(material.body, isNull);
      expect(material.attachments, hasLength(2));

      final file = material.attachments[0];
      expect(file.isFile, isTrue);
      expect(file.isLink, isFalse);
      expect(file.name, 'modul.pdf');
      expect(file.mimeType, 'application/pdf');
      expect(file.sizeBytes, 2048);
      expect(file.url, isNull);

      final link = material.attachments[1];
      expect(link.isLink, isTrue);
      expect(link.isFile, isFalse);
      expect(link.name, 'Dokumentasi');
      expect(link.url, 'https://example.com/docs');
      expect(link.mimeType, isNull);
      expect(link.sizeBytes, isNull);
    });
  });
}
