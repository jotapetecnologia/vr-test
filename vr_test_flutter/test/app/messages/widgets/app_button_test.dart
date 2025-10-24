import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vr_test_flutter/app/messages/widgets/app_button.dart';

void main() {
  group('AppButton', () {
    testWidgets('should display correct text', (WidgetTester tester) async {
      // Arrange
      const buttonText = 'Test Button';

      // Act
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AppButton(text: buttonText, onPressed: () {}),
          ),
        ),
      );

      // Assert
      expect(find.text(buttonText), findsOneWidget);
    });

    testWidgets('should call onPressed when tapped', (
      WidgetTester tester,
    ) async {
      // Arrange
      bool onPressedCalled = false;

      // Act
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AppButton(
              text: 'Test Button',
              onPressed: () => onPressedCalled = true,
            ),
          ),
        ),
      );

      await tester.tap(find.byType(AppButton));
      await tester.pump();

      // Assert
      expect(onPressedCalled, isTrue);
    });

    testWidgets('should have correct styling', (WidgetTester tester) async {
      // Arrange
      const buttonText = 'Test Button';

      // Act
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AppButton(text: buttonText, onPressed: () {}),
          ),
        ),
      );

      // Assert
      final textWidget = tester.widget<Text>(find.text(buttonText));
      expect(textWidget.style?.color, equals(Colors.white));
      expect(textWidget.style?.fontWeight, equals(FontWeight.bold));
      expect(textWidget.style?.fontSize, equals(16));
    });

    testWidgets('should have correct container decoration', (
      WidgetTester tester,
    ) async {
      // Act
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AppButton(text: 'Test Button', onPressed: () {}),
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

    testWidgets('should have correct padding', (WidgetTester tester) async {
      // Act
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AppButton(text: 'Test Button', onPressed: () {}),
          ),
        ),
      );

      // Assert
      final container = tester.widget<Container>(find.byType(Container).last);
      expect(
        container.padding,
        equals(const EdgeInsets.symmetric(horizontal: 24, vertical: 12)),
      );
    });

    testWidgets('should handle multiple taps', (WidgetTester tester) async {
      // Arrange
      int tapCount = 0;

      // Act
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AppButton(text: 'Test Button', onPressed: () => tapCount++),
          ),
        ),
      );

      // Tap multiple times
      await tester.tap(find.byType(AppButton));
      await tester.tap(find.byType(AppButton));
      await tester.tap(find.byType(AppButton));
      await tester.pump();

      // Assert
      expect(tapCount, equals(3));
    });

    testWidgets('should work with different text lengths', (
      WidgetTester tester,
    ) async {
      // Arrange
      const shortText = 'OK';
      const longText =
          'This is a very long button text that should still work correctly';

      // Act & Assert - Short text
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AppButton(text: shortText, onPressed: () {}),
          ),
        ),
      );
      expect(find.text(shortText), findsOneWidget);

      // Act & Assert - Long text
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AppButton(text: longText, onPressed: () {}),
          ),
        ),
      );
      expect(find.text(longText), findsOneWidget);
    });
  });
}
