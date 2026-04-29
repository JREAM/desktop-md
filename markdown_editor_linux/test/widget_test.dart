import 'package:flutter_test/flutter_test.dart';
import 'package:markdown_editor_linux/main.dart';

void main() {
  testWidgets('App renders correctly', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MarkdownEditorApp());

    // Verify that AppBar is present.
    expect(find.text('Markdown Editor'), findsOneWidget);
  });
}
