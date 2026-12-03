import 'package:eduvora/features/assessment/data/models/assessment_item.dart';
import 'package:eduvora/features/assessment/data/repositories/assessment_demo_repository.dart';
import 'package:flutter_test/flutter_test.dart';

AssessmentItem _buildAssessment({
  required String id,
  String? classId,
  String title = 'Assessment Test',
  AssessmentStatus status = AssessmentStatus.draft,
}) {
  return AssessmentItem(
    id: id,
    title: title,
    description: 'Deskripsi test',
    questionCount: 2,
    durationMinutes: 30,
    participantCount: 20,
    submissionCount: 5,
    status: status,
    createdAt: DateTime(2026, 11, 9),
    dueDate: DateTime(2026, 11, 20),
    classId: classId,
    instruction: 'Instruksi test',
    attemptLimit: 2,
    questions: const [],
    attachments: const [],
  );
}

void main() {
  final testPrefix = 'repository-test-${DateTime.now().microsecondsSinceEpoch}';

  group('AssessmentDemoRepository', () {
    test(
      'getAssessments menyaring berdasarkan kelas dan menyertakan data global',
      () {
        final classA = _buildAssessment(
          id: '$testPrefix-class-a',
          classId: 'class-a',
        );
        final classB = _buildAssessment(
          id: '$testPrefix-class-b',
          classId: 'class-b',
        );
        final global = _buildAssessment(id: '$testPrefix-global');

        AssessmentDemoRepository.addAssessment(classA);
        AssessmentDemoRepository.addAssessment(classB);
        AssessmentDemoRepository.addAssessment(global);

        final results = AssessmentDemoRepository.getAssessments('class-a');
        final resultIds = results.map((item) => item.id).toSet();

        expect(resultIds, contains(classA.id));
        expect(resultIds, contains(global.id));
        expect(resultIds, isNot(contains(classB.id)));
      },
    );

    test(
      'getAssessments mengembalikan daftar yang tidak dapat dimodifikasi',
      () {
        final results = AssessmentDemoRepository.getAssessments('class-a');

        expect(
          () => results.add(_buildAssessment(id: '$testPrefix-immutable')),
          throwsUnsupportedError,
        );
      },
    );

    test('getAssessmentById mengembalikan data yang sesuai atau null', () {
      final assessment = _buildAssessment(
        id: '$testPrefix-lookup',
        title: 'Assessment Lookup',
      );

      AssessmentDemoRepository.addAssessment(assessment);

      final result = AssessmentDemoRepository.getAssessmentById(assessment.id);

      expect(result, same(assessment));
      expect(
        AssessmentDemoRepository.getAssessmentById('$testPrefix-not-found'),
        isNull,
      );
    });

    test('addAssessment menambahkan data di posisi pertama', () {
      final assessment = _buildAssessment(
        id: '$testPrefix-add',
        title: 'Assessment Baru',
      );

      AssessmentDemoRepository.addAssessment(assessment);

      final results = AssessmentDemoRepository.getAssessments('class-a');

      expect(results.first.id, assessment.id);
      expect(results.first.title, 'Assessment Baru');
    });

    test('addAssessment menolak ID yang sudah digunakan', () {
      final assessment = _buildAssessment(id: '$testPrefix-duplicate');

      AssessmentDemoRepository.addAssessment(assessment);

      expect(
        () => AssessmentDemoRepository.addAssessment(assessment),
        throwsArgumentError,
      );

      final results = AssessmentDemoRepository.getAssessments('class-a');
      expect(results.where((item) => item.id == assessment.id).length, 1);
    });

    test('updateAssessment memperbarui data dan mengembalikan false jika ID tidak ada', () {
      final original = _buildAssessment(
        id: '$testPrefix-update',
        title: 'Judul Lama',
      );

      AssessmentDemoRepository.addAssessment(original);

      final updated = _buildAssessment(
        id: original.id,
        title: 'Judul Baru',
        status: AssessmentStatus.published,
      );

      expect(AssessmentDemoRepository.updateAssessment(updated), isTrue);

      final result = AssessmentDemoRepository.getAssessmentById(original.id);

      expect(result?.title, 'Judul Baru');
      expect(result?.status, AssessmentStatus.published);

      expect(
        AssessmentDemoRepository.updateAssessment(
          _buildAssessment(id: '$testPrefix-update-missing'),
        ),
        isFalse,
      );
    });

    test('updateAssessmentStatus mengubah status tanpa menghilangkan properti lain', () {
      final assessment = _buildAssessment(
        id: '$testPrefix-status',
        title: 'Assessment Status',
      );

      AssessmentDemoRepository.addAssessment(assessment);

      expect(
        AssessmentDemoRepository.updateAssessmentStatus(
          assessment.id,
          AssessmentStatus.published,
        ),
        isTrue,
      );

      final result = AssessmentDemoRepository.getAssessmentById(assessment.id);

      expect(result?.status, AssessmentStatus.published);
      expect(result?.id, assessment.id);
      expect(result?.title, assessment.title);
      expect(result?.description, assessment.description);
      expect(result?.classId, assessment.classId);
      expect(result?.durationMinutes, assessment.durationMinutes);
      expect(result?.attemptLimit, assessment.attemptLimit);
      expect(result?.instruction, assessment.instruction);

      expect(
        AssessmentDemoRepository.updateAssessmentStatus(
          '$testPrefix-status-missing',
          AssessmentStatus.closed,
        ),
        isFalse,
      );
    });
  });
}
