import '../models/student.dart';
import '../models/university.dart';
import 'text_analyzer.dart';

class DataProcessor {
  // --- Lists ---

  static List<int> filterEvenNumbers(List<int> numbers) =>
      numbers.where((n) => n.isEven).toList();

  static Map<String, int> countWords(String text) {
    final result = <String, int>{};
    for (final w in TextAnalyzer.tokenize(text)) {
      result[w] = (result[w] ?? 0) + 1;
    }
    return result;
  }

  /// Студенти від найвищого GPA до найнижчого, у вигляді списку відображень.
  static List<Map<String, dynamic>> sortStudentsByGPA(List<Student> students) {
    final sorted = [...students]..sort((a, b) => b.gpa.compareTo(a.gpa));
    return [
      for (final s in sorted)
        {
          'id': s.id,
          'name': s.fullName,
          'gpa': double.parse(s.gpa.toStringAsFixed(2))
        },
    ];
  }

  // --- Sets ---

  static Set<String> getUniqueSkills(List<Student> students) =>
      students.expand((s) => s.skills).toSet();

  /// Курси, на які записані ВСІ студенти зі списку.
  static Set<String> findCommonCourses(List<Student> students) {
    if (students.isEmpty) return {};
    var common = students.first.enrolledCourses.toSet();
    for (final s in students.skip(1)) {
      common = common.intersection(s.enrolledCourses.toSet());
    }
    return common;
  }

  // --- Maps ---

  static Map<String, List<Student>> groupStudentsByYear(
      List<Student> students) {
    final groups = <String, List<Student>>{};
    for (final s in students) {
      groups.putIfAbsent(s.enrollmentYear.toString(), () => []).add(s);
    }
    return groups;
  }

  static Map<String, double> calculateAverageGradesByCourse(
      List<Student> students) {
    final sums = <String, double>{};
    final counts = <String, int>{};
    for (final s in students) {
      s.grades.forEach((course, grade) {
        sums[course] = (sums[course] ?? 0) + grade;
        counts[course] = (counts[course] ?? 0) + 1;
      });
    }
    return {
      for (final c in sums.keys)
        c: double.parse((sums[c]! / counts[c]!).toStringAsFixed(2)),
    };
  }

  // --- Комплексний звіт ---

  static List<Map<String, dynamic>> generateReport(University university) {
    return [
      for (final course in university.courses)
        () {
          final enrolled = university.getStudentsByCourse(course.id);
          final grades = [
            for (final s in enrolled)
              if (s.grades.containsKey(course.id)) s.grades[course.id]!,
          ];
          return {
            'course': course.name,
            'instructor': course.instructor,
            'enrolled': enrolled.length,
            'graded': grades.length,
            'average': grades.isEmpty
                ? null
                : double.parse((grades.reduce((a, b) => a + b) / grades.length)
                    .toStringAsFixed(2)),
            'passed': grades.where((g) => g >= 60).length,
          };
        }(),
    ];
  }
}
