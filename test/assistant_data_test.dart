import 'package:courses_notebook/data/assistant_data.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('empty questions do not send requests', () async {
    final data = AssistantData();
    await data.sendMessage('   ');
    expect(data.messages, isEmpty);
    expect(data.loading, isFalse);
    data.clear();
    data.dispose();
  });
}
