class Note {
  final String id;
  final String courseId;
  final String title;
  final String content;
  final String type;
  final DateTime createdAt;
  final DateTime? eventDate;
  final bool isBookmarked;
  final String? attachmentPath;

  const Note({
    required this.id,
    required this.courseId,
    required this.title,
    required this.content,
    required this.type,
    required this.createdAt,
    this.eventDate,
    this.isBookmarked = false,
    this.attachmentPath,
  });

  factory Note.fromMap(Map<String, dynamic> map) {
    return Note(
      id: map['id'],
      courseId: map['course_id'],
      title: map['title'],
      content: map['content'],
      type: map['type'],
      createdAt: DateTime.parse(map['created_at']),
      eventDate: map['event_date'] != null
          ? DateTime.parse(map['event_date'])
          : null,
      isBookmarked: map['is_bookmarked'] ?? false,
      attachmentPath: map['attachment_path'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'course_id': courseId,
      'title': title,
      'content': content,
      'type': type,
      'created_at': createdAt.toIso8601String(),
      'event_date': eventDate?.toIso8601String(),
      'is_bookmarked': isBookmarked,
      'attachment_path': attachmentPath,
    };
  }
}