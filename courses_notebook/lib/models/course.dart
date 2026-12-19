class Course {
  final String id;
  final String name;
  final String code;
  final String instructor;
  final String description;
  final int color;

  const Course({
    required this.id,
    required this.name,
    required this.code,
    required this.instructor,
    required this.description,
    required this.color,
  });

  factory Course.fromMap(Map<String, dynamic> map) {
    return Course(
      id: map['id'],
      name: map['name'],
      code: map['code'],
      instructor: map['instructor'],
      description: map['description'],
      color: map['color'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'code': code,
      'instructor': instructor,
      'description': description,
      'color': color,
    };
  }
}