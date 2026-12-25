import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/assistant_data.dart';
import '../data/app_data.dart';
import '../models/note.dart';
import '../utils/app_colors.dart';
import 'note_details_screen.dart';

class AiAssistantScreen extends StatefulWidget {
  final String? noteId;
  final String? courseId;
  final String? mode;
  const AiAssistantScreen({super.key, this.noteId, this.courseId, this.mode});

  @override
  State<AiAssistantScreen> createState() => _AiAssistantScreenState();
}

class _AiAssistantScreenState extends State<AiAssistantScreen> {
  final TextEditingController messageController = TextEditingController();
  String? courseId;

  @override
  void initState() {
    super.initState();
    courseId = widget.courseId;
    if (widget.noteId != null && widget.mode != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        context.read<AssistantData>().sendMessage(
          widget.mode == 'organize'
              ? 'Organize this note'
              : 'Summarize this note',
          courseId: courseId,
          noteId: widget.noteId,
          mode: widget.mode!,
        );
      });
    }
  }

  void sendMessage() {
    final message = messageController.text.trim();

    if (message.isEmpty) {
      return;
    }

    context.read<AssistantData>().sendMessage(message, courseId: courseId);

    messageController.clear();
  }

  @override
  void dispose() {
    messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final messages = context.watch<AssistantData>().messages;
    final loading = context.watch<AssistantData>().loading;
    final courses = context.watch<AppData>().courses;
    return Scaffold(
      backgroundColor: AppColors.background,

      appBar: AppBar(
        title: const Text(
          'AI Assistant',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
      ),

      body: Column(
        children: [
          DropdownButton<String>(
            value: courses.any((c) => c.id == courseId) ? courseId : '',
            items: [
              const DropdownMenuItem(value: '', child: Text('All courses')),
              for (final course in courses)
                DropdownMenuItem(value: course.id, child: Text(course.name)),
            ],
            onChanged: loading
                ? null
                : (value) =>
                      setState(() => courseId = value == '' ? null : value),
          ),
          Expanded(
            child: messages.isEmpty
                ? _buildWelcomeMessage(
                    context
                        .watch<AppData>()
                        .notes
                        .where(
                          (note) =>
                              courseId == null || note.courseId == courseId,
                        )
                        .toList(),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: messages.length,
                    itemBuilder: (context, index) {
                      final message = messages[index];

                      final sources =
                          jsonDecode(message['sources'] ?? '[]') as List;
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildMessage(
                            message['content']!,
                            message['role'] == 'user',
                          ),
                          for (final source in sources)
                            TextButton(
                              onPressed: () {
                                final matches = context
                                    .read<AppData>()
                                    .notes
                                    .where((n) => n.id == source['id']);
                                if (matches.isEmpty) return;
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        NoteDetailsScreen(note: matches.first),
                                  ),
                                );
                              },
                              child: Text('Source: ${source['title']}'),
                            ),
                        ],
                      );
                    },
                  ),
          ),
          if (loading) const LinearProgressIndicator(),

          _buildMessageInput(),
        ],
      ),
    );
  }

  Widget _buildWelcomeMessage(List<Note> notes) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),

        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.auto_awesome, size: 65, color: AppColors.primary),

            const SizedBox(height: 20),

            const Text(
              'How can I help you?',
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),

            const SizedBox(height: 10),

            const Text(
              'Ask questions about your course notes, '
              'important dates, and announcements.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                color: AppColors.textSecondary,
                height: 1.5,
              ),
            ),

            const SizedBox(height: 25),

            if (notes.isEmpty)
              const Text('Add a note to a course to get started.')
            else
              for (final note in notes.take(3))
                _buildSuggestion('Summarize: ${note.title}', note: note),
          ],
        ),
      ),
    );
  }

  Widget _buildSuggestion(String text, {Note? note}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),

      child: InkWell(
        onTap: () {
          if (note != null) {
            context.read<AssistantData>().sendMessage(
              text,
              courseId: note.courseId,
              noteId: note.id,
              mode: 'summarize',
            );
            return;
          }
          messageController.text = text;
          sendMessage();
        },

        borderRadius: BorderRadius.circular(12),

        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),

          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),

          child: Row(
            children: [
              const Icon(
                Icons.chat_bubble_outline,
                size: 18,
                color: AppColors.primary,
              ),

              const SizedBox(width: 10),

              Expanded(
                child: Text(
                  text,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMessage(String text, bool isUser) {
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,

      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.8,
        ),

        margin: const EdgeInsets.only(bottom: 12),

        padding: const EdgeInsets.all(14),

        decoration: BoxDecoration(
          color: isUser ? AppColors.primary : AppColors.surface,

          borderRadius: BorderRadius.circular(14),
        ),

        child: Text(
          text,
          style: TextStyle(
            fontSize: 14,
            height: 1.5,
            color: isUser ? Colors.white : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }

  Widget _buildMessageInput() {
    return Container(
      padding: const EdgeInsets.all(15),

      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),

      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: messageController,

              minLines: 1,
              maxLines: 4,

              decoration: InputDecoration(
                hintText: 'Ask about your notebooks...',
                filled: true,
                fillColor: AppColors.background,

                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 15,
                  vertical: 12,
                ),

                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(25),
                  borderSide: BorderSide.none,
                ),
              ),

              onSubmitted: (_) => sendMessage(),
            ),
          ),

          const SizedBox(width: 10),

          IconButton(
            onPressed: sendMessage,

            style: IconButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.all(14),
            ),

            icon: const Icon(Icons.send),
          ),
        ],
      ),
    );
  }
}
