import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../app/app_routes.dart';
import '../../../core/widgets/app_empty_state.dart';
import '../../../core/widgets/app_error_state.dart';
import '../../../core/widgets/app_loading.dart';
import '../../../core/widgets/app_text_field.dart';
import '../controllers/chat_controller.dart';
import '../models/room_model.dart';
import '../repositories/chat_repository.dart';
import '../widgets/room_card.dart';

class RoomsPage extends StatefulWidget {
  const RoomsPage({Key? key}) : super(key: key);

  @override
  State<RoomsPage> createState() => _RoomsPageState();
}

class _RoomsPageState extends State<RoomsPage> {
  final _roomNameController = TextEditingController();
  final _roomDescController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _roomNameController.dispose();
    _roomDescController.dispose();
    super.dispose();
  }

  void _showCreateRoomDialog() {
    showDialog(
      context: context,
      builder: (ctx) {
        final theme = Theme.of(ctx);
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Nova Sala de Chat', style: TextStyle(fontWeight: FontWeight.bold)),
          content: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppTextField(
                  controller: _roomNameController,
                  labelText: 'Nome da Sala',
                  hintText: 'ex: Flutter e Dart',
                  validator: (val) => val == null || val.trim().isEmpty ? 'Nome é obrigatório' : null,
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _roomDescController,
                  labelText: 'Descrição',
                  hintText: 'ex: Sala para trocar dicas e ideias',
                  validator: (val) => val == null || val.trim().isEmpty ? 'Descrição é obrigatória' : null,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                _roomNameController.clear();
                _roomDescController.clear();
                Navigator.of(ctx).pop();
              },
              child: const Text('Cancelar', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
            ),
            ElevatedButton(
              onPressed: () async {
                if (_formKey.currentState?.validate() ?? false) {
                  final controller = context.read<ChatController>();
                  final success = await controller.createRoom(
                    _roomNameController.text.trim(),
                    _roomDescController.text.trim(),
                  );
                  
                  if (success && mounted) {
                    _roomNameController.clear();
                    _roomDescController.clear();
                    Navigator.of(ctx).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Sala de chat criada com sucesso!'),
                        backgroundColor: Colors.green,
                      ),
                    );
                  } else if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(controller.errorMessage ?? 'Erro ao criar sala'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.colorScheme.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text('Criar Sala', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(context) {
    final theme = Theme.of(context);
    final chatRepository = context.read<ChatRepository>();
    final controller = context.watch<ChatController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Salas de Chat'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            // Let the user identify again if they want
            Navigator.of(context).pushReplacementNamed(AppRoutes.chatUserName);
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showCreateRoomDialog,
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add_comment_rounded),
      ),
      body: StreamBuilder<List<RoomModel>>(
        stream: chatRepository.watchRooms(),
        builder: (ctx, snapshot) {
          if (snapshot.hasError) {
            return AppErrorState(
              errorMessage: 'Não foi possível carregar as salas do Firestore: ${snapshot.error}',
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const AppLoading(message: 'Conectando ao Firestore...');
          }

          final rooms = snapshot.data ?? [];

          if (rooms.isEmpty) {
            return const AppEmptyState(
              title: 'Nenhuma sala disponível',
              description: 'Pressione o botão "+" para iniciar a primeira sala do chat.',
              icon: Icons.chat_bubble_outline_rounded,
            );
          }

          return ListView.builder(
            itemCount: rooms.length,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            itemBuilder: (ctx, index) {
              final item = rooms[index];
              return RoomCard(
                room: item,
                onTap: () {
                  controller.selectRoom(item);
                  Navigator.of(context).pushNamed(AppRoutes.chatRoom);
                },
              );
            },
          );
        },
      ),
    );
  }
}
