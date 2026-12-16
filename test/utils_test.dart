import 'package:dart_basics_taras/models/student.dart';
import 'package:dart_basics_taras/utils/calculator.dart';
import 'package:dart_basics_taras/utils/csv_loader.dart';
import 'package:dart_basics_taras/utils/data_processor.dart';
import 'package:dart_basics_taras/utils/text_analyzer.dart';
import 'package:test/test.dart';

Student st(String id, int year, Map<String, double> grades,
        {Set<String>? skills}) =>
    Student(
      id: id,
      firstName: 'N$id',
      lastName: 'L$id',
      birthDate: DateTime(2005, 1, 1),
      enrollmentYear: year,
      enrolledCourses: grades.keys.toList(),
      grades: grades,
      skills: skills,
    );

void main() {
  group('Calculator', () {
    const c = Calculator();
    test('базові операції', () {
      expect(c.add(2, 3), 5);
      expect(c.subtract(2, 3), -1);
      expect(c.multiply(4, 2.5), 10);
      expect(c.divide(9, 3), 3);
      expect(c.power(2, 10), 1024);
      expect(c.percent(200, 15), 30);
      expect(c.sqrt(81), 9);
    });
    test('помилки', () {
      expect(() => c.divide(1, 0), throwsArgumentError);
      expect(() => c.sqrt(-1), throwsArgumentError);
      expect(() => c.evaluate('1 +'), throwsFormatException);
      expect(() => c.evaluate('1 ? 2'), throwsFormatException);
    });
    test('evaluate', () {
      expect(c.evaluate('12 * 3'), 36);
      expect(c.evaluate('  2 ^ 3 '), 8);
    });
  });

  group('TextAnalyzer', () {
    test('analyze', () {
      final s = TextAnalyzer.analyze('Привіт світ. Привіт, Dart!');
      expect(s.words, 4);
      expect(s.uniqueWords, 3);
      expect(s.sentences, 2);
      expect(s.longestWord, 'привіт');
    });
    test('topWords: сортування за частотою, потім за алфавітом', () {
      final top = TextAnalyzer.topWords('b a b a c', n: 3);
      expect(top.map((e) => '${e.key}${e.value}'), ['a2', 'b2', 'c1']);
    });
    test('порожній текст', () {
      final s = TextAnalyzer.analyze('');
      expect(s.words, 0);
      expect(s.longestWord, isNull);
    });
  });

  group('DataProcessor', () {
    final students = [
      st('1', 2023, {'A': 90, 'B': 70}, skills: {'dart', 'git'}),
      st('2', 2023, {'A': 50}, skills: {'git'}),
      st('3', 2024, {'A': 80, 'C': 100}, skills: {'sql'}),
    ];
    test('filterEvenNumbers',
        () => expect(DataProcessor.filterEvenNumbers([1, 2, 3, 4]), [2, 4]));
    test('countWords',
        () => expect(DataProcessor.countWords('a b a'), {'a': 2, 'b': 1}));
    test('sortStudentsByGPA', () {
      final r = DataProcessor.sortStudentsByGPA(students);
      expect(r.map((e) => e['id']), ['3', '1', '2']);
    });
    test(
        'getUniqueSkills',
        () => expect(
            DataProcessor.getUniqueSkills(students), {'dart', 'git', 'sql'}));
    test('findCommonCourses', () {
      expect(DataProcessor.findCommonCourses(students), {'A'});
      expect(DataProcessor.findCommonCourses([]), isEmpty);
    });
    test('groupStudentsByYear', () {
      final g = DataProcessor.groupStudentsByYear(students);
      expect(g['2023']!.length, 2);
      expect(g['2024']!.length, 1);
    });
    test('calculateAverageGradesByCourse', () {
      expect(DataProcessor.calculateAverageGradesByCourse(students),
          {'A': 73.33, 'B': 70.0, 'C': 100.0});
    });
  });

  group('CSV', () {
    test('parseStudentsCsv', () {
      const csv = 'id,firstName,lastName,birthDate,year,courses,grades,skills\n'
          'S1,А,Б,2005-03-14,2023,CS101;MATH101,CS101:90;MATH101:60,dart;git\n'
          'S2,В,Г,2004-01-01,2022,,,\n';
      final r = parseStudentsCsv(csv);
      expect(r.length, 2);
      expect(r[0].grades, {'CS101': 90.0, 'MATH101': 60.0});
      expect(r[0].skills, {'dart', 'git'});
      expect(r[1].enrolledCourses, isEmpty);
    });
    test('помилковий рядок', () {
      expect(() => parseStudentsCsv('h\nS1,А,Б'), throwsFormatException);
    });
  });
}
