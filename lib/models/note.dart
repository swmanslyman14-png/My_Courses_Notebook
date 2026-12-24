class Note {
  final String id;
  final String courseId;
  final String title;
  final String content;
  final String type;
  final DateTime createdAt;
  final bool isBookmarked;
  final String? attachmentPath;

  const Note({
    required this.id,
    required this.courseId,
    required this.title,
    required this.content,
    required this.type,
    required this.createdAt,
    this.isBookmarked = false,
    this.attachmentPath,
  });

  factory Note.fromMap(Map<String, dynamic> map) => Note(
    id: map['id'] as String,
    courseId: map['course_id'] as String,
    title: map['title'] as String,
    content: map['content'] as String,
    type: map['category'] as String,
    createdAt: DateTime.parse(map['created_at'] as String),
    isBookmarked: map['is_bookmarked'] as bool? ?? false,
    attachmentPath: map['attachment_path'] as String?,
  );

  Map<String, dynamic> toMap() => {
    'course_id': courseId,
    'title': title,
    'content': content,
    'category': type,
    'is_bookmarked': isBookmarked,
    'attachment_path': attachmentPath,
  };
}
