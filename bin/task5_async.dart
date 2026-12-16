// Завдання 5: асинхронність, потоки, файлові операції та порівняння швидкості.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dart_basics_taras/models/student.dart';
import 'package:dart_basics_taras/utils/csv_loader.dart';

void main() async {
  print('=== Dart Async Programming Demo ===');
  await demonstrateFutures();
  await demonstrateStreams();
  await demonstrateFileOperations();
}

/// Імітація запиту до API: затримка і JSON-відповідь.
Future<String> fetchStudentData(String studentId, {int delayMs = 300}) async {
  await Future.delayed(Duration(milliseconds: delayMs));
  if (studentId.isEmpty) throw ArgumentError('Порожній id');
  if (studentId == 'S404') throw StateError('Студента S404 не знайдено');
  return jsonEncode({'id': studentId, 'status': 'ok'});
}

Future<List<Student>> loadStudentsFromFile(String filename) async {
  final text = await File(filename).readAsString();
  final list = jsonDecode(text) as List<dynamic>;
  return list.map((e) => Student.fromJson(e as Map<String, dynamic>)).toList();
}

Future<void> saveStudentsToFile(List<Student> students, String filename) async {
  final file = File(filename);
  await file.parent.create(recursive: true);
  await file.writeAsString(const JsonEncoder.withIndent('  ')
      .convert(students.map((s) => s.toJson()).toList()));
}

/// Потік студентів: по одному з паузою.
Stream<Student> studentStream(List<Student> source,
    {int delayMs = 100}) async* {
  for (final s in source) {
    await Future.delayed(Duration(milliseconds: delayMs));
    yield s;
  }
}

Future<void> demonstrateFutures() async {
  print('\n-- Futures --');
  final ids = ['S001', 'S002', 'S003', 'S004'];

  var sw = Stopwatch()..start();
  for (final id in ids) {
    await fetchStudentData(id);
  }
  final sequential = sw.elapsedMilliseconds;

  sw = Stopwatch()..start();
  await Future.wait(ids.map(fetchStudentData));
  final parallel = sw.elapsedMilliseconds;
  print('послідовно: $sequential мс, паралельно (Future.wait): $parallel мс');

  try {
    await fetchStudentData('S404');
  } on StateError catch (e) {
    print('обробка помилки: ${e.message}');
  }

  try {
    await fetchStudentData('S001', delayMs: 2000)
        .timeout(const Duration(milliseconds: 500));
  } on TimeoutException {
    print('timeout: відповідь не прийшла за 500 мс');
  }

  final results = await Future.wait(
    ['S001', 'S404'].map((id) => fetchStudentData(id)
        .then<String>((v) => 'ok:$id', onError: (_) => 'fail:$id')),
  );
  print('Future.wait з індивідуальною обробкою помилок: $results');
}

Future<void> demonstrateStreams() async {
  print('\n-- Streams --');
  final students =
      parseStudentsCsv(await File('data/students.csv').readAsString());
  var n = 0;
  await for (final s in studentStream(students.take(3).toList())) {
    n++;
    print('отримано #$n: ${s.fullName}');
  }
  final top = await studentStream(students, delayMs: 10)
      .where((s) => s.gpa >= 80)
      .map((s) => s.lastName)
      .toList();
  print('transform (where+map), GPA ≥ 80: $top');
  final sum = await studentStream(students, delayMs: 5)
      .map((s) => s.gpa)
      .reduce((a, b) => a + b);
  print('сума GPA через reduce: ${sum.toStringAsFixed(1)}');
  final sub = studentStream(students, delayMs: 20).listen((s) {});
  await Future.delayed(const Duration(milliseconds: 50));
  await sub.cancel();
  print('підписку скасовано вручну (listen/cancel)');
}

Future<void> demonstrateFileOperations() async {
  print('\n-- Файлові операції --');
  final students =
      parseStudentsCsv(await File('data/students.csv').readAsString());
  const path = 'output/students.json';

  // Read -> Process -> Write
  final sw = Stopwatch()..start();
  await saveStudentsToFile(students, path);
  final loaded = await loadStudentsFromFile(path);
  final honors = loaded.where((s) => s.gpa >= 85).toList();
  await saveStudentsToFile(honors, 'output/honors.json');
  print(
      'збережено ${students.length}, завантажено ${loaded.length}, відмінників (GPA ≥ 85): ${honors.length}');
  print('цикл запис→читання→обробка→запис: ${sw.elapsedMilliseconds} мс');

  try {
    await loadStudentsFromFile('output/missing.json');
  } on PathNotFoundException {
    print('обробка помилки: файл output/missing.json не існує');
  } on FileSystemException catch (e) {
    print('обробка помилки файлової системи: ${e.message}');
  }

  // Порівняння швидкості читання: sync проти async
  final big = List.generate(2000, (i) => students[i % students.length]);
  await saveStudentsToFile(big, 'output/big.json');
  final s1 = Stopwatch()..start();
  for (var i = 0; i < 20; i++) {
    jsonDecode(File('output/big.json').readAsStringSync());
  }
  final syncMs = s1.elapsedMilliseconds;
  final s2 = Stopwatch()..start();
  await Future.wait(List.generate(
      20, (_) => File('output/big.json').readAsString().then(jsonDecode)));
  final asyncMs = s2.elapsedMilliseconds;
  print(
      '20 читань файлу на 2000 записів: sync $syncMs мс, async + Future.wait $asyncMs мс');
}
