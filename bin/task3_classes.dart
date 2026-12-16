// Завдання 3: система керування університетом (ООП).
import 'dart:io';

import 'package:dart_basics_taras/models/university.dart';
import 'package:dart_basics_taras/models/student.dart';
import 'package:dart_basics_taras/utils/sample_data.dart';

void main() {
  print('=== University Management System Demo ===');
  runUniversityDemo();
}

void runUniversityDemo() {
  final csv = File('data/students.csv').readAsStringSync();
  final uni = buildSampleUniversity(csv);
  print('\n1. Університет: ${uni.name}');
  print('2. Викладачі:');
  for (final p in uni.professors) {
    print(
        '   [${p.role}] ${p.fullName}, ${p.department}, курси: ${p.taughtCourses}');
  }
  print('3. Курси:');
  for (final c in uni.courses) {
    print(
        '   $c${c.hasPrerequisites() ? " — передумови: ${c.prerequisites}" : ""}');
  }
  print('4. Студенти (з CSV): ${uni.students.length}');

  // CRUD
  print('\n-- CRUD --');
  final newStudent = Student(
      id: 'S100',
      firstName: 'Тест',
      lastName: 'Студентенко',
      birthDate: DateTime(2006, 2, 2),
      skills: {'dart'});
  uni.addStudent(newStudent);
  print('Create: додано ${uni.findStudentById("S100")}');
  newStudent.enrollInCourse('CS101');
  newStudent.addGrade('CS101', 77);
  uni.updateStudentName('S100', lastName: 'Студентчук');
  print('Update: ${uni.findStudentById("S100")}');
  uni.removeStudent('S100');
  print('Delete: S100 знайдено? ${uni.findStudentById("S100") != null}');
  try {
    uni.removeStudent('S100');
  } on StateError catch (e) {
    print('Повторне видалення -> ${e.message}');
  }

  // Поліморфізм
  print('\n-- Поліморфізм (Person) --');
  final people = <Person>[...uni.professors, ...uni.students.take(2)];
  for (final p in people) {
    print('${p.role.padRight(9)} ${p.fullName.padRight(20)} вік: ${p.age}');
  }

  // Запис на курси і оцінки
  print('\n-- Записи та оцінки --');
  final s4 = uni.findStudentById('S004')!;
  print(
      'Доступні курси для ${s4.fullName}: ${uni.getAvailableCoursesForStudent("S004").map((c) => c.id).toList()}');
  final cs201 = uni.findCourseById('CS201')!;
  final s5 = uni.findStudentById('S005')!;
  print(
      'Може S004 записатися на CS201? ${cs201.canStudentEnroll(s4)} (CS101: ${s4.grades["CS101"]})');
  print(
      'Може S008 записатися на CS201 повторно? ${cs201.canStudentEnroll(uni.findStudentById("S008")!)}');
  print('S005 уже на CS201? ${!cs201.canStudentEnroll(s5)}');
  print('Студенти CS101: ${uni.getStudentsByCourse("CS101").length}');

  // Статистика
  print('\n-- Статистика --');
  uni.generateStatistics().forEach((k, v) => print('   $k: $v'));
}
