// Завдання 4: колекції та обробка даних; аналізатор CSV зі студентами.
import 'dart:convert';
import 'dart:io';

import 'package:dart_basics_taras/utils/csv_loader.dart';
import 'package:dart_basics_taras/utils/data_processor.dart';
import 'package:dart_basics_taras/utils/sample_data.dart';

void main() {
  print('=== Dart Collections & Data Processing Demo ===');
  demonstrateLists();
  demonstrateSets();
  demonstrateMaps();
  demonstrateAdvancedOperations();
}

void demonstrateLists() {
  print('\n-- Lists --');
  final nums = [7, 2, 9, 4, 4, 10, 1];
  print('вихідний: $nums');
  print('парні: ${DataProcessor.filterEvenNumbers(nums)}');
  final sorted = [...nums]..sort();
  print('відсортований: $sorted, зворотний: ${sorted.reversed.toList()}');
  print('map ×2: ${nums.map((n) => n * 2).toList()}');
  print(
      'fold (добуток перших трьох): ${nums.take(3).fold<int>(1, (a, b) => a * b)}');
  print('reduce (max): ${nums.reduce((a, b) => a > b ? a : b)}');
  print(
      'any > 9: ${nums.any((n) => n > 9)}, every > 0: ${nums.every((n) => n > 0)}');
  print('sublist(1,4): ${nums.sublist(1, 4)}, indexOf(9): ${nums.indexOf(9)}');
}

void demonstrateSets() {
  print('\n-- Sets --');
  final a = {'dart', 'flutter', 'git', 'sql'};
  final b = {'git', 'sql', 'docker', 'linux'};
  print('union: ${a.union(b)}');
  print('intersection: ${a.intersection(b)}');
  print('difference (a без b): ${a.difference(b)}');
  print(
      'lookup: ${a.contains("dart")}, довжина після add дубліката: ${(a..add("dart")).length}');
}

void demonstrateMaps() {
  print('\n-- Maps --');
  final text = File('data/sample_text.txt').readAsStringSync();
  final freq = DataProcessor.countWords(text);
  final top = freq.entries.toList()..sort((x, y) => y.value.compareTo(x.value));
  print(
      'слів у словнику: ${freq.length}, найчастіше: ${top.first.key} (${top.first.value})');
  final lengths = freq.map((k, v) => MapEntry(k, k.length));
  print(
      'довжини перших 5 слів: ${lengths.entries.take(5).map((e) => "${e.key}=${e.value}").join(", ")}');
  final byFirst = <String, List<String>>{};
  for (final w in freq.keys) {
    byFirst.putIfAbsent(w[0], () => []).add(w);
  }
  print('групування за першою літерою (ключів): ${byFirst.length}');
  final copy = Map<String, int>.of(freq)..removeWhere((k, v) => v < 2);
  print('слова, що трапляються ≥2 разів: $copy');
}

void demonstrateAdvancedOperations() {
  print('\n-- Аналіз CSV (data/students.csv) --');
  final csv = File('data/students.csv').readAsStringSync();
  final students = parseStudentsCsv(csv);
  final uni = buildSampleUniversity(csv);
  print('завантажено студентів: ${students.length}');

  final ranking = DataProcessor.sortStudentsByGPA(students);
  print('\nРейтинг за GPA:');
  for (var i = 0; i < ranking.length; i++) {
    final r = ranking[i];
    print('  ${i + 1}. ${r["name"].toString().padRight(20)} ${r["gpa"]}');
  }

  final byYear = DataProcessor.groupStudentsByYear(students);
  print('\nГрупи за роком вступу:');
  for (final y in byYear.keys.toList()..sort()) {
    print('  $y: ${byYear[y]!.map((s) => s.lastName).join(", ")}');
  }

  print('\nСередні оцінки за курсами:');
  DataProcessor.calculateAverageGradesByCourse(students)
      .forEach((c, g) => print('  $c: $g'));
  print(
      '\nУнікальні навички: ${(DataProcessor.getUniqueSkills(students).toList()..sort())}');
  print(
      'Спільні курси всіх студентів: ${DataProcessor.findCommonCourses(students)}');

  final report = DataProcessor.generateReport(uni);
  print('\nЗвіт по курсах:');
  for (final r in report) {
    print(
        '  ${r["course"].toString().padRight(24)} записано: ${r["enrolled"]}, з оцінкою: ${r["graded"]}, середня: ${r["average"]}, склали: ${r["passed"]}');
  }

  final out = Directory('output')..createSync();
  File('output/report.json').writeAsStringSync(
      const JsonEncoder.withIndent('  ').convert({
    'statistics': uni.generateStatistics(),
    'courses': report,
    'ranking': ranking
  }));
  print('\nЗвіт збережено: output/report.json');
  assert(out.existsSync());
}
