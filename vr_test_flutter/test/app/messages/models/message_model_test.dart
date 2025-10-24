import 'package:flutter_test/flutter_test.dart';
import 'package:vr_test_flutter/app/messages/models/message_model.dart';

void main() {
  group('MessageModel', () {
    test('should create instance with default values', () {
      // Arrange
      const message = 'Teste de mensagem';

      // Act
      final messageModel = MessageModel(message: message);

      // Assert
      expect(messageModel.message, equals(message));
      expect(messageModel.status, equals('AGUARDANDO PROCESSAMENTO'));
      expect(messageModel.uuid, isNotEmpty);
    });

    test('should create instance with custom UUID', () {
      // Arrange
      const message = 'Teste de mensagem';
      const customUuid = 'custom-uuid-123';

      // Act
      final messageModel = MessageModel(message: message, uuid: customUuid);

      // Assert
      expect(messageModel.uuid, equals(customUuid));
      expect(messageModel.message, equals(message));
      expect(messageModel.status, equals('AGUARDANDO PROCESSAMENTO'));
    });

    test('should create instance with custom status', () {
      // Arrange
      const message = 'Teste de mensagem';
      const customStatus = 'PROCESSADO';

      // Act
      final messageModel = MessageModel(message: message, status: customStatus);

      // Assert
      expect(messageModel.status, equals(customStatus));
      expect(messageModel.message, equals(message));
      expect(messageModel.uuid, isNotEmpty);
    });

    test('setStatus should return same instance when status is equal', () {
      // Arrange
      const message = 'Teste de mensagem';
      const status = 'AGUARDANDO PROCESSAMENTO';
      final messageModel = MessageModel(message: message, status: status);

      // Act
      final result = messageModel.setStatus(status: status);

      // Assert
      expect(result, same(messageModel));
    });

    test('setStatus should create new instance when status is different', () {
      // Arrange
      const message = 'Teste de mensagem';
      const originalStatus = 'AGUARDANDO PROCESSAMENTO';
      const newStatus = 'PROCESSADO';
      final messageModel = MessageModel(
        message: message,
        status: originalStatus,
      );

      // Act
      final result = messageModel.setStatus(status: newStatus);

      // Assert
      expect(result, isNot(same(messageModel)));
      expect(result.status, equals(newStatus));
      expect(result.message, equals(message));
      expect(result.uuid, equals(messageModel.uuid));
    });

    test('toJson should return map with correct structure', () {
      // Arrange
      const message = 'Teste de mensagem';
      const status = 'PROCESSADO';
      const uuid = 'test-uuid-123';
      final messageModel = MessageModel(
        message: message,
        status: status,
        uuid: uuid,
      );

      // Act
      final json = messageModel.toJson();

      // Assert
      expect(json, isA<Map<String, dynamic>>());
      expect(json['uuid'], equals(uuid));
      expect(json['message'], equals(message));
      expect(json.containsKey('status'), isFalse);
    });

    test('props should contain uuid, status and message', () {
      // Arrange
      const message = 'Teste de mensagem';
      const status = 'PROCESSADO';
      const uuid = 'test-uuid-123';
      final messageModel = MessageModel(
        message: message,
        status: status,
        uuid: uuid,
      );

      // Act
      final props = messageModel.props;

      // Assert
      expect(props, equals([uuid, status, message]));
    });

    test('should be equal when properties are equal', () {
      // Arrange
      const message = 'Teste de mensagem';
      const status = 'PROCESSADO';
      const uuid = 'test-uuid-123';
      final messageModel1 = MessageModel(
        message: message,
        status: status,
        uuid: uuid,
      );
      final messageModel2 = MessageModel(
        message: message,
        status: status,
        uuid: uuid,
      );

      // Act & Assert
      expect(messageModel1, equals(messageModel2));
      expect(messageModel1.hashCode, equals(messageModel2.hashCode));
    });

    test('should be different when properties are different', () {
      // Arrange
      const message = 'Teste de mensagem';
      const status = 'PROCESSADO';
      const uuid1 = 'test-uuid-123';
      const uuid2 = 'test-uuid-456';
      final messageModel1 = MessageModel(
        message: message,
        status: status,
        uuid: uuid1,
      );
      final messageModel2 = MessageModel(
        message: message,
        status: status,
        uuid: uuid2,
      );

      // Act & Assert
      expect(messageModel1, isNot(equals(messageModel2)));
    });
  });
}
