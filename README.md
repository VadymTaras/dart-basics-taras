# dart-basics-taras

Практична робота 4 «Основи мови Dart» (дисципліна «Програмування для мобільних платформ»). Студент: Тарас Вадим, група аІк43.

Проєкт містить п'ять консольних програм, невелику систему керування університетом (ООП), обробку даних з CSV, асинхронні операції з файлами та модульні тести. Dart SDK 3.14, мінімальна версія за вимогою завдання — 3.0.

## Структура

```
bin/
  task1_variables.dart    типи даних, рядки, колекції, null safety
  task2_functions.dart    функції; калькулятор і текстовий аналізатор
  task3_classes.dart      система керування університетом (CRUD, поліморфізм)
  task4_collections.dart  колекції та аналіз data/students.csv
  task5_async.dart        Future, Stream, файли, порівняння швидкості
lib/
  models/   person, student, course, professor, university
  utils/    calculator, text_analyzer, data_processor, csv_loader, sample_data
test/       models_test.dart, utils_test.dart
data/       students.csv (приклад), sample_text.txt
docs/       вивід програм (.txt і .png), підсумок покриття
```

## Встановлення і запуск

1. Встановіть Dart SDK 3.0 або новіший: <https://dart.dev/get-dart>. Перевірка: `dart --version`.
2. Клонуйте репозиторій і завантажте залежності:
   ```bash
   git clone https://github.com/VadymTaras/dart-basics-taras.git
   cd dart-basics-taras
   dart pub get
   ```
3. Запустіть програми з кореня проєкту (вони читають файли з `data/`):
   ```bash
   dart run bin/task1_variables.dart
   dart run bin/task2_functions.dart
   dart run bin/task3_classes.dart
   dart run bin/task4_collections.dart   # створює output/report.json
   dart run bin/task5_async.dart         # створює output/*.json
   ```
4. Перевірки якості:
   ```bash
   dart analyze          # No issues found!
   dart format .
   dart test             # 28 тестів
   ```

## Що робить кожна програма

| Програма | Що демонструє |
|---|---|
| `task1_variables` | `int`/`double`/`num`, перетворення, рядкові методи, `bool`, `List`/`Set`/`Map`, spread, collection if/for, `?.`, `??`, `??=`, `late`, `required` |
| `task2_functions` | звичайні, необов'язкові та іменовані параметри, замикання, функції як параметри, рекурсія; калькулятор (`Calculator`) і текстовий аналізатор (`TextAnalyzer`) |
| `task3_classes` | University Management System: створення, CRUD, запис на курси з перевіркою передумов, поліморфізм (`Person` → `Student`, `Professor`), статистика |
| `task4_collections` | `where`/`map`/`fold`/`reduce`, операції над множинами, групування `Map`, рейтинг за GPA, звіт по курсах з CSV |
| `task5_async` | `Future.wait`, `timeout`, обробка помилок, `Stream` (`await for`, `where`, `map`, `listen`/`cancel`), читання і запис JSON, порівняння швидкості |

## Діаграма класів

```mermaid
classDiagram
    class Person {
        <<abstract>>
        +String id
        +String firstName
        +String lastName
        +DateTime birthDate
        +fullName String
        +age int
        +ageOn(now) int
        +role String*
    }
    class Student {
        +List enrolledCourses
        +Map grades
        +Set skills
        +int enrollmentYear
        +gpa double
        +enrollInCourse(courseId)
        +addGrade(courseId, grade)
        +getPassedCourses() List
        +toJson() Map
        +fromJson(json) Student
    }
    class Professor {
        +String department
        +List taughtCourses
        +double salary
        +yearlySalary double
        +assignCourse(courseId)
    }
    class Course {
        +String id
        +String name
        +int credits
        +String instructor
        +List prerequisites
        +hasPrerequisites() bool
        +canStudentEnroll(student) bool
    }
    class University {
        +String name
        +List students
        +List professors
        +List courses
        +addStudent(student)
        +removeStudent(id)
        +findStudentById(id) Student
        +updateStudentName(id)
        +getStudentsByCourse(courseId) List
        +getAvailableCoursesForStudent(id) List
        +generateStatistics() Map
    }
    Person <|-- Student
    Person <|-- Professor
    University "1" o-- "*" Student
    University "1" o-- "*" Professor
    University "1" o-- "*" Course
    Course ..> Student : перевіряє передумови
```

## Приклади використання

```dart
final uni = University(name: 'Коледж');
uni.addCourse(Course(id: 'CS101', name: 'Основи', description: '', credits: 6, instructor: 'Петренко'));

final s = Student(id: 'S1', firstName: 'Олена', lastName: 'Коваленко', birthDate: DateTime(2005, 3, 14));
uni.addStudent(s);
s.enrollInCourse('CS101');
s.addGrade('CS101', 92);

print(s.gpa);                                   // 92.0
print(uni.getAvailableCoursesForStudent('S1')); // курси, на які ще можна записатися
print(const Calculator().evaluate('2 ^ 10'));   // 1024.0
```

## Результати запусків

Скріншоти нижче — це справжній вивід команд `dart run`, збережений у `docs/*.txt` і відрендерений у PNG (вікно термінала не знімалося).

| Програма | Скріншот | Текст |
|---|---|---|
| task1 | ![task1](docs/task1_variables.png) | [task1_variables.txt](docs/task1_variables.txt) |
| task2 | ![task2](docs/task2_functions.png) | [task2_functions.txt](docs/task2_functions.txt) |
| task3 | ![task3](docs/task3_classes.png) | [task3_classes.txt](docs/task3_classes.txt) |
| task4 | ![task4](docs/task4_collections.png) | [task4_collections.txt](docs/task4_collections.txt) |
| task5 | ![task5](docs/task5_async.png) | [task5_async.txt](docs/task5_async.txt) |

### Аналіз даних

Вхід — `data/students.csv` (8 студентів, 5 курсів). Програма `task4_collections` будує рейтинг за GPA, групи за роком вступу, середні оцінки за курсами, перелік навичок і звіт по курсах. Результат зберігається в `output/report.json` (файл відтворюється командою, у git не зберігається). Приклад рядків звіту:

```
Основи програмування     записано: 8, з оцінкою: 8, середня: 78.0, склали: 7
Дискретна математика     записано: 5, з оцінкою: 5, середня: 73.2, склали: 4
Структури даних          записано: 2, з оцінкою: 2, середня: 72.5, склали: 1
```

### Швидкість (task5)

Вимірювання на одній машині, абсолютні числа залежать від неї.

| Операція | Результат |
|---|---|
| 4 «запити» по 300 мс, послідовно | 1275 мс |
| ті самі 4 запити через `Future.wait` | 321 мс |
| 20 читань JSON на 2000 записів, синхронно | 275 мс |
| ті самі читання через `Future.wait` | 279 мс |

Паралельні запити з очікуванням (мережа) виграють майже вчетверо. Читання з диска не прискорюється: операція швидка і упирається в ЦП на розбір JSON, тож `async` тут нічого не дає.

### Тести і покриття

`dart test` — 28 тестів (моделі, CRUD, калькулятор, аналізатор, обробка даних, CSV). Покриття ліній у `lib/`: 217 з 250, **86,8 %**, див. [docs/coverage.txt](docs/coverage.txt). Найменш покритий `data_processor.dart`: метод `generateReport` перевіряється запуском `task4`, а не окремим тестом.

## Труднощі

- Перша версія `task1` мала порожній `String? maybeName;`, і аналізатор позначав `?.length` як недосяжний код. Початкове значення тепер повертає функція, тому `null` для компілятора не очевидний.
- `Iterable.take()` повертає не `List`, тому `studentStream` довелося викликати з `.toList()`.
- Без `unicode: true` регулярний вираз слова не бачить кириличних літер, тому аналізатор тексту використовує `\p{L}`.
