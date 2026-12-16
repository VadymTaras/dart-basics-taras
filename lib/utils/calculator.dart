import 'dart:math' as math;

/// Калькулятор з основними та розширеними операціями.
class Calculator {
  const Calculator();

  double add(double a, double b) => a + b;
  double subtract(double a, double b) => a - b;
  double multiply(double a, double b) => a * b;

  double divide(double a, double b) {
    if (b == 0) throw ArgumentError('Ділення на нуль');
    return a / b;
  }

  double power(double base, double exponent) =>
      math.pow(base, exponent).toDouble();

  double percent(double value, double percent) => value * percent / 100;

  double sqrt(double x) {
    if (x < 0) throw ArgumentError('Корінь з від’ємного числа');
    return math.sqrt(x);
  }

  /// Обчислює вираз виду "a оператор b", наприклад "12 * 3" або "2 ^ 10".
  double evaluate(String expression) {
    final parts = expression.trim().split(RegExp(r'\s+'));
    if (parts.length != 3) {
      throw FormatException(
          'Очікується "число оператор число", а не "$expression"');
    }
    final a = double.parse(parts[0]);
    final b = double.parse(parts[2]);
    switch (parts[1]) {
      case '+':
        return add(a, b);
      case '-':
        return subtract(a, b);
      case '*':
        return multiply(a, b);
      case '/':
        return divide(a, b);
      case '^':
        return power(a, b);
      case '%':
        return percent(a, b);
      default:
        throw FormatException('Невідомий оператор "${parts[1]}"');
    }
  }
}
