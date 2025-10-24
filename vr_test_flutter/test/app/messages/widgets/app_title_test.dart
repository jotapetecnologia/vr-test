import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vr_test_flutter/app/messages/widgets/app_title.dart';

void main() {
  group('AppTitle', () {
    testWidgets('should display correct text', (WidgetTester tester) async {
      // Arrange
      const titleText = 'Test Title';

      // Act
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: AppTitle(text: titleText)),
        ),
      );

      // Assert
      expect(find.text(titleText), findsOneWidget);
    });

    testWidgets('should have correct styling', (WidgetTester tester) async {
      // Arrange
      const titleText = 'Test Title';

      // Act
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: AppTitle(text: titleText)),
        ),
      );

      // Assert
      final textWidget = tester.widget<Text>(find.text(titleText));
      expect(textWidget.style?.fontSize, equals(24));
      expect(textWidget.style?.fontWeight, equals(FontWeight.bold));
      expect(textWidget.style?.color, equals(Colors.black87));
    });

    testWidgets('should have correct padding', (WidgetTester tester) async {
      // Arrange
      const titleText = 'Test Title';

      // Act
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: AppTitle(text: titleText)),
        ),
      );

      // Assert
      final paddingWidget = tester.widget<Padding>(find.byType(Padding));
      expect(paddingWidget.padding, equals(const EdgeInsets.only(bottom: 16)));
    });

    testWidgets('should work with different text lengths', (
      WidgetTester tester,
    ) async {
      // Arrange
      const shortText = 'Hi';
      const longText =
          'This is a very long title that should still be displayed correctly';

      // Act & Assert - Short text
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: AppTitle(text: shortText)),
        ),
      );
      expect(find.text(shortText), findsOneWidget);

      // Act & Assert - Long text
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: AppTitle(text: longText)),
        ),
      );
      expect(find.text(longText), findsOneWidget);
    });

    testWidgets('should work with special characters', (
      WidgetTester tester,
    ) async {
      // Arrange
      const specialText = 'Título com Acentos & Símbolos! @#\$%';

      // Act
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: AppTitle(text: specialText)),
        ),
      );

      // Assert
      expect(find.text(specialText), findsOneWidget);
    });

    testWidgets('should work with empty text', (WidgetTester tester) async {
      // Arrange
      const emptyText = '';

      // Act
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: AppTitle(text: emptyText)),
        ),
      );

      // Assert
      expect(find.text(emptyText), findsOneWidget);
    });

    testWidgets('should work with numbers', (WidgetTester tester) async {
      // Arrange
      const numberText = '123456789';

      // Act
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: AppTitle(text: numberText)),
        ),
      );

      // Assert
      expect(find.text(numberText), findsOneWidget);
    });

    testWidgets('should work with multiline text', (WidgetTester tester) async {
      // Arrange
      const multilineText = 'Line 1\nLine 2\nLine 3';

      // Act
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: AppTitle(text: multilineText)),
        ),
      );

      // Assert
      expect(find.text(multilineText), findsOneWidget);
    });

    testWidgets('should maintain consistent styling across different texts', (
      WidgetTester tester,
    ) async {
      // Arrange
      const text1 = 'Title 1';
      const text2 = 'Title 2';

      // Act & Assert - First text
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: AppTitle(text: text1)),
        ),
      );

      final textWidget1 = tester.widget<Text>(find.text(text1));
      expect(textWidget1.style?.fontSize, equals(24));
      expect(textWidget1.style?.fontWeight, equals(FontWeight.bold));
      expect(textWidget1.style?.color, equals(Colors.black87));

      // Act & Assert - Second text
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: AppTitle(text: text2)),
        ),
      );

      final textWidget2 = tester.widget<Text>(find.text(text2));
      expect(textWidget2.style?.fontSize, equals(24));
      expect(textWidget2.style?.fontWeight, equals(FontWeight.bold));
      expect(textWidget2.style?.color, equals(Colors.black87));
    });
  });
}
