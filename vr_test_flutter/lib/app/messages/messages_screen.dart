import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../shared/app_colors.dart';
import 'models/message_model.dart';
import 'store/messages_store.dart';
import 'widgets/app_button.dart';
import 'widgets/app_text_field.dart';
import 'widgets/app_title.dart';
import 'widgets/message_list_tile.dart';

final class MessagesScreen extends StatefulWidget {
  const MessagesScreen({super.key});

  @override
  State<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen> {
  final TextEditingController _messageController = TextEditingController();
  Timer? _statusUpdateTimer;

  @override
  void initState() {
    super.initState();
    _startStatusUpdateTimer();
  }

  @override
  void dispose() {
    _messageController.dispose();
    _statusUpdateTimer?.cancel();
    super.dispose();
  }

  void _startStatusUpdateTimer() {
    _statusUpdateTimer = Timer.periodic(
      const Duration(seconds: 3),
      (_) => _updateMessagesStatuses(),
    );
  }

  Future<void> _updateMessagesStatuses() async {
    if (mounted) {
      final store = context.read<MessagesStore>();
      await store.updateMessagesStatuses();
    }
  }

  Future<void> _sendMessage() async {
    final message = _messageController.text.trim();
    if (message.isEmpty) return;

    final messageModel = MessageModel(message: message);
    await context.read<MessagesStore>().sendMessage(messageModel);
    _messageController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: AppColors.secondary,
        title: Image.asset('assets/images/logo-vr.png', height: 32),
        centerTitle: true,
      ),
      body: Consumer<MessagesStore>(
        builder: (context, store, child) {
          return Padding(
            padding: const EdgeInsets.all(32.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const AppTitle(text: 'Envie sua mensagem'),
                const SizedBox(height: 32),
                AppTextField(
                  hintText: 'Mensagem',
                  controller: _messageController,
                  onSubmitted: (_) => _sendMessage(),
                ),
                const SizedBox(height: 24),
                AppButton(text: 'Enviar', onPressed: _sendMessage),
                const SizedBox(height: 32),
                const AppTitle(text: 'Mensagens'),
                const SizedBox(height: 32),
                Expanded(
                  child: store.messages.isEmpty
                      ? const Center(
                          child: Text(
                            'Nenhuma mensagem enviada',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.black54,
                            ),
                          ),
                        )
                      : ListView.builder(
                          itemCount: store.messages.length,
                          itemBuilder: (context, index) {
                            final message = store.messages[index];
                            return AppListTile(message: message);
                          },
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
