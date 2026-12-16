import '../models/course.dart';
import '../models/university.dart';
import 'csv_loader.dart';

/// Курси, які використовують дані з data/students.csv.
List<Course> sampleCourses() => [
      Course(
          id: 'CS101',
          name: 'Основи програмування',
          description: 'Dart і базові алгоритми',
          credits: 6,
          instructor: 'Петренко'),
      Course(
          id: 'MATH101',
          name: 'Дискретна математика',
          description: 'Множини, логіка, графи',
          credits: 5,
          instructor: 'Гнатюк'),
      Course(
          id: 'ENG101',
          name: 'Технічна англійська',
          description: 'Читання документації',
          credits: 3,
          instructor: 'Савчук'),
      Course(
          id: 'PHYS101',
          name: 'Фізика для IT',
          description: 'Основи електроніки',
          credits: 4,
          instructor: 'Гнатюк'),
      Course(
          id: 'CS201',
          name: 'Структури даних',
          description: 'Списки, дерева, хеш-таблиці',
          credits: 6,
          instructor: 'Петренко',
          prerequisites: ['CS101']),
    ];

University buildSampleUniversity(String csv) {
  final uni = University(name: 'Фаховий коледж МНТУ');
  for (final c in sampleCourses()) {
    uni.addCourse(c);
  }
  uni.addProfessor(Professor(
      id: 'P1',
      firstName: 'Ігор',
      lastName: 'Петренко',
      birthDate: DateTime(1978, 4, 12),
      department: 'Програмна інженерія',
      salary: 32000,
      taughtCourses: ['CS101', 'CS201']));
  uni.addProfessor(Professor(
      id: 'P2',
      firstName: 'Леся',
      lastName: 'Гнатюк',
      birthDate: DateTime(1983, 9, 5),
      department: 'Математика і фізика',
      salary: 28000,
      taughtCourses: ['MATH101', 'PHYS101']));
  for (final s in parseStudentsCsv(csv)) {
    uni.addStudent(s);
  }
  return uni;
}
