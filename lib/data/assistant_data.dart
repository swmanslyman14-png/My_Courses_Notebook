import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AssistantData extends ChangeNotifier {
  final List<Map<String, String>> messages = [];
  bool loading = false;
  int _generation = 0;

  void clear({bool notify = true}) {
    _generation++;
    messages.clear();
    loading = false;
    if (notify) notifyListeners();
  }

  Future<void> sendMessage(
    String message, {
    String? courseId,
    String mode = 'ask',
    String? noteId,
  }) async {
    final question = message.trim();
    if (question.isEmpty || loading) return;
    final generation = _generation;
    messages.add({'role': 'user', 'content': question});
    loading = true;
    notifyListeners();
    try {
      final response = await Supabase.instance.client.functions.invoke(
        'notebook-assistant',
        body: {
          'question': question,
          'courseId': courseId,
          'mode': mode,
          'noteId': noteId,
        },
      );
      if (response.status != 200 || response.data is! Map) {
        throw Exception('Assistant unavailable');
      }
      final data = Map<String, dynamic>.from(response.data as Map);
      if (generation != _generation) return;
      messages.add({
        'role': 'assistant',
        'content': data['answer'] as String? ?? 'No answer received.',
        'sources': jsonEncode(data['sources'] ?? []),
      });
    } catch (_) {
      if (generation == _generation) {
        messages.add({
          'role': 'assistant',
          'content': 'Could not reach the assistant. Please try again later.',
        });
      }
    } finally {
      if (generation == _generation) {
        loading = false;
        notifyListeners();
      }
    }
  }
}
