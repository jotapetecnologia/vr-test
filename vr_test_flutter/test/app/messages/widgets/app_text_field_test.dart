import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vr_test_flutter/app/messages/widgets/app_text_field.dart';

void main() {
  group('AppTextField', () {
    late TextEditingController controller;

    setUp(() {
      controller = TextEditingController();
    });

    tearDown(() {
      controller.dispose();
    });

    testWidgets('should display hint text', (WidgetTester tester) async {
      // Arrange
      const hintText = 'Enter message';

      // Act
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AppTextField(
              controller: controller,
              hintText: hintText,
              onSubmitted: (_) {},
            ),
          ),
        ),
      );

      // Assert
      expect(find.text(hintText), findsOneWidget);
    });

    testWidgets('should call onSubmitted when text is submitted', (
      WidgetTester tester,
    ) async {
      // Arrange
      bool onSubmittedCalled = false;
      String? submittedText;

      // Act
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AppTextField(
              controller: controller,
              hintText: 'Enter message',
              onSubmitted: (text) {
                onSubmittedCalled = true;
                submittedText = text;
              },
            ),
          ),
        ),
      );

      await tester.enterText(find.byType(TextField), 'Test message');
      await tester.testTextInput.receiveAction(TextInputAction.send);
      await tester.pump();

      // Assert
      expect(onSubmittedCalled, isTrue);
      expect(submittedText, equals('Test message'));
    });

    testWidgets('should display entered text', (WidgetTester tester) async {
      // Arrange
      const testText = 'Test message';

      // Act
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AppTextField(
              controller: controller,
              hintText: 'Enter message',
              onSubmitted: (_) {},
            ),
          ),
        ),
      );

      await tester.enterText(find.byType(TextField), testText);

      // Assert
      expect(find.text(testText), findsOneWidget);
    });

    testWidgets('should have correct styling', (WidgetTester tester) async {
      // Act
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AppTextField(
              controller: controller,
              hintText: 'Enter message',
              onSubmitted: (_) {},
            ),
          ),
        ),
      );

      // Assert
      final textField = tester.widget<TextField>(find.byType(TextField));
      expect(textField.textInputAction, equals(TextInputAction.send));
      expect(textField.maxLines, isNull);
      expect(textField.style?.color, equals(Colors.black87));
      expect(textField.style?.fontSize, equals(16));
    });

    testWidgets('should have correct decoration', (WidgetTester tester) async {
      // Act
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AppTextField(
              controller: controller,
              hintText: 'Enter message',
              onSubmitted: (_) {},
            ),
          ),
        ),
      );

      // Assert
      final container = tester.widget<Container>(find.byType(Container).first);
      final decoration = container.decoration as BoxDecoration;

      expect(decoration.borderRadius, equals(BorderRadius.circular(25)));
      expect(decoration.boxShadow, isNotNull);
      expect(decoration.boxShadow!.length, equals(1));
    });

    testWidgets('should have correct input decoration', (
      WidgetTester tester,
    ) async {
      // Act
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AppTextField(
              controller: controller,
              hintText: 'Enter message',
              onSubmitted: (_) {},
            ),
          ),
        ),
      );

      // Assert
      final textField = tester.widget<TextField>(find.byType(TextField));
      final inputDecoration = textField.decoration as InputDecoration;

      expect(inputDecoration.hintText, equals('Enter message'));
      expect(inputDecoration.border, equals(InputBorder.none));
      expect(
        inputDecoration.contentPadding,
        equals(const EdgeInsets.symmetric(horizontal: 20, vertical: 16)),
      );
    });

    testWidgets('should handle empty text submission', (
      WidgetTester tester,
    ) async {
      // Arrange
      bool onSubmittedCalled = false;

      // Act
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AppTextField(
              controller: controller,
              hintText: 'Enter message',
              onSubmitted: (text) {
                onSubmittedCalled = true;
              },
            ),
          ),
        ),
      );

      // Simulate pressing Enter key
      await tester.testTextInput.receiveAction(TextInputAction.send);
      await tester.pump();

      // Assert - onSubmitted may or may not be called with empty text
      // This test verifies the widget doesn't crash with empty text
      expect(find.byType(AppTextField), findsOneWidget);
    });

    testWidgets('should handle multiline text', (WidgetTester tester) async {
      // Arrange
      const multilineText = 'Line 1\nLine 2\nLine 3';

      // Act
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AppTextField(
              controller: controller,
              hintText: 'Enter message',
              onSubmitted: (_) {},
            ),
          ),
        ),
      );

      await tester.enterText(find.byType(TextField), multilineText);

      // Assert
      expect(find.text(multilineText), findsOneWidget);
    });

    testWidgets('should work with different hint texts', (
      WidgetTester tester,
    ) async {
      // Arrange
      const hintText1 = 'Enter your message here';
      const hintText2 = 'Type something';

      // Act & Assert - First hint
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AppTextField(
              controller: controller,
              hintText: hintText1,
              onSubmitted: (_) {},
            ),
          ),
        ),
      );
      expect(find.text(hintText1), findsOneWidget);

      // Act & Assert - Second hint
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AppTextField(
              controller: controller,
              hintText: hintText2,
              onSubmitted: (_) {},
            ),
          ),
        ),
      );
      expect(find.text(hintText2), findsOneWidget);
    });

    testWidgets('should maintain controller state', (
      WidgetTester tester,
    ) async {
      // Arrange
      const initialText = 'Initial text';

      // Act
      controller.text = initialText;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AppTextField(
              controller: controller,
              hintText: 'Enter message',
              onSubmitted: (_) {},
            ),
          ),
        ),
      );

      // Assert
      expect(find.text(initialText), findsOneWidget);
      expect(controller.text, equals(initialText));
    });
  });
}
