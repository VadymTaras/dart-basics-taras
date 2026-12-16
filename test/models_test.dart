import 'package:dart_basics_taras/models/course.dart';
import 'package:dart_basics_taras/models/university.dart';
import 'package:dart_basics_taras/models/student.dart';
import 'package:test/test.dart';

Student makeStudent(String id,
        {Map<String, double>? grades, List<String>? courses}) =>
    Student(
      id: id,
      firstName: 'Ім’я$id',
      lastName: 'Прізвище$id',
      birthDate: DateTime(2005, 6, 15),
      enrolledCourses: courses,
      grades: grades,
    );

void main() {
  group('Person / Student', () {
    test('fullName та role', () {
      final s = makeStudent('1');
      expect(s.fullName, 'Ім’я1 Прізвище1');
      expect(s.role, 'Student');
    });

    test('ageOn враховує день народження', () {
      final s = makeStudent('1');
      expect(s.ageOn(DateTime(2025, 6, 14)), 19);
      expect(s.ageOn(DateTime(2025, 6, 15)), 20);
    });

    test('gpa порожній і зі значеннями', () {
      expect(makeStudent('1').gpa, 0);
      final s = makeStudent('2', courses: ['A', 'B'])
        ..addGrade('A', 80)
        ..addGrade('B', 60);
      expect(s.gpa, 70);
    });

    test('enrollInCourse не дає записатися двічі', () {
      final s = makeStudent('1')..enrollInCourse('A');
      expect(() => s.enrollInCourse('A'), throwsStateError);
    });

    test('addGrade перевіряє запис і діапазон', () {
      final s = makeStudent('1', courses: ['A']);
      expect(() => s.addGrade('B', 70), throwsStateError);
      expect(() => s.addGrade('A', 101), throwsRangeError);
      s.addGrade('A', 59.5);
      expect(s.getPassedCourses(), isEmpty);
      s.addGrade('A', 60);
      expect(s.getPassedCourses(), ['A']);
    });

    test('toJson / fromJson зберігають дані', () {
      final s = Student(
        id: '7',
        firstName: 'А',
        lastName: 'Б',
        birthDate: DateTime(2004, 1, 2),
        enrollmentYear: 2022,
        enrolledCourses: ['X'],
        grades: {'X': 91.5},
        skills: {'dart'},
      );
      final back = Student.fromJson(s.toJson());
      expect(back.toJson(), s.toJson());
      expect(back.skills, {'dart'});
    });
  });

  group('Course', () {
    test('canStudentEnroll: передумови', () {
      final c = Course(
          id: 'B',
          name: 'B',
          description: '',
          credits: 3,
          instructor: 'X',
          prerequisites: ['A']);
      expect(c.hasPrerequisites(), isTrue);
      expect(c.canStudentEnroll(makeStudent('1')), isFalse);
      final ok = makeStudent('2', courses: ['A'])..addGrade('A', 75);
      expect(c.canStudentEnroll(ok), isTrue);
      final failed = makeStudent('3', courses: ['A'])..addGrade('A', 40);
      expect(c.canStudentEnroll(failed), isFalse);
    });

    test('вже записаний студент не може записатися знову', () {
      final c = Course(
          id: 'A', name: 'A', description: '', credits: 3, instructor: 'X');
      expect(c.canStudentEnroll(makeStudent('1', courses: ['A'])), isFalse);
    });
  });

  group('University (CRUD)', () {
    late University uni;
    setUp(() => uni = University(name: 'Тест'));

    test('add / find / remove', () {
      uni.addStudent(makeStudent('1'));
      expect(uni.findStudentById('1'), isNotNull);
      expect(() => uni.addStudent(makeStudent('1')), throwsStateError);
      uni.removeStudent('1');
      expect(uni.findStudentById('1'), isNull);
      expect(() => uni.removeStudent('1'), throwsStateError);
    });

    test('updateStudentName змінює ім’я і зберігає оцінки', () {
      uni.addStudent(makeStudent('1', courses: ['A'], grades: {'A': 90}));
      uni.updateStudentName('1', lastName: 'Новий');
      final s = uni.findStudentById('1')!;
      expect(s.lastName, 'Новий');
      expect(s.grades['A'], 90);
    });

    test('getStudentsByCourse і доступні курси', () {
      uni.addCourse(Course(
          id: 'A', name: 'A', description: '', credits: 3, instructor: 'X'));
      uni.addCourse(Course(
          id: 'B',
          name: 'B',
          description: '',
          credits: 3,
          instructor: 'X',
          prerequisites: ['A']));
      uni.addStudent(makeStudent('1', courses: ['A'], grades: {'A': 70}));
      uni.addStudent(makeStudent('2'));
      expect(uni.getStudentsByCourse('A').map((s) => s.id), ['1']);
      expect(uni.getAvailableCoursesForStudent('1').map((c) => c.id), ['B']);
      expect(uni.getAvailableCoursesForStudent('2').map((c) => c.id), ['A']);
      expect(() => uni.getAvailableCoursesForStudent('9'), throwsStateError);
    });

    test('generateStatistics', () {
      uni.addStudent(makeStudent('1', courses: ['A'], grades: {'A': 80}));
      uni.addStudent(makeStudent('2'));
      final st = uni.generateStatistics();
      expect(st['students'], 2);
      expect(st['studentsWithGrades'], 1);
      expect(st['averageGpa'], 80.0);
    });
  });

  group('Professor / поліморфізм', () {
    test('role і assignCourse', () {
      final p = Professor(
          id: 'P',
          firstName: 'А',
          lastName: 'Б',
          birthDate: DateTime(1980),
          department: 'D',
          salary: 1000);
      p.assignCourse('X');
      p.assignCourse('X');
      expect(p.taughtCourses, ['X']);
      expect(p.yearlySalary, 12000);
      final people = <Person>[p, makeStudent('1')];
      expect(people.map((e) => e.role), ['Professor', 'Student']);
    });
  });
}
