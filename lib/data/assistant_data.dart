import 'package:flutter/foundation.dart';

class AssistantData extends ChangeNotifier {
  final List<Map<String, String>> messages = [];

  void clear({bool notify = true}) {
    messages.clear();
    if (notify) notifyListeners();
  }

  void sendMessage(String message) {
    if (message.trim().isEmpty) return;
    messages.add({'role': 'user', 'content': message.trim()});
    messages.add({
      'role': 'assistant',
      'content':
          'The AI Assistant is not connected yet. '
          'It will be available in Phase 3.',
    });
    notifyListeners();
  }
}
