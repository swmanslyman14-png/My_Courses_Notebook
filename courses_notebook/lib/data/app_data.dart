import '../models/course.dart';
import '../models/note.dart';

class AppData {
  AppData._();

  static final List<Course> courses = [];
  static final List<Note> notes = [];

  static void addCourse(Course course) {
    courses.add(course);
  }

  static void addNote(Note note) {
    notes.add(note);
  }

  static bool updateNote(Note note) {
    final index = notes.indexWhere((item) => item.id == note.id);

    if (index == -1) {
      return false;
    }

    notes[index] = note;
    return true;
  }

  static void removeNote(String noteId) {
    notes.removeWhere((item) => item.id == noteId);
  }
}
