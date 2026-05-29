import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../app/app_routes.dart';
import '../../../core/utils/image_helper.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/confirmation_dialog.dart';
import '../controllers/contact_controller.dart';

class ContactDetailsPage extends StatelessWidget {
  const ContactDetailsPage({Key? key}) : super(key: key);

  Future<void> _handleDelete(BuildContext context) async {
    final controller = context.read<ContactController>();
    final contact = controller.selectedContact;
    if (contact == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => const ConfirmationDialog(
        title: 'Excluir Contato',
        content: 'Deseja realmente excluir este contato da sua agenda?',
        confirmLabel: 'Excluir',
      ),
    );

    if (confirmed == true) {
      final success = await controller.deleteContact(contact.objectId!);
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Contato excluído com sucesso!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.of(context).pop(); // Back to list
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(controller.errorMessage ?? 'Erro ao excluir contato'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(context) {
    final theme = Theme.of(context);
    final controller = context.watch<ContactController>();
    final contact = controller.selectedContact;

    if (contact == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detalhes do Contato')),
        body: const Center(child: Text('Nenhum contato selecionado')),
      );
    }

    final hasImage = ImageHelper.imageExists(contact.imagePath);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Perfil'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_rounded),
            onPressed: () {
              Navigator.of(context).pushReplacementNamed(AppRoutes.contactForm);
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded),
            onPressed: () => _handleDelete(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 24),
            // Header Profile Pic
            Hero(
              tag: 'contact_avatar_${contact.objectId}',
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: theme.colorScheme.primary,
                    width: 4,
                  ),
                ),
                child: CircleAvatar(
                  radius: 64,
                  backgroundColor: theme.colorScheme.primary.withOpacity(0.1),
                  backgroundImage: hasImage ? FileImage(File(contact.imagePath)) : null,
                  child: !hasImage
                      ? Text(
                          contact.name.isNotEmpty ? contact.name[0].toUpperCase() : '?',
                          style: TextStyle(
                            fontSize: 48,
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.primary,
                          ),
                        )
                      : null,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              contact.name,
              style: theme.textTheme.titleLarge?.copyWith(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            // Contact Information Details List
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(color: Colors.grey.withOpacity(0.15)),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      _buildDetailRow(
                        context,
                        icon: Icons.phone_rounded,
                        title: 'Telefone',
                        value: contact.phone,
                      ),
                      const Divider(height: 24),
                      _buildDetailRow(
                        context,
                        icon: Icons.email_rounded,
                        title: 'E-mail',
                        value: contact.email.isNotEmpty ? contact.email : 'Não informado',
                      ),
                      const Divider(height: 24),
                      _buildDetailRow(
                        context,
                        icon: Icons.notes_rounded,
                        title: 'Observações',
                        value: contact.notes.isNotEmpty ? contact.notes : 'Sem observações',
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String value,
  }) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: theme.colorScheme.primary, size: 24),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: Colors.grey[500],
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
