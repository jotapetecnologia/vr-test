import 'package:flutter_test/flutter_test.dart';
import 'package:vr_test_flutter/app/messages/models/message_status_model.dart';

void main() {
  group('MessageStatusModel', () {
    test('should create instance with provided values', () {
      // Arrange
      const uuid = 'test-uuid-123';
      const status = 'PROCESSADO';

      // Act
      const messageStatusModel = MessageStatusModel(uuid: uuid, status: status);

      // Assert
      expect(messageStatusModel.uuid, equals(uuid));
      expect(messageStatusModel.status, equals(status));
    });

    test('fromJson should create instance from valid map', () {
      // Arrange
      const uuid = 'test-uuid-123';
      const status = 'PROCESSADO';
      final json = {'mensagemId': uuid, 'status': status};

      // Act
      final messageStatusModel = MessageStatusModel.fromJson(json);

      // Assert
      expect(messageStatusModel.uuid, equals(uuid));
      expect(messageStatusModel.status, equals(status));
    });

    test('fromJson should throw exception when mensagemId is missing', () {
      // Arrange
      final json = {'status': 'PROCESSADO'};

      // Act & Assert
      expect(
        () => MessageStatusModel.fromJson(json),
        throwsA(isA<TypeError>()),
      );
    });

    test('fromJson should throw exception when status is missing', () {
      // Arrange
      final json = {'mensagemId': 'test-uuid-123'};

      // Act & Assert
      expect(
        () => MessageStatusModel.fromJson(json),
        throwsA(isA<TypeError>()),
      );
    });

    test('fromJson should throw exception when mensagemId is not String', () {
      // Arrange
      final json = {'mensagemId': 123, 'status': 'PROCESSADO'};

      // Act & Assert
      expect(
        () => MessageStatusModel.fromJson(json),
        throwsA(isA<TypeError>()),
      );
    });

    test('fromJson should throw exception when status is not String', () {
      // Arrange
      final json = {'mensagemId': 'test-uuid-123', 'status': 123};

      // Act & Assert
      expect(
        () => MessageStatusModel.fromJson(json),
        throwsA(isA<TypeError>()),
      );
    });

    test('props should contain uuid and status', () {
      // Arrange
      const uuid = 'test-uuid-123';
      const status = 'PROCESSADO';
      const messageStatusModel = MessageStatusModel(uuid: uuid, status: status);

      // Act
      final props = messageStatusModel.props;

      // Assert
      expect(props, equals([uuid, status]));
    });

    test('should be equal when properties are equal', () {
      // Arrange
      const uuid = 'test-uuid-123';
      const status = 'PROCESSADO';
      const messageStatusModel1 = MessageStatusModel(
        uuid: uuid,
        status: status,
      );
      const messageStatusModel2 = MessageStatusModel(
        uuid: uuid,
        status: status,
      );

      // Act & Assert
      expect(messageStatusModel1, equals(messageStatusModel2));
      expect(
        messageStatusModel1.hashCode,
        equals(messageStatusModel2.hashCode),
      );
    });

    test('should be different when uuid is different', () {
      // Arrange
      const uuid1 = 'test-uuid-123';
      const uuid2 = 'test-uuid-456';
      const status = 'PROCESSADO';
      const messageStatusModel1 = MessageStatusModel(
        uuid: uuid1,
        status: status,
      );
      const messageStatusModel2 = MessageStatusModel(
        uuid: uuid2,
        status: status,
      );

      // Act & Assert
      expect(messageStatusModel1, isNot(equals(messageStatusModel2)));
    });

    test('should be different when status is different', () {
      // Arrange
      const uuid = 'test-uuid-123';
      const status1 = 'PROCESSADO';
      const status2 = 'ERRO';
      const messageStatusModel1 = MessageStatusModel(
        uuid: uuid,
        status: status1,
      );
      const messageStatusModel2 = MessageStatusModel(
        uuid: uuid,
        status: status2,
      );

      // Act & Assert
      expect(messageStatusModel1, isNot(equals(messageStatusModel2)));
    });

    test('should accept different types of status', () {
      // Arrange
      const uuid = 'test-uuid-123';
      const statuses = [
        'AGUARDANDO PROCESSAMENTO',
        'PROCESSADO',
        'ERRO',
        'CANCELADO',
      ];

      // Act & Assert
      for (final status in statuses) {
        final messageStatusModel = MessageStatusModel(
          uuid: uuid,
          status: status,
        );
        expect(messageStatusModel.status, equals(status));
      }
    });

    test('should accept UUIDs with different formats', () {
      // Arrange
      const status = 'PROCESSADO';
      const uuids = [
        'simple-uuid',
        'uuid-with-dashes-123',
        'uuid_with_underscores',
        'UUID123456789',
      ];

      // Act & Assert
      for (final uuid in uuids) {
        final messageStatusModel = MessageStatusModel(
          uuid: uuid,
          status: status,
        );
        expect(messageStatusModel.uuid, equals(uuid));
      }
    });
  });
}
