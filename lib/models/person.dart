/// Базовий абстрактний клас для людей в університеті.
abstract class Person {
  final String id;
  final String firstName;
  final String lastName;
  final DateTime birthDate;

  Person({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.birthDate,
  });

  String get fullName => '$firstName $lastName';

  /// Вік у повних роках на дату [now] (за замовчуванням — сьогодні).
  int ageOn(DateTime now) {
    var years = now.year - birthDate.year;
    final hadBirthday = now.month > birthDate.month ||
        (now.month == birthDate.month && now.day >= birthDate.day);
    if (!hadBirthday) years--;
    return years;
  }

  int get age => ageOn(DateTime.now());

  /// Роль людини; кожен нащадок задає свою.
  String get role;
}
