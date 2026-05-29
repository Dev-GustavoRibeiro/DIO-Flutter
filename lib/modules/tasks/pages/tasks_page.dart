import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../app/app_routes.dart';
import '../../../core/widgets/app_empty_state.dart';
import '../../../core/widgets/app_error_state.dart';
import '../../../core/widgets/app_loading.dart';
import '../../../core/widgets/confirmation_dialog.dart';
import '../controllers/task_controller.dart';
import '../models/task_model.dart';
import '../widgets/task_card.dart';
import '../widgets/task_filter_bar.dart';

class TasksPage extends StatefulWidget {
  const TasksPage({Key? key}) : super(key: key);

  @override
  State<TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends State<TasksPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TaskController>().loadTasks();
    });
  }

  Future<void> _handleDelete(String objectId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => const ConfirmationDialog(
        title: 'Excluir Tarefa',
        content: 'Deseja realmente remover esta tarefa do seu quadro?',
        confirmLabel: 'Excluir',
      ),
    );

    if (confirmed == true && mounted) {
      final controller = context.read<TaskController>();
      final success = await controller.deleteTask(objectId);
      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Tarefa excluída com sucesso!'),
            backgroundColor: Colors.green,
          ),
        );
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(controller.errorMessage ?? 'Erro ao excluir tarefa'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _handleToggle(TaskModel task) async {
    final controller = context.read<TaskController>();
    final success = await controller.toggleTaskStatus(task);
    if (!success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(controller.errorMessage ?? 'Erro ao atualizar tarefa'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Lista de Tarefas'),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          context.read<TaskController>().selectTask(null);
          Navigator.of(context).pushNamed(AppRoutes.taskForm);
        },
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add_task_rounded),
      ),
      body: Consumer<TaskController>(
        builder: (ctx, controller, child) {
          // Client-side filtration according to selected filter
          final List<TaskModel> filteredTasks;
          switch (controller.filter) {
            case TaskFilter.pending:
              filteredTasks = controller.tasks.where((t) => !t.isDone).toList();
              break;
            case TaskFilter.completed:
              filteredTasks = controller.tasks.where((t) => t.isDone).toList();
              break;
            case TaskFilter.all:
            default:
              filteredTasks = controller.tasks;
              break;
          }

          return Column(
            children: [
              TaskFilterBar(
                activeFilter: controller.filter,
                onFilterChanged: (filter) => controller.changeFilter(filter),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () => controller.loadTasks(),
                  child: _buildList(controller, filteredTasks),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildList(TaskController controller, List<TaskModel> list) {
    if (controller.isLoading && controller.tasks.isEmpty) {
      return const AppLoading(message: 'Carregando tarefas...');
    }

    if (controller.errorMessage != null && controller.tasks.isEmpty) {
      return AppErrorState(
        errorMessage: controller.errorMessage!,
        onRetry: () => controller.loadTasks(),
      );
    }

    if (controller.tasks.isEmpty) {
      return const AppEmptyState(
        title: 'Sem Tarefas',
        description: 'Pressione o botão "+" para agendar sua primeira tarefa.',
        icon: Icons.checklist_rounded,
      );
    }

    if (list.isEmpty) {
      String desc = 'Nenhuma tarefa pendente encontrada.';
      if (controller.filter == TaskFilter.completed) {
        desc = 'Nenhuma tarefa concluída ainda.';
      }
      return AppEmptyState(
        title: 'Filtro Vazio',
        description: desc,
        icon: Icons.filter_alt_off_rounded,
      );
    }

    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      itemCount: list.length,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemBuilder: (ctx, index) {
        final item = list[index];
        return TaskCard(
          task: item,
          onToggle: (_) => _handleToggle(item),
          onEdit: () {
            controller.selectTask(item);
            Navigator.of(context).pushNamed(AppRoutes.taskForm);
          },
          onDelete: () => _handleDelete(item.objectId!),
        );
      },
    );
  }
}
