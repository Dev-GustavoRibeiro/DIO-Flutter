import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/widgets/app_empty_state.dart';
import '../../../core/widgets/app_error_state.dart';
import '../../../core/widgets/app_loading.dart';
import '../controllers/chat_controller.dart';
import '../models/message_model.dart';
import '../repositories/chat_repository.dart';
import '../widgets/message_bubble.dart';
import '../widgets/message_input.dart';

class ChatPage extends StatefulWidget {
  const ChatPage({Key? key}) : super(key: key);

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        0.0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  Future<void> _handleSend(String text) async {
    final controller = context.read<ChatController>();
    final success = await controller.sendMessage(text);
    if (!success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(controller.errorMessage ?? 'Erro ao enviar mensagem.'),
          backgroundColor: Colors.red,
        ),
      );
    } else {
      _scrollToBottom();
    }
  }

  @override
  Widget build(context) {
    final theme = Theme.of(context);
    final controller = context.watch<ChatController>();
    final chatRepository = context.read<ChatRepository>();
    final room = controller.selectedRoom;

    if (room == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Conversa')),
        body: const Center(child: Text('Nenhuma sala selecionada')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(room.name),
            Text(
              'logado como: ${controller.userName}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
      backgroundColor: Colors.grey[100],
      body: Column(
        children: [
          // Stream of messages
          Expanded(
            child: StreamBuilder<List<MessageModel>>(
              stream: chatRepository.watchMessages(room.id),
              builder: (ctx, snapshot) {
                if (snapshot.hasError) {
                  return AppErrorState(
                    errorMessage: 'Erro ao conectar à conversa: ${snapshot.error}',
                  );
                }

                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const AppLoading(message: 'Carregando conversa...');
                }

                final messages = snapshot.data ?? [];

                if (messages.isEmpty) {
                  return const AppEmptyState(
                    title: 'Nenhuma mensagem',
                    description: 'Diga "Olá!" para iniciar a conversa nesta sala.',
                    icon: Icons.chat_bubble_outline_rounded,
                  );
                }

                return ListView.builder(
                  controller: _scrollController,
                  reverse: true, // Show newest at the bottom (List is sorted descending)
                  itemCount: messages.length,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemBuilder: (ctx, index) {
                    final item = messages[index];
                    final isMe = item.authorName == controller.userName;
                    return MessageBubble(
                      message: item,
                      isMe: isMe,
                    );
                  },
                );
              },
            ),
          ),
          // Input bar
          MessageInput(
            onSend: _handleSend,
            isLoading: controller.isLoading,
          ),
        ],
      ),
    );
  }
}
