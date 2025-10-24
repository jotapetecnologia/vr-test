import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vr_test_flutter/app/messages/models/message_model.dart';
import 'package:vr_test_flutter/app/messages/widgets/message_list_tile.dart';
import 'package:vr_test_flutter/app/shared/app_colors.dart';

void main() {
  group('AppListTile', () {
    testWidgets('should display message UUID', (WidgetTester tester) async {
      // Arrange
      final message = MessageModel(
        uuid: 'test-uuid-123',
        message: 'Test message',
        status: 'AGUARDANDO_PROCESSAMENTO',
      );

      // Act
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: AppListTile(message: message)),
        ),
      );

      // Assert
      expect(find.text('test-uuid-123'), findsOneWidget);
    });

    testWidgets('should display message content', (WidgetTester tester) async {
      // Arrange
      final message = MessageModel(
        uuid: 'test-uuid-123',
        message: 'Test message content',
        status: 'AGUARDANDO_PROCESSAMENTO',
      );

      // Act
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: AppListTile(message: message)),
        ),
      );

      // Assert
      expect(find.text('Test message content'), findsOneWidget);
    });

    testWidgets('should display message status', (WidgetTester tester) async {
      // Arrange
      final message = MessageModel(
        uuid: 'test-uuid-123',
        message: 'Test message',
        status: 'PROCESSADO_SUCESSO',
      );

      // Act
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: AppListTile(message: message)),
        ),
      );

      // Assert
      expect(find.text('PROCESSADO_SUCESSO'), findsOneWidget);
    });

    testWidgets('should have correct styling for UUID', (
      WidgetTester tester,
    ) async {
      // Arrange
      final message = MessageModel(
        uuid: 'test-uuid-123',
        message: 'Test message',
        status: 'AGUARDANDO_PROCESSAMENTO',
      );

      // Act
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: AppListTile(message: message)),
        ),
      );

      // Assert
      final uuidText = tester.widget<Text>(find.text('test-uuid-123'));
      expect(uuidText.style?.fontSize, equals(12));
      expect(uuidText.style?.color, equals(Colors.black54));
      expect(uuidText.style?.fontWeight, equals(FontWeight.w500));
    });

    testWidgets('should have correct styling for message content', (
      WidgetTester tester,
    ) async {
      // Arrange
      final message = MessageModel(
        uuid: 'test-uuid-123',
        message: 'Test message',
        status: 'AGUARDANDO_PROCESSAMENTO',
      );

      // Act
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: AppListTile(message: message)),
        ),
      );

      // Assert
      final messageText = tester.widget<Text>(find.text('Test message'));
      expect(messageText.style?.fontSize, equals(16));
      expect(messageText.style?.color, equals(Colors.black87));
      expect(messageText.style?.fontWeight, equals(FontWeight.w500));
    });

    testWidgets('should have correct container decoration', (
      WidgetTester tester,
    ) async {
      // Arrange
      final message = MessageModel(
        uuid: 'test-uuid-123',
        message: 'Test message',
        status: 'AGUARDANDO_PROCESSAMENTO',
      );

      // Act
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: AppListTile(message: message)),
        ),
      );

      // Assert
      final container = tester.widget<Container>(find.byType(Container).first);
      final decoration = container.decoration as BoxDecoration;

      expect(decoration.color, equals(Colors.white));
      expect(decoration.borderRadius, equals(BorderRadius.circular(12)));
      expect(decoration.border, isNotNull);
    });

    testWidgets('should have correct margin and padding', (
      WidgetTester tester,
    ) async {
      // Arrange
      final message = MessageModel(
        uuid: 'test-uuid-123',
        message: 'Test message',
        status: 'AGUARDANDO_PROCESSAMENTO',
      );

      // Act
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: AppListTile(message: message)),
        ),
      );

      // Assert
      final container = tester.widget<Container>(find.byType(Container).first);
      expect(container.margin, equals(const EdgeInsets.only(bottom: 8)));
      expect(container.padding, equals(const EdgeInsets.all(16)));
    });

    group('Status color handling', () {
      testWidgets(
        'should use correct color for AGUARDANDO_PROCESSAMENTO status',
        (WidgetTester tester) async {
          // Arrange
          final message = MessageModel(
            uuid: 'test-uuid-123',
            message: 'Test message',
            status: 'AGUARDANDO_PROCESSAMENTO',
          );

          // Act
          await tester.pumpWidget(
            MaterialApp(
              home: Scaffold(body: AppListTile(message: message)),
            ),
          );

          // Assert
          final statusContainer = tester.widget<Container>(
            find
                .descendant(
                  of: find.byType(AppListTile),
                  matching: find.byType(Container),
                )
                .last,
          );
          final decoration = statusContainer.decoration as BoxDecoration;
          expect(
            decoration.color,
            equals(AppColors.statusAwaiting.withValues(alpha: 0.1)),
          );
        },
      );

      testWidgets('should use correct color for PROCESSADO_SUCESSO status', (
        WidgetTester tester,
      ) async {
        // Arrange
        final message = MessageModel(
          uuid: 'test-uuid-123',
          message: 'Test message',
          status: 'PROCESSADO_SUCESSO',
        );

        // Act
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(body: AppListTile(message: message)),
          ),
        );

        // Assert
        final statusContainer = tester.widget<Container>(
          find
              .descendant(
                of: find.byType(AppListTile),
                matching: find.byType(Container),
              )
              .last,
        );
        final decoration = statusContainer.decoration as BoxDecoration;
        expect(
          decoration.color,
          equals(AppColors.statusSuccess.withValues(alpha: 0.1)),
        );
      });

      testWidgets('should use correct color for FALHA_PROCESSAMENTO status', (
        WidgetTester tester,
      ) async {
        // Arrange
        final message = MessageModel(
          uuid: 'test-uuid-123',
          message: 'Test message',
          status: 'FALHA_PROCESSAMENTO',
        );

        // Act
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(body: AppListTile(message: message)),
          ),
        );

        // Assert
        final statusContainer = tester.widget<Container>(
          find
              .descendant(
                of: find.byType(AppListTile),
                matching: find.byType(Container),
              )
              .last,
        );
        final decoration = statusContainer.decoration as BoxDecoration;
        expect(
          decoration.color,
          equals(AppColors.statusError.withValues(alpha: 0.1)),
        );
      });

      testWidgets('should use default color for unknown status', (
        WidgetTester tester,
      ) async {
        // Arrange
        final message = MessageModel(
          uuid: 'test-uuid-123',
          message: 'Test message',
          status: 'UNKNOWN_STATUS',
        );

        // Act
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(body: AppListTile(message: message)),
          ),
        );

        // Assert
        final statusContainer = tester.widget<Container>(
          find
              .descendant(
                of: find.byType(AppListTile),
                matching: find.byType(Container),
              )
              .last,
        );
        final decoration = statusContainer.decoration as BoxDecoration;
        expect(
          decoration.color,
          equals(AppColors.statusAwaiting.withValues(alpha: 0.1)),
        );
      });
    });

    testWidgets('should handle long message content', (
      WidgetTester tester,
    ) async {
      // Arrange
      const longMessage =
          'This is a very long message that should be displayed correctly in the list tile without any issues or overflow problems';
      final message = MessageModel(
        uuid: 'test-uuid-123',
        message: longMessage,
        status: 'AGUARDANDO_PROCESSAMENTO',
      );

      // Act
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: AppListTile(message: message)),
        ),
      );

      // Assert
      expect(find.text(longMessage), findsOneWidget);
    });

    testWidgets('should handle special characters in message', (
      WidgetTester tester,
    ) async {
      // Arrange
      const specialMessage =
          'Mensagem com acentos: ção, ão, é, í, ó, ú! @#\$%^&*()';
      final message = MessageModel(
        uuid: 'test-uuid-123',
        message: specialMessage,
        status: 'AGUARDANDO_PROCESSAMENTO',
      );

      // Act
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: AppListTile(message: message)),
        ),
      );

      // Assert
      expect(find.text(specialMessage), findsOneWidget);
    });

    testWidgets('should handle different UUID formats', (
      WidgetTester tester,
    ) async {
      // Arrange
      const uuid1 = '123e4567-e89b-12d3-a456-426614174000';
      const uuid2 = 'simple-uuid-123';
      const uuid3 = 'UUID_WITH_UNDERSCORES';

      // Act & Assert - First UUID
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AppListTile(
              message: MessageModel(
                uuid: uuid1,
                message: 'Test message',
                status: 'AGUARDANDO_PROCESSAMENTO',
              ),
            ),
          ),
        ),
      );
      expect(find.text(uuid1), findsOneWidget);

      // Act & Assert - Second UUID
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AppListTile(
              message: MessageModel(
                uuid: uuid2,
                message: 'Test message',
                status: 'AGUARDANDO_PROCESSAMENTO',
              ),
            ),
          ),
        ),
      );
      expect(find.text(uuid2), findsOneWidget);

      // Act & Assert - Third UUID
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AppListTile(
              message: MessageModel(
                uuid: uuid3,
                message: 'Test message',
                status: 'AGUARDANDO_PROCESSAMENTO',
              ),
            ),
          ),
        ),
      );
      expect(find.text(uuid3), findsOneWidget);
    });
  });
}
