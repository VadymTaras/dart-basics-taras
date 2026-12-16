// Завдання 1: змінні, типи даних, null safety.
void main() {
  print('=== Dart Variables & Types Demo ===');
  demonstrateNumbers();
  demonstrateStrings();
  demonstrateBooleans();
  demonstrateCollections();
  demonstrateNullSafety();
}

void demonstrateNumbers() {
  print('\n-- Числа --');
  int a = 17;
  double b = 4.5;
  num c = a; // num вміщує і int, і double
  c = c + b;
  print('int a = $a, double b = $b, num c = $c');
  print('a ~/ 5 = ${a ~/ 5}, a % 5 = ${a % 5}, a / 5 = ${a / 5}');
  print(
      'Перетворення: "42" -> ${int.parse("42")}, 3.99.toInt() = ${3.99.toInt()}, 7.toDouble() = ${7.toDouble()}');
  print(
      'round: ${2.5.round()}, ceil: ${2.1.ceil()}, floor: ${2.9.floor()}, toStringAsFixed(2): ${3.14159.toStringAsFixed(2)}');
  print('tryParse("abc") = ${int.tryParse("abc")}');
}

void demonstrateStrings() {
  print('\n-- Рядки --');
  const name = 'Dart';
  final version = 3;
  print('Інтерполяція: $name $version, довжина "$name" = ${name.length}');
  final multi = '''
Багаторядковий
рядок''';
  print(multi);
  print('Екранування: Назва\tз табуляцією, лапки \'так\', слеш \\');
  const s = '  Hello, Dart World  ';
  print('trim: "${s.trim()}", upper: ${s.trim().toUpperCase()}');
  print(
      'contains("Dart"): ${s.contains("Dart")}, replaceAll: ${s.trim().replaceAll("World", "Flutter")}');
  print(
      'split: ${s.trim().split(", ")}, substring(0,5): ${s.trim().substring(0, 5)}');
  print('raw-рядок: ${r"\n не екранується"}');
}

void demonstrateBooleans() {
  print('\n-- Логічні значення --');
  const age = 19;
  final isAdult = age >= 18;
  final hasTicket = false;
  print('isAdult = $isAdult, hasTicket = $hasTicket');
  print(
      '&&: ${isAdult && hasTicket}, ||: ${isAdult || hasTicket}, !: ${!isAdult}');
  final label = isAdult ? 'дорослий' : 'неповнолітній';
  print('Тернарний оператор: $label');
  print(
      'Порівняння: 5 == 5.0 -> ${5 == 5.0}, identical("a","a") -> ${identical("a", "a")}');
}

void demonstrateCollections() {
  print('\n-- Колекції --');
  final list = <int>[5, 3, 8, 1];
  list.add(9);
  list.sort();
  print(
      'List: $list, перший: ${list.first}, сума: ${list.reduce((x, y) => x + y)}');
  final set = <String>{
    ...['dart', 'flutter', 'dart']
  };
  print('Set (дублікати прибрано): $set');
  final map = <String, int>{'один': 1, 'два': 2};
  map['три'] = 3;
  print(
      'Map: $map, ключі: ${map.keys.toList()}, containsKey("два"): ${map.containsKey("два")}');
  final spread = [...list, ...set.map((e) => e.length)];
  print('Spread: $spread');
  print('Collection if/for: ${[
    for (var i = 1; i <= 3; i++)
      if (i != 2) i * i
  ]}');
}

void demonstrateNullSafety() {
  print('\n-- Null safety --');
  String? maybeName = pickName(false);
  print('maybeName = $maybeName, довжина: ${maybeName?.length}');
  maybeName ??= 'невідомо';
  print('Після ??=: $maybeName');
  final String? other = pickName(false);
  print('?? : ${other ?? "значення за замовчуванням"}');
  late final String computed;
  computed = 'ініціалізовано пізніше';
  print('late: $computed');
  print('required-параметр: ${describe(name: "Олена")}');
  final dynamic mixed = 'можна й так';
  print('dynamic: $mixed (${mixed.runtimeType})');
}

String? pickName(bool give) => give ? 'є значення' : null;

String describe({required String name, int? age}) =>
    age == null ? 'Ім’я: $name' : 'Ім’я: $name, вік: $age';
