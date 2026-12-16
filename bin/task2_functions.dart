// Завдання 2: функції. Калькулятор і текстовий аналізатор — на їх основі.
import 'dart:io';

import 'package:dart_basics_taras/utils/calculator.dart';
import 'package:dart_basics_taras/utils/text_analyzer.dart';

void main() {
  print('=== Dart Functions Demo ===');
  testBasicFunctions();
  testAdvancedFunctions();
  testFunctionalProgramming();
  runCalculator();
  runTextAnalyzer();
}

// 1. Звичайні функції
int calculateSum(int a, int b) => a + b;

double calculateAverage(List<double> numbers) {
  if (numbers.isEmpty) throw ArgumentError('Список порожній');
  return numbers.reduce((a, b) => a + b) / numbers.length;
}

// 2. Необов'язкові та іменовані параметри
String formatName(String firstName, String lastName,
    {String? middleName, bool uppercase = false}) {
  final parts = [firstName, if (middleName != null) middleName, lastName];
  final name = parts.join(' ');
  return uppercase ? name.toUpperCase() : name;
}

String greet(String name, [String greeting = 'Привіт']) => '$greeting, $name!';

// 4. Рекурсія
int fibonacci(int n) {
  if (n < 0) throw ArgumentError('n має бути невід’ємним');
  return n < 2 ? n : fibonacci(n - 1) + fibonacci(n - 2);
}

int factorial(int n) {
  if (n < 0) throw ArgumentError('n має бути невід’ємним');
  return n <= 1 ? 1 : n * factorial(n - 1);
}

void testBasicFunctions() {
  print('\n-- Звичайні функції --');
  print('calculateSum(2, 3) = ${calculateSum(2, 3)}');
  print('calculateAverage([4, 8, 9]) = ${calculateAverage([
        4,
        8,
        9
      ]).toStringAsFixed(2)}');
  print('fibonacci(10) = ${fibonacci(10)}, factorial(6) = ${factorial(6)}');
}

void testAdvancedFunctions() {
  print('\n-- Параметри --');
  print(formatName('Олена', 'Коваленко'));
  print(formatName('Олена', 'Коваленко',
      middleName: 'Іванівна', uppercase: true));
  print(greet('Dart'));
  print(greet('Dart', 'Вітаю'));
}

void testFunctionalProgramming() {
  print('\n-- Функціональний стиль --');
  final nums = [1, 2, 3, 4, 5, 6];
  print('map (x²): ${nums.map((x) => x * x).toList()}');
  print('where (парні): ${nums.where((x) => x.isEven).toList()}');
  print('fold (сума): ${nums.fold<int>(0, (acc, x) => acc + x)}');
  int Function(int) makeMultiplier(int k) => (x) => x * k; // замикання
  final triple = makeMultiplier(3);
  print('замикання triple(7) = ${triple(7)}');
  var counter = 0;
  void tick() => counter++;
  tick();
  tick();
  print('counter після двох tick() = $counter');
  List<T> applyAll<T>(List<T> items, T Function(T) f) => items.map(f).toList();
  print('функція як параметр: ${applyAll<String>([
        "a",
        "b"
      ], (s) => s.toUpperCase())}');
}

// Програма 1: калькулятор
void runCalculator() {
  print('\n=== Калькулятор ===');
  const calc = Calculator();
  for (final expr in [
    '12 + 30',
    '100 / 8',
    '2 ^ 10',
    '200 % 15',
    '5 / 0',
    '7 ? 3'
  ]) {
    try {
      print('$expr = ${calc.evaluate(expr)}');
    } on ArgumentError catch (e) {
      print('$expr -> помилка: ${e.message}');
    } on FormatException catch (e) {
      print('$expr -> помилка формату: ${e.message}');
    }
  }
}

// Програма 2: текстовий аналізатор
void runTextAnalyzer() {
  print('\n=== Текстовий аналізатор ===');
  final file = File('data/sample_text.txt');
  final text = file.existsSync()
      ? file.readAsStringSync()
      : 'Dart — це просто. Dart — це швидко.';
  final stats = TextAnalyzer.analyze(text);
  print(
      'символів: ${stats.characters} (без пробілів: ${stats.charactersNoSpaces})');
  print(
      'слів: ${stats.words}, унікальних: ${stats.uniqueWords}, речень: ${stats.sentences}');
  print('найдовше слово: ${stats.longestWord}');
  print('топ-5 слів:');
  for (final e in TextAnalyzer.topWords(text)) {
    print('  ${e.key.padRight(12)} ${e.value}');
  }
}
