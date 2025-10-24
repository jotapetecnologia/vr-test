import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:dio/dio.dart';
import 'package:vr_test_flutter/app/messages/models/message_model.dart';
import 'package:vr_test_flutter/app/messages/repositories/messages_repository.dart';

class MockDio extends Mock implements Dio {}

void main() {
  setUpAll(() {
    registerFallbackValue(RequestOptions(path: '/'));
  });

  group('MessagesRepository', () {
    late MockDio mockDio;
    late MessagesRepositoryImpl repository;

    setUp(() {
      mockDio = MockDio();
      repository = MessagesRepositoryImpl(dio: mockDio);
    });

    group('sendMessage', () {
      test('should call post with correct endpoint and data', () async {
        // Arrange
        final message = MessageModel(
          message: 'Test message',
          status: 'AGUARDANDO PROCESSAMENTO',
          uuid: 'test-uuid-123',
        );
        final expectedData = {
          'uuid': 'test-uuid-123',
          'message': 'Test message',
        };

        when(
          () => mockDio.post('/api/messages', data: expectedData),
        ).thenAnswer((_) async => throw UnimplementedError());

        // Act & Assert
        expect(
          () => repository.sendMessage(message),
          throwsA(isA<UnimplementedError>()),
        );
        verify(
          () => mockDio.post('/api/messages', data: expectedData),
        ).called(1);
      });

      test('should handle different message statuses', () async {
        // Arrange
        final message = MessageModel(
          message: 'Test message',
          status: 'PROCESSADO',
          uuid: 'test-uuid-456',
        );
        final expectedData = {
          'uuid': 'test-uuid-456',
          'message': 'Test message',
        };

        when(
          () => mockDio.post('/api/messages', data: expectedData),
        ).thenAnswer((_) async => throw UnimplementedError());

        // Act & Assert
        expect(
          () => repository.sendMessage(message),
          throwsA(isA<UnimplementedError>()),
        );
        verify(
          () => mockDio.post('/api/messages', data: expectedData),
        ).called(1);
      });

      test('should propagate Dio exceptions', () async {
        // Arrange
        final message = MessageModel(message: 'Test message');
        final exception = DioException(
          requestOptions: RequestOptions(path: '/api/notificar'),
          error: 'Network error',
        );

        when(
          () => mockDio.post(any(), data: any(named: 'data')),
        ).thenThrow(exception);

        // Act & Assert
        expect(
          () => repository.sendMessage(message),
          throwsA(isA<DioException>()),
        );
      });

      test('should handle empty message', () async {
        // Arrange
        final message = MessageModel(message: '');

        when(
          () => mockDio.post('/api/messages', data: any(named: 'data')),
        ).thenAnswer((_) async => throw UnimplementedError());

        // Act & Assert
        expect(
          () => repository.sendMessage(message),
          throwsA(isA<UnimplementedError>()),
        );
        verify(
          () => mockDio.post('/api/messages', data: any(named: 'data')),
        ).called(1);
      });
    });

    group('getMessageStatus', () {
      test('should return MessageStatusModel when request succeeds', () async {
        // Arrange
        const messageId = 'test-uuid-123';
        const expectedEndpoint = '/api/messages/status/test-uuid-123';
        final responseData = {'mensagemId': messageId, 'status': 'PROCESSADO'};
        final response = Response(
          data: responseData,
          requestOptions: RequestOptions(path: expectedEndpoint),
        );

        when(
          () => mockDio.get(expectedEndpoint),
        ).thenAnswer((_) async => response);

        // Act
        final result = await repository.getMessageStatus(messageId);

        // Assert
        expect(result.uuid, equals(messageId));
        expect(result.status, equals('PROCESSADO'));
        verify(() => mockDio.get(expectedEndpoint)).called(1);
      });

      test('should call get with correct endpoint', () async {
        // Arrange
        const messageId = 'test-uuid-123';
        const expectedEndpoint = '/api/messages/status/test-uuid-123';

        when(
          () => mockDio.get(expectedEndpoint),
        ).thenAnswer((_) async => throw UnimplementedError());

        // Act & Assert
        expect(
          () => repository.getMessageStatus(messageId),
          throwsA(isA<UnimplementedError>()),
        );
        verify(() => mockDio.get(expectedEndpoint)).called(1);
      });

      test('should handle different status responses', () async {
        // Arrange
        const messageId = 'test-uuid-456';
        const expectedEndpoint = '/api/messages/status/test-uuid-456';
        final responseData = {'mensagemId': messageId, 'status': 'ERRO'};
        final response = Response(
          data: responseData,
          requestOptions: RequestOptions(path: expectedEndpoint),
        );

        when(
          () => mockDio.get(expectedEndpoint),
        ).thenAnswer((_) async => response);

        // Act
        final result = await repository.getMessageStatus(messageId);

        // Assert
        expect(result.uuid, equals(messageId));
        expect(result.status, equals('ERRO'));
        verify(() => mockDio.get(expectedEndpoint)).called(1);
      });

      test('should handle different message IDs', () async {
        // Arrange
        const messageId1 = 'uuid-123';
        const messageId2 = 'uuid-456';
        final responseData1 = {
          'mensagemId': messageId1,
          'status': 'PROCESSADO',
        };
        final responseData2 = {
          'mensagemId': messageId2,
          'status': 'AGUARDANDO PROCESSAMENTO',
        };
        final response1 = Response(
          data: responseData1,
          requestOptions: RequestOptions(
            path: '/api/messages/status/$messageId1',
          ),
        );
        final response2 = Response(
          data: responseData2,
          requestOptions: RequestOptions(
            path: '/api/messages/status/$messageId2',
          ),
        );

        when(
          () => mockDio.get('/api/messages/status/$messageId1'),
        ).thenAnswer((_) async => response1);
        when(
          () => mockDio.get('/api/messages/status/$messageId2'),
        ).thenAnswer((_) async => response2);

        // Act
        final result1 = await repository.getMessageStatus(messageId1);
        final result2 = await repository.getMessageStatus(messageId2);

        // Assert
        expect(result1.uuid, equals(messageId1));
        expect(result1.status, equals('PROCESSADO'));
        expect(result2.uuid, equals(messageId2));
        expect(result2.status, equals('AGUARDANDO PROCESSAMENTO'));
      });

      test('should handle malformed response data', () async {
        // Arrange
        const messageId = 'test-uuid-123';
        final response = Response(
          data: 'invalid data',
          requestOptions: RequestOptions(
            path: '/api/messages/status/$messageId',
          ),
        );

        when(
          () => mockDio.get('/api/messages/status/$messageId'),
        ).thenAnswer((_) async => response);

        // Act & Assert
        expect(
          () => repository.getMessageStatus(messageId),
          throwsA(isA<TypeError>()),
        );
      });

      test('should handle null response data', () async {
        // Arrange
        const messageId = 'test-uuid-123';
        final response = Response(
          data: null,
          requestOptions: RequestOptions(
            path: '/api/messages/status/$messageId',
          ),
        );

        when(
          () => mockDio.get('/api/messages/status/$messageId'),
        ).thenAnswer((_) async => response);

        // Act & Assert
        expect(
          () => repository.getMessageStatus(messageId),
          throwsA(isA<TypeError>()),
        );
      });

      test('should handle response with missing mensagemId', () async {
        // Arrange
        const messageId = 'test-uuid-123';
        final responseData = {'status': 'PROCESSADO'};
        final response = Response(
          data: responseData,
          requestOptions: RequestOptions(
            path: '/api/messages/status/$messageId',
          ),
        );

        when(
          () => mockDio.get('/api/messages/status/$messageId'),
        ).thenAnswer((_) async => response);

        // Act & Assert
        expect(
          () => repository.getMessageStatus(messageId),
          throwsA(isA<TypeError>()),
        );
      });

      test('should handle response with missing status', () async {
        // Arrange
        const messageId = 'test-uuid-123';
        final responseData = {'mensagemId': messageId};
        final response = Response(
          data: responseData,
          requestOptions: RequestOptions(
            path: '/api/messages/status/$messageId',
          ),
        );

        when(
          () => mockDio.get('/api/messages/status/$messageId'),
        ).thenAnswer((_) async => response);

        // Act & Assert
        expect(
          () => repository.getMessageStatus(messageId),
          throwsA(isA<TypeError>()),
        );
      });

      test('should propagate Dio exceptions', () async {
        // Arrange
        const messageId = 'test-uuid-123';
        final exception = DioException(
          requestOptions: RequestOptions(
            path: '/api/messages/status/$messageId',
          ),
          error: 'Network error',
        );

        when(() => mockDio.get(any())).thenThrow(exception);

        // Act & Assert
        expect(
          () => repository.getMessageStatus(messageId),
          throwsA(isA<DioException>()),
        );
      });
    });

    group('constructor', () {
      test('should initialize with provided Dio', () {
        // Arrange
        final customDio = MockDio();

        // Act
        final repository = MessagesRepositoryImpl(dio: customDio);

        // Assert
        expect(repository, isA<MessagesRepositoryImpl>());
      });
    });

    group('interface compliance', () {
      test('should implement MessagesRepository interface', () {
        // Arrange
        final repository = MessagesRepositoryImpl(dio: mockDio);

        // Assert
        expect(repository, isA<MessagesRepository>());
      });
    });

    group('edge cases', () {
      test('should handle very long message content', () async {
        // Arrange
        final longMessage = 'A' * 10000;
        final message = MessageModel(message: longMessage);

        when(
          () => mockDio.post('/api/messages', data: any(named: 'data')),
        ).thenAnswer((_) async => throw UnimplementedError());

        // Act & Assert
        expect(
          () => repository.sendMessage(message),
          throwsA(isA<UnimplementedError>()),
        );
        verify(
          () => mockDio.post('/api/messages', data: any(named: 'data')),
        ).called(1);
      });

      test('should handle special characters in message', () async {
        // Arrange
        final specialMessage = 'Mensagem com acentos: ção, ão, é, í, ó, ú';
        final message = MessageModel(message: specialMessage);

        when(
          () => mockDio.post('/api/messages', data: any(named: 'data')),
        ).thenAnswer((_) async => throw UnimplementedError());

        // Act & Assert
        expect(
          () => repository.sendMessage(message),
          throwsA(isA<UnimplementedError>()),
        );
        verify(
          () => mockDio.post('/api/messages', data: any(named: 'data')),
        ).called(1);
      });

      test('should handle special characters in messageId', () async {
        // Arrange
        const messageId = 'test-uuid-with-special-chars-123!@#';

        when(
          () => mockDio.get('/api/messages/status/$messageId'),
        ).thenAnswer((_) async => throw UnimplementedError());

        // Act & Assert
        expect(
          () => repository.getMessageStatus(messageId),
          throwsA(isA<UnimplementedError>()),
        );
      });
    });
  });
}
