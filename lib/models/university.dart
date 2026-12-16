import 'course.dart';
import 'professor.dart';
import 'student.dart';

export 'person.dart';
export 'professor.dart';

class University {
  final String name;
  final List<Student> students;
  final List<Professor> professors;
  final List<Course> courses;

  University({
    required this.name,
    List<Student>? students,
    List<Professor>? professors,
    List<Course>? courses,
  })  : students = students ?? [],
        professors = professors ?? [],
        courses = courses ?? [];

  // --- CRUD для студентів ---

  void addStudent(Student student) {
    if (findStudentById(student.id) != null) {
      throw StateError('Студент з id ${student.id} уже існує');
    }
    students.add(student);
  }

  void removeStudent(String studentId) {
    final before = students.length;
    students.removeWhere((s) => s.id == studentId);
    if (students.length == before) {
      throw StateError('Студента $studentId не знайдено');
    }
  }

  Student? findStudentById(String id) {
    for (final s in students) {
      if (s.id == id) return s;
    }
    return null;
  }

  void updateStudentName(String id, {String? firstName, String? lastName}) {
    final old = findStudentById(id);
    if (old == null) throw StateError('Студента $id не знайдено');
    final updated = Student(
      id: old.id,
      firstName: firstName ?? old.firstName,
      lastName: lastName ?? old.lastName,
      birthDate: old.birthDate,
      enrollmentYear: old.enrollmentYear,
      enrolledCourses: old.enrolledCourses,
      grades: old.grades,
      skills: old.skills,
    );
    students[students.indexOf(old)] = updated;
  }

  // --- курси і викладачі ---

  void addCourse(Course course) => courses.add(course);

  void addProfessor(Professor professor) => professors.add(professor);

  Course? findCourseById(String id) {
    for (final c in courses) {
      if (c.id == id) return c;
    }
    return null;
  }

  List<Student> getStudentsByCourse(String courseId) =>
      students.where((s) => s.enrolledCourses.contains(courseId)).toList();

  List<Course> getAvailableCoursesForStudent(String studentId) {
    final student = findStudentById(studentId);
    if (student == null) throw StateError('Студента $studentId не знайдено');
    return courses.where((c) => c.canStudentEnroll(student)).toList();
  }

  Map<String, dynamic> generateStatistics() {
    final withGrades = students.where((s) => s.grades.isNotEmpty).toList();
    final avgGpa = withGrades.isEmpty
        ? 0.0
        : withGrades.map((s) => s.gpa).reduce((a, b) => a + b) /
            withGrades.length;
    return {
      'university': name,
      'students': students.length,
      'professors': professors.length,
      'courses': courses.length,
      'averageGpa': double.parse(avgGpa.toStringAsFixed(2)),
      'studentsWithGrades': withGrades.length,
    };
  }
}
