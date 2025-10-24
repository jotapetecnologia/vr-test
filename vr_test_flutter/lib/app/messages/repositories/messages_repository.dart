import 'package:dio/dio.dart';
import '../models/message_model.dart';
import '../models/message_status_model.dart';

abstract interface class MessagesRepository {
  Future<void> sendMessage(MessageModel message);

  Future<MessageStatusModel> getMessageStatus(String messageId);
}

final class MessagesRepositoryImpl implements MessagesRepository {
  final Dio _dio;

  const MessagesRepositoryImpl({required Dio dio}) : _dio = dio;

  @override
  Future<void> sendMessage(MessageModel message) async {
    await _dio.post('/api/messages', data: message.toJson());
  }

  @override
  Future<MessageStatusModel> getMessageStatus(String messageId) async {
    final response = await _dio.get('/api/messages/status/$messageId');
    return MessageStatusModel.fromJson(
      Map<String, Object?>.from(response.data as Map),
    );
  }
}
