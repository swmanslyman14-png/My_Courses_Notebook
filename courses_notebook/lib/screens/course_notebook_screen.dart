import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/course.dart';
import '../models/note.dart';
import '../data/app_data.dart';
import '../utils/app_colors.dart';
import '../widgets/note_card.dart';
import '../widgets/note_state.dart';
import 'note_details_screen.dart';
import 'add_edit_note_screen.dart';

class CourseNotebookScreen extends StatefulWidget {
  final Course course;

  const CourseNotebookScreen({super.key, required this.course});

  @override
  State<CourseNotebookScreen> createState() => _CourseNotebookScreenState();
}

class _CourseNotebookScreenState extends State<CourseNotebookScreen> {
  final TextEditingController searchController = TextEditingController();

  String selectedType = 'all';
  bool showBookmarkedOnly = false;

  Future<void> toggleBookmark(Note note) async {
    final updatedNote = Note(
      id: note.id,
      courseId: note.courseId,
      title: note.title,
      content: note.content,
      type: note.type,
      createdAt: note.createdAt,
      isBookmarked: !note.isBookmarked,
      attachmentPath: note.attachmentPath,
    );

    try {
      await context.read<AppData>().updateNote(updatedNote);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not update bookmark.')),
        );
      }
    }
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final data = context.watch<AppData>();
    final courseNotes = data.notes.where((note) {
      return note.courseId == widget.course.id;
    }).toList();

    final filteredNotes = courseNotes.where((note) {
      final searchText = searchController.text.toLowerCase();

      final matchesSearch =
          note.title.toLowerCase().contains(searchText) ||
          note.content.toLowerCase().contains(searchText);

      final matchesType = selectedType == 'all' || note.type == selectedType;

      final matchesBookmark = !showBookmarkedOnly || note.isBookmarked;

      return matchesSearch && matchesType && matchesBookmark;
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.background,

      appBar: AppBar(
        title: Text(widget.course.name),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.course.code,
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),

            const SizedBox(height: 20),

            TextField(
              controller: searchController,
              onChanged: (value) {
                setState(() {});
              },
              decoration: InputDecoration(
                hintText: 'Search your notebook...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    searchController.clear();
                    setState(() {});
                  },
                ),
                filled: true,
                fillColor: AppColors.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),

            const SizedBox(height: 15),

            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: selectedType,
                    decoration: InputDecoration(
                      labelText: 'Note Type',
                      filled: true,
                      fillColor: AppColors.surface,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'all', child: Text('All Types')),
                      DropdownMenuItem(
                        value: 'lecture_note',
                        child: Text('Lecture Note'),
                      ),
                      DropdownMenuItem(
                        value: 'important_date',
                        child: Text('Important Date'),
                      ),
                      DropdownMenuItem(
                        value: 'announcement',
                        child: Text('Announcement'),
                      ),
                      DropdownMenuItem(
                        value: 'resource',
                        child: Text('Resource'),
                      ),
                      DropdownMenuItem(
                        value: 'general_note',
                        child: Text('General Note'),
                      ),
                    ],
                    onChanged: (value) {
                      setState(() {
                        selectedType = value!;
                      });
                    },
                  ),
                ),

                const SizedBox(width: 10),

                IconButton(
                  tooltip: 'Show bookmarked notes',
                  onPressed: () {
                    setState(() {
                      showBookmarkedOnly = !showBookmarkedOnly;
                    });
                  },
                  icon: Icon(
                    showBookmarkedOnly ? Icons.bookmark : Icons.bookmark_border,
                    color: showBookmarkedOnly
                        ? AppColors.warning
                        : AppColors.textSecondary,
                    size: 28,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            Text(
              'Notebook Notes (${filteredNotes.length})',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),

            const SizedBox(height: 12),

            Expanded(
              child: filteredNotes.isEmpty
                  ? EmptyState(
                      icon: Icons.note_alt_outlined,
                      title: courseNotes.isEmpty
                          ? 'No Notes Yet'
                          : 'No Notes Found',
                      message: courseNotes.isEmpty
                          ? 'Add a note to start your course notebook.'
                          : 'Try changing your search or filters.',
                    )
                  : ListView.builder(
                      itemCount: filteredNotes.length,
                      itemBuilder: (context, index) {
                        final note = filteredNotes[index];

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Row(
                            children: [
                              Expanded(
                                child: NoteCard(
                                  note: note,
                                  onTap: () async {
                                    await Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            NoteDetailsScreen(note: note),
                                      ),
                                    );
                                  },
                                ),
                              ),

                              IconButton(
                                onPressed: () {
                                  toggleBookmark(note);
                                },
                                icon: Icon(
                                  note.isBookmarked
                                      ? Icons.bookmark
                                      : Icons.bookmark_border,
                                  color: AppColors.warning,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),

      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  AddEditNoteScreen(courseId: widget.course.id),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
