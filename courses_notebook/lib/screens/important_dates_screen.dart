import 'package:flutter/material.dart';

import '../data/app_data.dart';
import '../models/note.dart';
import '../utils/app_colors.dart';
import '../widgets/note_state.dart';
import '../widgets/note_card.dart';
import 'note_details_screen.dart';

class ImportantDatesScreen extends StatefulWidget {
  const ImportantDatesScreen({super.key});

  @override
  State<ImportantDatesScreen> createState() => _ImportantDatesScreenState();
}

class _ImportantDatesScreenState extends State<ImportantDatesScreen> {
  @override
  Widget build(BuildContext context) {
    final importantDates = AppData.notes.where((note) {
      return note.eventDate != null;
    }).toList();

    importantDates.sort((a, b) {
      return a.eventDate!.compareTo(b.eventDate!);
    });

    return Scaffold(
      backgroundColor: AppColors.background,

      appBar: AppBar(
        title: const Text(
          'Important Dates',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'All Your Important Dates',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'Keep track of important dates across all your courses.',
              style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
            ),

            const SizedBox(height: 20),

            Expanded(
              child: importantDates.isEmpty
                  ? const EmptyState(
                      icon: Icons.event_busy_outlined,
                      title: 'No Important Dates',
                      message: 'You have not added any important dates yet.',
                    )
                  : ListView.builder(
                      itemCount: importantDates.length,

                      itemBuilder: (context, index) {
                        final note = importantDates[index];

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),

                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildCourseName(note),

                              const SizedBox(height: 6),

                              NoteCard(
                                note: note,
                                onTap: () async {
                                  await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          NoteDetailsScreen(note: note),
                                    ),
                                  );
                                  if (mounted) {
                                    setState(() {});
                                  }
                                },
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
    );
  }

  Widget _buildCourseName(Note note) {
    final matchingCourses = AppData.courses.where(
      (course) => course.id == note.courseId,
    );
    final courseName = matchingCourses.isEmpty
        ? note.courseId
        : matchingCourses.first.name;

    return Row(
      children: [
        const Icon(
          Icons.menu_book_outlined,
          size: 16,
          color: AppColors.primary,
        ),

        const SizedBox(width: 6),

        Expanded(
          child: Text(
            courseName,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
            ),
          ),
        ),
      ],
    );
  }
}
