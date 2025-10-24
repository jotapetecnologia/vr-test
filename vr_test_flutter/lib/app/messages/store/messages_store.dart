import 'package:flutter/widgets.dart';

import '../models/message_model.dart';
import '../repositories/messages_repository.dart';

final class MessagesStore extends ChangeNotifier {
  final MessagesRepository _messagesRepository;

  MessagesStore({required MessagesRepository messagesRepository})
    : _messagesRepository = messagesRepository;

  final List<MessageModel> messages = [];

  /// Envia uma mensagem para o servidor.
  Future<void> sendMessage(MessageModel message) async {
    messages.add(message);
    notifyListeners();

    try {
      await _messagesRepository.sendMessage(message);
    } catch (e) {
      messages.remove(message);
    } finally {
      notifyListeners();
    }
  }

  /// Atualiza o status das mensagens que estão aguardando processamento.
  Future<void> updateMessagesStatuses() async {
    // Buscando mensagens que precisam ser atualizadas
    final messagesToUpdate = messages
        .where((message) => message.status == 'AGUARDANDO PROCESSAMENTO')
        .toList();

    // Criando as chamadas para atualizar as mensagens (pooling de requests)
    final futures = messagesToUpdate.map(
      (message) => _messagesRepository.getMessageStatus(message.uuid),
    );

    // Aguardando todas as chamadas serem concluídas
    final results = await Future.wait(futures);

    // Atualizando as mensagens com os resultados das chamadas
    for (final result in results) {
      final messageIndex = messages.indexWhere(
        (message) => message.uuid == result.uuid,
      );

      if (messageIndex != -1) {
        messages[messageIndex] = messages[messageIndex].setStatus(
          status: result.status,
        );
      }
    }

    notifyListeners();
  }
}
