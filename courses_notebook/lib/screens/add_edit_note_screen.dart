import 'package:flutter/material.dart';

import '../models/note.dart';
import '../data/app_data.dart';
import '../utils/app_colors.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_text_field.dart';

class AddEditNoteScreen extends StatefulWidget {
  final String courseId;
  final Note? note;

  const AddEditNoteScreen({super.key, required this.courseId, this.note});

  @override
  State<AddEditNoteScreen> createState() => _AddEditNoteScreenState();
}

class _AddEditNoteScreenState extends State<AddEditNoteScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController titleController;
  late TextEditingController contentController;

  String selectedType = 'lecture_note';

  DateTime? selectedEventDate;

  bool isBookmarked = false;

  bool get isEditing => widget.note != null;

  @override
  void initState() {
    super.initState();

    titleController = TextEditingController(text: widget.note?.title ?? '');

    contentController = TextEditingController(
      text: widget.note?.content ?? '',
    );

    selectedType = widget.note?.type ?? 'lecture_note';

    selectedEventDate = widget.note?.eventDate;

    isBookmarked = widget.note?.isBookmarked ?? false;
  }

  @override
  void dispose() {
    titleController.dispose();
    contentController.dispose();
    super.dispose();
  }

  Future<void> selectEventDate() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: selectedEventDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (pickedDate != null) {
      setState(() {
        selectedEventDate = pickedDate;
      });
    }
  }

  void saveNote() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final newNote = Note(
      id: widget.note?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),

      courseId: widget.courseId,

      title: titleController.text.trim(),

      content: contentController.text.trim(),

      type: selectedType,

      createdAt: widget.note?.createdAt ?? DateTime.now(),

      eventDate: selectedEventDate,

      isBookmarked: isBookmarked,

      attachmentPath: widget.note?.attachmentPath,
    );

    if (isEditing) {
      if (!AppData.updateNote(newNote)) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('This note is no longer available.')),
        );
        return;
      }
    } else {
      AppData.addNote(newNote);
    }

    Navigator.pop(context, newNote);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      appBar: AppBar(
        title: Text(isEditing ? 'Edit Note' : 'Add Note'),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Form(
          key: _formKey,

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CustomTextField(
                controller: titleController,
                label: 'Title',
                hint: 'Enter note title',
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a title';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 20),

              CustomTextField(
                controller: contentController,
                label: 'Content',
                hint: 'Write your notes here...',
                maxLines: 6,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter the content';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 20),

              DropdownButtonFormField<String>(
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

                  DropdownMenuItem(value: 'resource', child: Text('Resource')),

                  DropdownMenuItem(
                    value: 'general_note',
                    child: Text('General Note'),
                  ),
                ],

                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      selectedType = value;
                    });
                  }
                },
              ),

              const SizedBox(height: 20),

              Card(
                color: AppColors.surface,
                child: ListTile(
                  leading: const Icon(Icons.event, color: AppColors.primary),

                  title: const Text('Event Date'),

                  subtitle: Text(
                    selectedEventDate == null
                        ? 'No date selected'
                        : '${selectedEventDate!.day}/${selectedEventDate!.month}/${selectedEventDate!.year}',
                  ),

                  trailing: IconButton(
                    icon: const Icon(Icons.calendar_month),
                    onPressed: selectEventDate,
                  ),
                ),
              ),

              if (selectedEventDate != null)
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () {
                      setState(() {
                        selectedEventDate = null;
                      });
                    },
                    child: const Text('Remove Date'),
                  ),
                ),

              const SizedBox(height: 10),

              SwitchListTile(
                contentPadding: EdgeInsets.zero,

                title: const Text('Bookmark'),

                subtitle: const Text('Save this note to your bookmarks'),

                value: isBookmarked,

                activeTrackColor: AppColors.primary,

                onChanged: (value) {
                  setState(() {
                    isBookmarked = value;
                  });
                },
              ),

              const SizedBox(height: 30),

              CustomButton(
                text: isEditing ? 'Save Changes' : 'Add Note',
                onPressed: saveNote,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
