import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/note.dart';
import '../data/app_data.dart';
import '../utils/app_colors.dart';
import 'add_edit_note_screen.dart';
import 'ai_assistant_screen.dart';

class NoteDetailsScreen extends StatefulWidget {
  final Note note;

  const NoteDetailsScreen({super.key, required this.note});

  @override
  State<NoteDetailsScreen> createState() => _NoteDetailsScreenState();
}

class _NoteDetailsScreenState extends State<NoteDetailsScreen> {
  Note get note => context.read<AppData>().notes.firstWhere(
    (item) => item.id == widget.note.id,
    orElse: () => widget.note,
  );

  String getNoteType(String type) {
    switch (type) {
      case 'lecture_note':
        return 'Lecture Note';

      case 'important_date':
        return 'Important Date';

      case 'announcement':
        return 'Announcement';

      case 'resource':
        return 'Resource';

      case 'general_note':
        return 'General Note';

      default:
        return 'Unknown';
    }
  }

  Future<void> deleteNote(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Note'),
          content: const Text('Are you sure you want to delete this note?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),

            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text(
                'Delete',
                style: TextStyle(color: AppColors.error),
              ),
            ),
          ],
        );
      },
    );

    if (confirm == true && context.mounted) {
      final data = context.read<AppData>();
      try {
        await data.removeNote(note.id);
        if (note.attachmentPath != null) {
          try {
            await data.removeImage(note.attachmentPath!);
          } catch (_) {}
        }
        if (context.mounted) Navigator.pop(context);
      } catch (_) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Could not delete note.')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = context.watch<AppData>();
    final note = data.notes.firstWhere(
      (item) => item.id == widget.note.id,
      orElse: () => widget.note,
    );
    return Scaffold(
      backgroundColor: AppColors.background,

      appBar: AppBar(
        title: const Text('Note Details'),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,

        actions: [
          PopupMenuButton<String>(
            tooltip: 'AI assistance',
            onSelected: (mode) => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => AiAssistantScreen(
                  noteId: note.id,
                  courseId: note.courseId,
                  mode: mode,
                ),
              ),
            ),
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: 'summarize',
                child: Text('Summarize with AI'),
              ),
              PopupMenuItem(value: 'organize', child: Text('Organize with AI')),
            ],
          ),
          IconButton(
            tooltip: 'Edit Note',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () async {
              await Navigator.push<Note>(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      AddEditNoteScreen(courseId: note.courseId, note: note),
                ),
              );
            },
          ),

          IconButton(
            tooltip: 'Delete Note',
            icon: const Icon(Icons.delete_outline),
            color: AppColors.error,
            onPressed: () {
              deleteNote(context);
            },
          ),
        ],
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),

              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
              ),

              child: Text(
                getNoteType(note.type),
                style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            const SizedBox(height: 20),

            Text(
              note.title,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),

            const SizedBox(height: 20),

            const Divider(),

            const SizedBox(height: 15),

            const Text(
              'Content',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),

            const SizedBox(height: 10),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),

              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
              ),

              child: Text(
                note.content,
                style: const TextStyle(
                  fontSize: 16,
                  height: 1.6,
                  color: AppColors.textPrimary,
                ),
              ),
            ),

            const SizedBox(height: 25),

            const Text(
              'Information',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),

            const SizedBox(height: 15),

            _buildInfoRow(
              icon: Icons.calendar_today_outlined,
              title: 'Created At',
              value:
                  '${note.createdAt.day}/${note.createdAt.month}/${note.createdAt.year}',
            ),

            const SizedBox(height: 15),

            _buildInfoRow(
              icon: note.isBookmarked ? Icons.bookmark : Icons.bookmark_border,
              title: 'Bookmark',
              value: note.isBookmarked ? 'Saved' : 'Not Saved',
            ),

            if (note.attachmentPath != null) ...[
              const SizedBox(height: 15),

              FutureBuilder<String>(
                future: context.read<AppData>().imageUrl(note.attachmentPath!),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return const Text('Could not load image.');
                  }
                  if (!snapshot.hasData) {
                    return const CircularProgressIndicator();
                  }
                  return Image.network(
                    snapshot.data!,
                    height: 200,
                    fit: BoxFit.contain,
                  );
                },
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppColors.primary, size: 22),

        const SizedBox(width: 12),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              ),

              const SizedBox(height: 4),

              Text(
                value,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
