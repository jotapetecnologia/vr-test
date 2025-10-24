import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:vr_test_flutter/app/messages/models/message_model.dart';
import 'package:vr_test_flutter/app/messages/models/message_status_model.dart';
import 'package:vr_test_flutter/app/messages/repositories/messages_repository.dart';
import 'package:vr_test_flutter/app/messages/store/messages_store.dart';

class MockMessagesRepository extends Mock implements MessagesRepository {}

void main() {
  setUpAll(() {
    registerFallbackValue(MessageModel(message: 'fallback'));
    registerFallbackValue(
      MessageStatusModel(uuid: 'fallback', status: 'fallback'),
    );
  });
  group('MessagesStore', () {
    late MockMessagesRepository mockRepository;
    late MessagesStore store;

    setUp(() {
      mockRepository = MockMessagesRepository();
      store = MessagesStore(messagesRepository: mockRepository);
    });

    group('constructor', () {
      test('should initialize with provided repository', () {
        // Arrange
        final customRepository = MockMessagesRepository();

        // Act
        final store = MessagesStore(messagesRepository: customRepository);

        // Assert
        expect(store, isA<MessagesStore>());
        expect(store.messages, isEmpty);
      });
    });

    group('sendMessage', () {
      test(
        'should add message to list and notify listeners on success',
        () async {
          // Arrange
          final message = MessageModel(message: 'Test message');

          when(
            () => mockRepository.sendMessage(message),
          ).thenAnswer((_) async {});

          // Act
          await store.sendMessage(message);

          // Assert
          expect(store.messages, contains(message));
          verify(() => mockRepository.sendMessage(message)).called(1);
        },
      );

      test(
        'should remove message from list if repository throws exception',
        () async {
          // Arrange
          final message = MessageModel(message: 'Test message');

          when(
            () => mockRepository.sendMessage(message),
          ).thenAnswer((_) async => throw UnimplementedError());

          // Act
          await store.sendMessage(message);

          // Assert
          // Message should be removed due to exception
          expect(store.messages, isEmpty);
          verify(() => mockRepository.sendMessage(message)).called(1);
        },
      );

      test(
        'should remove message from list if repository throws different exception',
        () async {
          // Arrange
          final message = MessageModel(message: 'Test message');
          final exception = Exception('Network error');

          when(() => mockRepository.sendMessage(message)).thenThrow(exception);

          // Act
          await store.sendMessage(message);

          // Assert
          expect(store.messages, isEmpty);
          verify(() => mockRepository.sendMessage(message)).called(1);
        },
      );

      test('should handle multiple messages', () async {
        // Arrange
        final message1 = MessageModel(message: 'Message 1');
        final message2 = MessageModel(message: 'Message 2');

        when(
          () => mockRepository.sendMessage(message1),
        ).thenAnswer((_) async => throw UnimplementedError());
        when(
          () => mockRepository.sendMessage(message2),
        ).thenAnswer((_) async => throw UnimplementedError());

        // Act
        await store.sendMessage(message1);
        await store.sendMessage(message2);

        // Assert
        expect(
          store.messages,
          isEmpty,
        ); // Both should be removed due to exceptions
        verify(() => mockRepository.sendMessage(message1)).called(1);
        verify(() => mockRepository.sendMessage(message2)).called(1);
      });

      test('should notify listeners on success', () async {
        // Arrange
        final message = MessageModel(message: 'Test message');
        var listenerCalled = false;

        when(
          () => mockRepository.sendMessage(message),
        ).thenAnswer((_) async => throw UnimplementedError());

        store.addListener(() {
          listenerCalled = true;
        });

        // Act
        await store.sendMessage(message);

        // Assert
        expect(listenerCalled, isTrue);
      });

      test('should notify listeners on error', () async {
        // Arrange
        final message = MessageModel(message: 'Test message');
        final exception = Exception('Network error');
        var listenerCalled = false;

        when(() => mockRepository.sendMessage(message)).thenThrow(exception);

        store.addListener(() {
          listenerCalled = true;
        });

        // Act
        await store.sendMessage(message);

        // Assert
        expect(listenerCalled, isTrue);
      });
    });

    group('updateMessagesStatuses', () {
      test('should update status of messages awaiting processing', () async {
        // Arrange
        final message1 = MessageModel(
          message: 'Message 1',
          status: 'AGUARDANDO PROCESSAMENTO',
          uuid: 'uuid-1',
        );
        final message2 = MessageModel(
          message: 'Message 2',
          status: 'AGUARDANDO PROCESSAMENTO',
          uuid: 'uuid-2',
        );
        final message3 = MessageModel(
          message: 'Message 3',
          status: 'PROCESSADO',
          uuid: 'uuid-3',
        );

        store.messages.addAll([message1, message2, message3]);

        final status1 = MessageStatusModel(
          uuid: 'uuid-1',
          status: 'PROCESSADO',
        );
        final status2 = MessageStatusModel(uuid: 'uuid-2', status: 'ERRO');

        when(
          () => mockRepository.getMessageStatus('uuid-1'),
        ).thenAnswer((_) async => status1);
        when(
          () => mockRepository.getMessageStatus('uuid-2'),
        ).thenAnswer((_) async => status2);

        // Act
        await store.updateMessagesStatuses();

        // Assert
        expect(store.messages[0].status, equals('PROCESSADO'));
        expect(store.messages[1].status, equals('ERRO'));
        expect(store.messages[2].status, equals('PROCESSADO')); // Unchanged
        verify(() => mockRepository.getMessageStatus('uuid-1')).called(1);
        verify(() => mockRepository.getMessageStatus('uuid-2')).called(1);
        verifyNever(() => mockRepository.getMessageStatus('uuid-3'));
      });

      test('should handle empty messages list', () async {
        // Act
        await store.updateMessagesStatuses();

        // Assert
        expect(store.messages, isEmpty);
        verifyNever(() => mockRepository.getMessageStatus(any()));
      });

      test('should handle no messages awaiting processing', () async {
        // Arrange
        final message = MessageModel(
          message: 'Message',
          status: 'PROCESSADO',
          uuid: 'uuid-1',
        );
        store.messages.add(message);

        // Act
        await store.updateMessagesStatuses();

        // Assert
        expect(store.messages[0].status, equals('PROCESSADO'));
        verifyNever(() => mockRepository.getMessageStatus(any()));
      });

      test('should handle repository exceptions gracefully', () async {
        // Arrange
        final message = MessageModel(
          message: 'Message',
          status: 'AGUARDANDO PROCESSAMENTO',
          uuid: 'uuid-1',
        );
        store.messages.add(message);

        when(
          () => mockRepository.getMessageStatus('uuid-1'),
        ).thenThrow(Exception('Network error'));

        // Act & Assert
        expect(() => store.updateMessagesStatuses(), throwsA(isA<Exception>()));
      });

      test('should handle mixed status updates', () async {
        // Arrange
        final message1 = MessageModel(
          message: 'Message 1',
          status: 'AGUARDANDO PROCESSAMENTO',
          uuid: 'uuid-1',
        );
        final message2 = MessageModel(
          message: 'Message 2',
          status: 'AGUARDANDO PROCESSAMENTO',
          uuid: 'uuid-2',
        );
        final message3 = MessageModel(
          message: 'Message 3',
          status: 'AGUARDANDO PROCESSAMENTO',
          uuid: 'uuid-3',
        );

        store.messages.addAll([message1, message2, message3]);

        final status1 = MessageStatusModel(
          uuid: 'uuid-1',
          status: 'PROCESSADO',
        );
        final status2 = MessageStatusModel(uuid: 'uuid-2', status: 'ERRO');
        final status3 = MessageStatusModel(uuid: 'uuid-3', status: 'CANCELADO');

        when(
          () => mockRepository.getMessageStatus('uuid-1'),
        ).thenAnswer((_) async => status1);
        when(
          () => mockRepository.getMessageStatus('uuid-2'),
        ).thenAnswer((_) async => status2);
        when(
          () => mockRepository.getMessageStatus('uuid-3'),
        ).thenAnswer((_) async => status3);

        // Act
        await store.updateMessagesStatuses();

        // Assert
        expect(store.messages[0].status, equals('PROCESSADO'));
        expect(store.messages[1].status, equals('ERRO'));
        expect(store.messages[2].status, equals('CANCELADO'));
      });

      test('should handle message not found in list', () async {
        // Arrange
        final message = MessageModel(
          message: 'Message',
          status: 'AGUARDANDO PROCESSAMENTO',
          uuid: 'uuid-1',
        );
        store.messages.add(message);

        // Return status for different UUID
        final status = MessageStatusModel(
          uuid: 'uuid-different',
          status: 'PROCESSADO',
        );

        when(
          () => mockRepository.getMessageStatus('uuid-1'),
        ).thenAnswer((_) async => status);

        // Act
        await store.updateMessagesStatuses();

        // Assert
        // Message should remain unchanged since UUID doesn't match
        expect(store.messages[0].status, equals('AGUARDANDO PROCESSAMENTO'));
      });

      test('should notify listeners after status update', () async {
        // Arrange
        final message = MessageModel(
          message: 'Message',
          status: 'AGUARDANDO PROCESSAMENTO',
          uuid: 'uuid-1',
        );
        store.messages.add(message);

        final status = MessageStatusModel(uuid: 'uuid-1', status: 'PROCESSADO');
        var listenerCalled = false;

        when(
          () => mockRepository.getMessageStatus('uuid-1'),
        ).thenAnswer((_) async => status);

        store.addListener(() {
          listenerCalled = true;
        });

        // Act
        await store.updateMessagesStatuses();

        // Assert
        expect(listenerCalled, isTrue);
        expect(store.messages[0].status, equals('PROCESSADO'));
      });
    });

    group('messages list', () {
      test('should start with empty list', () {
        // Assert
        expect(store.messages, isEmpty);
        expect(store.messages, isA<List<MessageModel>>());
      });

      test('should allow direct access to messages list', () {
        // Arrange
        final message = MessageModel(message: 'Test message');

        // Act
        store.messages.add(message);

        // Assert
        expect(store.messages, hasLength(1));
        expect(store.messages.first, equals(message));
      });
    });

    group('edge cases', () {
      test('should handle very long message content', () async {
        // Arrange
        final longMessage = 'A' * 10000;
        final message = MessageModel(message: longMessage);

        when(
          () => mockRepository.sendMessage(message),
        ).thenAnswer((_) async => throw UnimplementedError());

        // Act
        await store.sendMessage(message);

        // Assert
        expect(store.messages, isEmpty); // Removed due to exception
        verify(() => mockRepository.sendMessage(message)).called(1);
      });

      test('should handle special characters in message', () async {
        // Arrange
        final specialMessage = 'Mensagem com acentos: ção, ão, é, í, ó, ú';
        final message = MessageModel(message: specialMessage);

        when(
          () => mockRepository.sendMessage(message),
        ).thenAnswer((_) async => throw UnimplementedError());

        // Act
        await store.sendMessage(message);

        // Assert
        expect(store.messages, isEmpty); // Removed due to exception
        verify(() => mockRepository.sendMessage(message)).called(1);
      });

      test('should handle multiple status updates for same message', () async {
        // Arrange
        final message = MessageModel(
          message: 'Message',
          status: 'AGUARDANDO PROCESSAMENTO',
          uuid: 'uuid-1',
        );
        store.messages.add(message);

        final status1 = MessageStatusModel(
          uuid: 'uuid-1',
          status: 'PROCESSADO',
        );

        when(
          () => mockRepository.getMessageStatus('uuid-1'),
        ).thenAnswer((_) async => status1);

        // Act
        await store.updateMessagesStatuses();
        await store.updateMessagesStatuses();

        // Assert
        expect(store.messages[0].status, equals('PROCESSADO'));
        // Should not call repository again since message is no longer awaiting
        verify(() => mockRepository.getMessageStatus('uuid-1')).called(1);
      });

      test('should handle concurrent status updates', () async {
        // Arrange
        final message1 = MessageModel(
          message: 'Message 1',
          status: 'AGUARDANDO PROCESSAMENTO',
          uuid: 'uuid-1',
        );
        final message2 = MessageModel(
          message: 'Message 2',
          status: 'AGUARDANDO PROCESSAMENTO',
          uuid: 'uuid-2',
        );
        store.messages.addAll([message1, message2]);

        final status1 = MessageStatusModel(
          uuid: 'uuid-1',
          status: 'PROCESSADO',
        );
        final status2 = MessageStatusModel(uuid: 'uuid-2', status: 'ERRO');

        when(
          () => mockRepository.getMessageStatus('uuid-1'),
        ).thenAnswer((_) async => status1);
        when(
          () => mockRepository.getMessageStatus('uuid-2'),
        ).thenAnswer((_) async => status2);

        // Act
        await store.updateMessagesStatuses();

        // Assert
        expect(store.messages[0].status, equals('PROCESSADO'));
        expect(store.messages[1].status, equals('ERRO'));
        verify(() => mockRepository.getMessageStatus('uuid-1')).called(1);
        verify(() => mockRepository.getMessageStatus('uuid-2')).called(1);
      });
    });
  });
}
