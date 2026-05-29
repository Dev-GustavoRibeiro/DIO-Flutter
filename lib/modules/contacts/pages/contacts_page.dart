import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../app/app_routes.dart';
import '../../../core/widgets/app_empty_state.dart';
import '../../../core/widgets/app_error_state.dart';
import '../../../core/widgets/app_loading.dart';
import '../../../core/widgets/confirmation_dialog.dart';
import '../controllers/contact_controller.dart';
import '../widgets/contact_card.dart';

class ContactsPage extends StatefulWidget {
  const ContactsPage({Key? key}) : super(key: key);

  @override
  State<ContactsPage> createState() => _ContactsPageState();
}

class _ContactsPageState extends State<ContactsPage> {
  final _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ContactController>().loadContacts();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _handleDelete(String objectId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => const ConfirmationDialog(
        title: 'Excluir Contato',
        content: 'Deseja realmente excluir este contato da sua agenda?',
        confirmLabel: 'Excluir',
      ),
    );

    if (confirmed == true && mounted) {
      final controller = context.read<ContactController>();
      final success = await controller.deleteContact(objectId);
      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Contato excluído com sucesso!'),
            backgroundColor: Colors.green,
          ),
        );
      } else if (mounted) {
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

    return Scaffold(
      appBar: AppBar(
        title: const Text('Agenda de Contatos'),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          context.read<ContactController>().selectContact(null);
          Navigator.of(context).pushNamed(AppRoutes.contactForm);
        },
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add_rounded),
      ),
      body: Consumer<ContactController>(
        builder: (ctx, controller, child) {
          // Filtered list based on search query (Resource Extra: Busca de contatos)
          final filteredList = controller.contacts
              .where((c) => c.name.toLowerCase().contains(_searchQuery.toLowerCase()) || 
                            c.phone.contains(_searchQuery))
              .toList();

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    labelText: 'Pesquisar Contatos',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear_rounded),
                            onPressed: () {
                              _searchController.clear();
                              setState(() {
                                _searchQuery = '';
                              });
                            },
                          )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onChanged: (val) {
                    setState(() {
                      _searchQuery = val;
                    });
                  },
                ),
              ),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () => controller.loadContacts(),
                  child: _buildList(controller, filteredList),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildList(ContactController controller, List filteredList) {
    if (controller.isLoading && controller.contacts.isEmpty) {
      return const AppLoading(message: 'Carregando agenda...');
    }

    if (controller.errorMessage != null && controller.contacts.isEmpty) {
      return AppErrorState(
        errorMessage: controller.errorMessage!,
        onRetry: () => controller.loadContacts(),
      );
    }

    if (controller.contacts.isEmpty) {
      return const AppEmptyState(
        title: 'Agenda Vazia',
        description: 'Pressione o botão "+" para adicionar o seu primeiro contato.',
        icon: Icons.contact_phone_outlined,
      );
    }

    if (filteredList.isEmpty) {
      return const AppEmptyState(
        title: 'Nenhum contato encontrado',
        description: 'Tente alterar os termos da sua pesquisa.',
        icon: Icons.person_search_rounded,
      );
    }

    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      itemCount: filteredList.length,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemBuilder: (ctx, index) {
        final item = filteredList[index];
        return ContactCard(
          contact: item,
          onTap: () {
            controller.selectContact(item);
            Navigator.of(context).pushNamed(AppRoutes.contactDetails);
          },
          onEdit: () {
            controller.selectContact(item);
            Navigator.of(context).pushNamed(AppRoutes.contactForm);
          },
          onDelete: () => _handleDelete(item.objectId!),
        );
      },
    );
  }
}
