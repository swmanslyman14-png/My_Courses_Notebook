import 'package:courses_notebook/data/assistant_data.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('messages notify listeners and can be cleared', () {
    final data = AssistantData();
    var notifications = 0;
    data.addListener(() => notifications++);

    data.sendMessage('   ');
    expect(data.messages, isEmpty);
    expect(notifications, 0);

    data.sendMessage(' Hello ');
    expect(data.messages.first['content'], 'Hello');
    expect(data.messages.last['role'], 'assistant');
    expect(notifications, 1);

    data.clear();
    expect(data.messages, isEmpty);
    expect(notifications, 2);
    data.dispose();
  });
}
