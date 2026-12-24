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

  factory Course.fromMap(Map<String, dynamic> map) => Course(
    id: map['id'] as String,
    name: map['name'] as String,
    code: map['code'] as String,
    instructor: map['instructor'] as String? ?? '',
    description: map['description'] as String? ?? '',
    color: map['color'] as int? ?? 4283657726,
  );

  Map<String, dynamic> toMap() => {
    'name': name,
    'code': code,
    'instructor': instructor,
    'description': description,
    'color': color,
  };
}
