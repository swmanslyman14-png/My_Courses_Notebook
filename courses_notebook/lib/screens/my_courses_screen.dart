import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/app_data.dart';
import '../models/course.dart';
import '../utils/app_colors.dart';
import '../widgets/course_card.dart';
import '../widgets/note_state.dart';
import 'course_notebook_screen.dart';
import 'ai_assistant_screen.dart';
import 'important_dates_screen.dart';
import 'profile_screen.dart';

class MyCoursesScreen extends StatefulWidget {
  const MyCoursesScreen({super.key});
  @override
  State<MyCoursesScreen> createState() => _MyCoursesScreenState();
}

class _MyCoursesScreenState extends State<MyCoursesScreen> {
  bool busy = false;
  Future<void> edit([Course? course]) async {
    final result = await showDialog<Course>(
      context: context,
      builder: (_) => CourseDialog(course: course),
    );
    if (result == null || !mounted) return;
    setState(() => busy = true);
    try {
      if (course == null) {
        await context.read<AppData>().addCourse(result);
      } else {
        await context.read<AppData>().updateCourse(result);
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not save the course.')),
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> delete(Course course) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete course'),
        content: Text('Delete ${course.name} and its notes?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => busy = true);
    try {
      await context.read<AppData>().removeCourse(course.id);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not delete the course.')),
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Consumer<AppData>(
    builder: (context, data, _) => Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('My Courses'),
        actions: [
          IconButton(
            tooltip: 'AI Assistant',
            icon: const Icon(Icons.auto_awesome),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AiAssistantScreen()),
            ),
          ),
          IconButton(
            tooltip: 'Important dates',
            icon: const Icon(Icons.event),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ImportantDatesScreen()),
            ),
          ),
          IconButton(
            tooltip: 'Profile',
            icon: const Icon(Icons.person_outline),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ProfileScreen()),
            ),
          ),
        ],
      ),
      body: busy
          ? const Center(child: CircularProgressIndicator())
          : data.courses.isEmpty
          ? const EmptyState(
              icon: Icons.menu_book_outlined,
              title: 'No Courses Yet',
              message: 'Add a course to start your notebook.',
            )
          : ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: data.courses.length,
              itemBuilder: (context, index) {
                final course = data.courses[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Column(
                    children: [
                      CourseCard(
                        course: course,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                CourseNotebookScreen(course: course),
                          ),
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton(
                            onPressed: () => edit(course),
                            child: const Text('Edit'),
                          ),
                          TextButton(
                            onPressed: () => delete(course),
                            child: const Text('Delete'),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: busy ? null : () => edit(),
        child: const Icon(Icons.add),
      ),
    ),
  );
}

class CourseDialog extends StatefulWidget {
  final Course? course;
  const CourseDialog({super.key, this.course});
  @override
  State<CourseDialog> createState() => _CourseDialogState();
}

class _CourseDialogState extends State<CourseDialog> {
  final key = GlobalKey<FormState>();
  late final TextEditingController name, code, instructor, description;
  late int color;
  String preview = '';
  final colors = const [
    0xff536dfe,
    0xff00897b,
    0xff8e24aa,
    0xffef6c00,
    0xff3949ab,
  ];

  @override
  void initState() {
    super.initState();
    name = TextEditingController(text: widget.course?.name);
    code = TextEditingController(text: widget.course?.code);
    instructor = TextEditingController(text: widget.course?.instructor);
    description = TextEditingController(text: widget.course?.description);
    color = widget.course?.color ?? colors.first;
    preview = name.text;
  }

  @override
  void dispose() {
    name.dispose();
    code.dispose();
    instructor.dispose();
    description.dispose();
    super.dispose();
  }

  void save() {
    if (!key.currentState!.validate()) return;
    Navigator.pop(
      context,
      Course(
        id: widget.course?.id ?? '',
        name: name.text.trim(),
        code: code.text.trim(),
        instructor: instructor.text.trim(),
        description: description.text.trim(),
        color: color,
      ),
    );
  }

  Widget field(
    TextEditingController controller,
    String label, {
    bool required = true,
    ValueChanged<String>? onChanged,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextFormField(
      controller: controller,
      onChanged: onChanged,
      decoration: InputDecoration(labelText: label),
      validator: required
          ? (v) => v == null || v.trim().isEmpty ? 'Enter $label' : null
          : null,
    ),
  );

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.course == null ? 'Add Course' : 'Edit Course'),
    content: SingleChildScrollView(
      child: Form(
        key: key,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            field(
              name,
              'Course Name',
              onChanged: (v) => setState(() => preview = v),
            ),
            if (preview.trim().isNotEmpty) Text('Course: ${preview.trim()}'),
            field(code, 'Course Code'),
            field(instructor, 'Instructor', required: false),
            field(description, 'Description', required: false),
            Wrap(
              spacing: 8,
              children: [
                for (final c in colors)
                  IconButton(
                    onPressed: () => setState(() => color = c),
                    icon: Icon(
                      color == c ? Icons.check_circle : Icons.circle,
                      color: Color(c),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      ElevatedButton(onPressed: save, child: const Text('Save')),
    ],
  );
}
