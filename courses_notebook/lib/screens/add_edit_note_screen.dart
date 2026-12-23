import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';

import '../data/app_data.dart';
import '../models/note.dart';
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
  final formKey = GlobalKey<FormState>();
  late final TextEditingController title;
  late final TextEditingController content;
  late String type;
  late bool bookmarked;
  String? attachment;
  Uint8List? imageBytes;
  String? extension;
  String? mime;
  bool saving = false;

  @override
  void initState() {
    super.initState();
    title = TextEditingController(text: widget.note?.title ?? '');
    content = TextEditingController(text: widget.note?.content ?? '');
    type = widget.note?.type ?? 'lecture_note';
    bookmarked = widget.note?.isBookmarked ?? false;
    attachment = widget.note?.attachmentPath;
  }

  @override
  void dispose() {
    title.dispose();
    content.dispose();
    super.dispose();
  }

  Future<void> pickImage() async {
    try {
      final file = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      final ext = file.name.split('.').last.toLowerCase();
      final types = {
        'jpg': 'image/jpeg',
        'jpeg': 'image/jpeg',
        'png': 'image/png',
        'webp': 'image/webp',
      };
      if (!types.containsKey(ext)) {
        throw Exception('Choose a JPG, PNG or WebP image.');
      }
      if (!mounted) return;
      setState(() {
        imageBytes = bytes;
        extension = ext;
        mime = types[ext];
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Image selection failed: $e')));
      }
    }
  }

  Future<void> save() async {
    if (saving || !formKey.currentState!.validate()) return;
    final data = context.read<AppData>();
    final old = widget.note?.attachmentPath;
    setState(() => saving = true);
    String? uploaded;
    try {
      if (imageBytes != null) {
        uploaded = await data.uploadImage(imageBytes!, extension!, mime!);
      }
      if (!mounted) {
        if (uploaded != null) {
          try {
            await data.removeImage(uploaded);
          } catch (_) {}
        }
        return;
      }
      final note = Note(
        id: widget.note?.id ?? '',
        courseId: widget.courseId,
        title: title.text.trim(),
        content: content.text.trim(),
        type: type,
        createdAt: widget.note?.createdAt ?? DateTime.now(),
        isBookmarked: bookmarked,
        attachmentPath: uploaded ?? attachment,
      );
      if (widget.note == null) {
        await data.addNote(note);
      } else if (!await data.updateNote(note)) {
        throw Exception('Note unavailable');
      }
      if (old != null && old != note.attachmentPath) {
        try {
          await data.removeImage(old);
        } catch (_) {}
      }
      if (mounted) Navigator.pop(context, note);
    } catch (e) {
      if (uploaded != null) {
        try {
          await data.removeImage(uploaded);
        } catch (_) {}
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not save the note. Please try again.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.background,
    appBar: AppBar(title: Text(widget.note == null ? 'Add Note' : 'Edit Note')),
    body: SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CustomTextField(
              controller: title,
              label: 'Title',
              prefixIcon: Icons.title,
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Enter a title' : null,
            ),
            const SizedBox(height: 20),
            CustomTextField(
              controller: content,
              label: 'Content',
              prefixIcon: Icons.notes,
              maxLines: 6,
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Enter content' : null,
            ),
            const SizedBox(height: 20),
            DropdownButtonFormField<String>(
              initialValue: type,
              decoration: const InputDecoration(
                labelText: 'Note Type',
                border: OutlineInputBorder(),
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
              onChanged: (v) {
                if (v != null) setState(() => type = v);
              },
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              title: const Text('Bookmark'),
              value: bookmarked,
              onChanged: (v) => setState(() => bookmarked = v),
            ),
            if (imageBytes != null)
              Image.memory(imageBytes!, height: 150, fit: BoxFit.contain),
            if (attachment != null && imageBytes == null)
              const Text('Image attached'),
            TextButton.icon(
              onPressed: saving ? null : pickImage,
              icon: const Icon(Icons.image_outlined),
              label: const Text('Choose image'),
            ),
            if (attachment != null || imageBytes != null)
              TextButton(
                onPressed: saving
                    ? null
                    : () => setState(() {
                        attachment = null;
                        imageBytes = null;
                        extension = null;
                        mime = null;
                      }),
                child: const Text('Remove image'),
              ),
            const SizedBox(height: 20),
            CustomButton(
              text: saving ? 'Saving...' : 'Save Note',
              onPressed: save,
            ),
          ],
        ),
      ),
    ),
  );
}
