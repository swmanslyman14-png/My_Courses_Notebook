import 'package:flutter/foundation.dart';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/course.dart';
import '../models/note.dart';

class AppData extends ChangeNotifier {
  final List<Course> courses = [];
  final List<Note> notes = [];
  SupabaseClient get client => Supabase.instance.client;

  void clear({bool notify = true}) {
    courses.clear();
    notes.clear();
    if (notify) notifyListeners();
  }

  Future<void> load() async {
    final userId = client.auth.currentUser?.id;
    final courseRows = await client
        .from('courses')
        .select()
        .order('created_at');
    final noteRows = await client.from('notes').select().order('created_at');
    final loadedCourses = courseRows.map(Course.fromMap).toList();
    final loadedNotes = noteRows.map(Note.fromMap).toList();
    if (client.auth.currentUser?.id != userId) {
      return;
    }
    clear(notify: false);
    courses.addAll(loadedCourses);
    notes.addAll(loadedNotes);
    notifyListeners();
  }

  Future<void> addCourse(Course course) async {
    final row = await client
        .from('courses')
        .insert(course.toMap())
        .select()
        .single();
    courses.add(Course.fromMap(row));
    notifyListeners();
  }

  Future<void> updateCourse(Course course) async {
    final row = await client
        .from('courses')
        .update(course.toMap())
        .eq('id', course.id)
        .select()
        .single();
    final index = courses.indexWhere((item) => item.id == course.id);
    if (index >= 0) {
      courses[index] = Course.fromMap(row);
      notifyListeners();
    }
  }

  Future<void> removeCourse(String id) async {
    final images = notes
        .where((note) => note.courseId == id && note.attachmentPath != null)
        .map((note) => note.attachmentPath!)
        .toList();
    await client.from('courses').delete().eq('id', id).select().single();
    courses.removeWhere((item) => item.id == id);
    notes.removeWhere((item) => item.courseId == id);
    notifyListeners();
    for (final path in images) {
      try {
        await removeImage(path);
      } catch (_) {
        // Keep the course deletion successful if storage cleanup fails.
      }
    }
  }

  Future<void> addNote(Note note) async {
    final row = await client
        .from('notes')
        .insert(note.toMap())
        .select()
        .single();
    notes.add(Note.fromMap(row));
    notifyListeners();
  }

  Future<bool> updateNote(Note note) async {
    final row = await client
        .from('notes')
        .update(note.toMap())
        .eq('id', note.id)
        .select()
        .maybeSingle();
    if (row == null) return false;
    final index = notes.indexWhere((item) => item.id == note.id);
    if (index < 0) return false;
    notes[index] = Note.fromMap(row);
    notifyListeners();
    return true;
  }

  Future<void> removeNote(String noteId) async {
    await client.from('notes').delete().eq('id', noteId).select().single();
    notes.removeWhere((item) => item.id == noteId);
    notifyListeners();
  }

  Future<String> uploadImage(
    Uint8List bytes,
    String extension,
    String contentType,
  ) async {
    final userId = client.auth.currentUser!.id;
    final path = '$userId/${DateTime.now().microsecondsSinceEpoch}.$extension';
    await client.storage
        .from('note-images')
        .uploadBinary(
          path,
          bytes,
          fileOptions: FileOptions(contentType: contentType),
        );
    return path;
  }

  Future<String> imageUrl(String path) =>
      client.storage.from('note-images').createSignedUrl(path, 3600);

  Future<void> removeImage(String path) async {
    await client.storage.from('note-images').remove([path]);
  }
}
