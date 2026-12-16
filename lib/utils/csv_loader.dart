import '../models/student.dart';

/// Розбір CSV зі студентами.
/// Колонки: id,firstName,lastName,birthDate,year,courses,grades,skills
/// courses і skills розділені «;», grades — «курс:оцінка;курс:оцінка».
List<Student> parseStudentsCsv(String csv) {
  final lines = csv
      .split(RegExp(r'\r?\n'))
      .map((l) => l.trim())
      .where((l) => l.isNotEmpty)
      .toList();
  if (lines.isEmpty) return [];
  final result = <Student>[];
  for (final line in lines.skip(1)) {
    final c = line.split(',');
    if (c.length < 8) {
      throw FormatException('Невірний рядок CSV (очікується 8 колонок): $line');
    }
    final courses = c[5].isEmpty ? <String>[] : c[5].split(';');
    final grades = <String, double>{};
    if (c[6].isNotEmpty) {
      for (final pair in c[6].split(';')) {
        final kv = pair.split(':');
        grades[kv[0]] = double.parse(kv[1]);
      }
    }
    result.add(Student(
      id: c[0],
      firstName: c[1],
      lastName: c[2],
      birthDate: DateTime.parse(c[3]),
      enrollmentYear: int.parse(c[4]),
      enrolledCourses: courses,
      grades: grades,
      skills: c[7].isEmpty ? <String>{} : c[7].split(';').toSet(),
    ));
  }
  return result;
}
