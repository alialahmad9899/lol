import 'package:flutter_test/flutter_test.dart';
import 'package:rooh_app/features/admin/data/initial_library_seed_repository.dart';

void main() {
  group('InitialLibrarySeedRepository', () {
    test('contains unique stable document paths', () {
      final List<String> paths = InitialLibrarySeedRepository.initialDocuments
          .map((InitialSeedDocument item) => item.path)
          .toList(growable: false);

      expect(paths.toSet().length, paths.length);
      expect(paths.length, 76);
    });

    test('publishes original content under valid category identifiers', () {
      const documents = InitialLibrarySeedRepository.initialDocuments;
      final Set<String> categoryIds = documents
          .where((InitialSeedDocument item) =>
              item.path.startsWith('categories/'))
          .map((InitialSeedDocument item) => item.path.split('/').last)
          .toSet();
      final contentItems = documents.where(
        (InitialSeedDocument item) =>
            item.path.startsWith('content_items/'),
      );

      expect(categoryIds, containsAll(<String>[
        'awareness',
        'calm',
        'focus',
        'development',
        'change',
        'daily',
      ]));
      expect(contentItems.length, 31);

      for (final InitialSeedDocument item in contentItems) {
        expect(item.data['status'], 'published');
        expect(item.data['contentOrigin'], 'rooh_original');
        expect(categoryIds, contains(item.data['categoryId']));
        expect(item.data['body'], isA<String>());
        expect((item.data['body'] as String).length, greaterThan(100));
      }
    });

    test('tags every seeded content record with its origin', () {
      const documents = InitialLibrarySeedRepository.initialDocuments;
      final contentDocuments = documents.where(
        (InitialSeedDocument item) => !item.path.startsWith('categories/'),
      );

      expect(contentDocuments.length, 70);
      for (final InitialSeedDocument item in contentDocuments) {
        expect(item.data['contentOrigin'], 'rooh_original');
      }
    });

    test('includes three free published courses with four lessons each', () {
      const documents = InitialLibrarySeedRepository.initialDocuments;
      final courseDocuments = documents.where(
        (InitialSeedDocument item) =>
            item.path.startsWith('courses/') &&
            item.path.split('/').length == 2,
      ).toList(growable: false);

      expect(courseDocuments.length, 3);
      for (final InitialSeedDocument course in courseDocuments) {
        expect(course.data['status'], 'published');
        expect(course.data['isFree'], isTrue);
        expect(course.data['price'], 0);
        expect(course.data['contentOrigin'], 'rooh_original');

        final String lessonPrefix = '${course.path}/lessons/';
        final lessons = documents.where(
          (InitialSeedDocument item) => item.path.startsWith(lessonPrefix),
        );
        expect(lessons.length, 4);
        for (final InitialSeedDocument lesson in lessons) {
          expect(lesson.data['contentOrigin'], 'rooh_original');
          expect(lesson.data['body'], isA<String>());
          expect((lesson.data['body'] as String).length, greaterThan(100));
        }
      }
    });

    test('includes three free published seven-day programs', () {
      const documents = InitialLibrarySeedRepository.initialDocuments;
      final programDocuments = documents.where(
        (InitialSeedDocument item) =>
            item.path.startsWith('programs/') &&
            item.path.split('/').length == 2,
      ).toList(growable: false);

      expect(programDocuments.length, 3);
      for (final InitialSeedDocument program in programDocuments) {
        expect(program.data['status'], 'published');
        expect(program.data['isFree'], isTrue);
        expect(program.data['price'], 0);
        expect(program.data['durationDays'], 7);
        expect(program.data['contentOrigin'], 'rooh_original');

        final String dayPrefix = '${program.path}/days/';
        final days = documents.where(
          (InitialSeedDocument item) => item.path.startsWith(dayPrefix),
        );
        expect(days.length, 7);
        for (final InitialSeedDocument day in days) {
          expect(day.data['contentOrigin'], 'rooh_original');
          expect(day.data['body'], isA<String>());
        }
      }
    });
  });
}
