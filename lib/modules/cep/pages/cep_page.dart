import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../app/app_routes.dart';
import '../../../core/widgets/app_empty_state.dart';
import '../../../core/widgets/app_error_state.dart';
import '../../../core/widgets/app_loading.dart';
import '../../../core/widgets/confirmation_dialog.dart';
import '../controllers/cep_controller.dart';
import '../widgets/cep_card.dart';
import '../widgets/cep_search_box.dart';

class CepPage extends StatefulWidget {
  const CepPage({Key? key}) : super(key: key);

  @override
  State<CepPage> createState() => _CepPageState();
}

class _CepPageState extends State<CepPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CepController>().loadCeps();
    });
  }

  Future<void> _handleDelete(String objectId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => const ConfirmationDialog(
        title: 'Excluir CEP',
        content: 'Tem certeza que deseja remover este CEP do cadastro?',
        confirmLabel: 'Excluir',
      ),
    );

    if (confirmed == true && mounted) {
      final controller = context.read<CepController>();
      final success = await controller.deleteCep(objectId);
      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('CEP excluído com sucesso!'),
            backgroundColor: Colors.green,
          ),
        );
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(controller.errorMessage ?? 'Erro ao excluir CEP'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _handleSearch(String cep) async {
    final controller = context.read<CepController>();
    final success = await controller.searchAndSaveCep(cep);
    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('CEP consultado e cadastrado com sucesso!'),
          backgroundColor: Colors.green,
        ),
      );
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(controller.errorMessage ?? 'Erro ao buscar CEP'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Consulta de CEP'),
      ),
      body: Consumer<CepController>(
        builder: (ctx, controller, child) {
          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                CepSearchBox(
                  onSearch: _handleSearch,
                  isLoading: controller.isLoading,
                ),
                const SizedBox(height: 20),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () => controller.loadCeps(),
                    child: _buildList(controller),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildList(CepController controller) {
    if (controller.isLoading && controller.ceps.isEmpty) {
      return const AppLoading(message: 'Carregando CEPs...');
    }

    if (controller.errorMessage != null && controller.ceps.isEmpty) {
      return AppErrorState(
        errorMessage: controller.errorMessage!,
        onRetry: () => controller.loadCeps(),
      );
    }

    if (controller.ceps.isEmpty) {
      return const AppEmptyState(
        title: 'Nenhum CEP cadastrado',
        description: 'Digite um CEP acima para pesquisar e cadastrar automaticamente.',
        icon: Icons.map_outlined,
      );
    }

    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      itemCount: controller.ceps.length,
      itemBuilder: (ctx, index) {
        final item = controller.ceps[index];
        return CepCard(
          cep: item,
          onEdit: () {
            controller.selectCep(item);
            Navigator.of(context).pushNamed(AppRoutes.cepForm);
          },
          onDelete: () => _handleDelete(item.objectId!),
        );
      },
    );
  }
}
