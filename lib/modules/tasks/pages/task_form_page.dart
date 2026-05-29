import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../controllers/task_controller.dart';
import '../models/task_model.dart';

class TaskFormPage extends StatefulWidget {
  const TaskFormPage({Key? key}) : super(key: key);

  @override
  State<TaskFormPage> createState() => _TaskFormPageState();
}

class _TaskFormPageState extends State<TaskFormPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _descController;
  
  String _priority = 'média'; // default
  DateTime? _dueDate;

  @override
  void initState() {
    super.initState();
    final task = context.read<TaskController>().selectedTask;
    _titleController = TextEditingController(text: task?.title ?? '');
    _descController = TextEditingController(text: task?.description ?? '');
    _priority = task?.priority ?? 'média';
    _dueDate = task?.dueDate;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final selected = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? now,
      firstDate: now.subtract(const Duration(days: 365)),
      lastDate: now.add(const Duration(days: 365 * 5)),
      builder: (ctx, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: Theme.of(context).colorScheme.primary,
            ),
          ),
          child: child!,
        );
      },
    );

    if (selected != null) {
      setState(() {
        _dueDate = selected;
      });
    }
  }

  Future<void> _submit() async {
    if (_formKey.currentState?.validate() ?? false) {
      final controller = context.read<TaskController>();
      final isEdit = controller.selectedTask != null;

      final task = TaskModel(
        objectId: controller.selectedTask?.objectId,
        title: _titleController.text.trim(),
        description: _descController.text.trim(),
        isDone: controller.selectedTask?.isDone ?? false,
        priority: _priority,
        dueDate: _dueDate,
      );

      final success = isEdit
          ? await controller.updateTask(task)
          : await controller.createTask(task);

      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(isEdit ? 'Tarefa atualizada com sucesso!' : 'Tarefa criada com sucesso!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.of(context).pop();
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(controller.errorMessage ?? 'Ocorreu um erro ao salvar a tarefa.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(context) {
    final controller = context.watch<TaskController>();
    final isEdit = controller.selectedTask != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Editar Tarefa' : 'Nova Tarefa'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                controller: _titleController,
                labelText: 'Título da Tarefa',
                hintText: 'Digite o título',
                prefixIcon: Icons.assignment_rounded,
                validator: (val) => Validators.validateRequired(val, 'Título é obrigatório'),
              ),
              const SizedBox(height: 16),
              AppTextField(
                controller: _descController,
                labelText: 'Descrição (opcional)',
                hintText: 'Digite detalhes sobre a tarefa',
                prefixIcon: Icons.description_rounded,
              ),
              const SizedBox(height: 24),
              // Priority Chip Selector
              Text(
                'Prioridade',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[700],
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildPriorityChip(label: 'Baixa', value: 'baixa', color: Colors.green),
                  _buildPriorityChip(label: 'Média', value: 'média', color: Colors.orangeAccent),
                  _buildPriorityChip(label: 'Alta', value: 'alta', color: Colors.redAccent),
                ],
              ),
              const SizedBox(height: 24),
              // Date picker
              Text(
                'Data Limite',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[700],
                ),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: _pickDate,
                icon: const Icon(Icons.calendar_month_rounded),
                label: Text(
                  _dueDate != null
                      ? DateFormatter.formatDate(_dueDate)
                      : 'Selecionar Data Limite',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  side: BorderSide(color: Colors.grey.withOpacity(0.5)),
                ),
              ),
              if (_dueDate != null) ...[
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => setState(() => _dueDate = null),
                  child: const Text('Limpar Data Limite', style: TextStyle(color: Colors.redAccent)),
                ),
              ],
              const SizedBox(height: 40),
              AppButton(
                label: isEdit ? 'Salvar Alterações' : 'Criar Tarefa',
                isLoading: controller.isLoading,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPriorityChip({
    required String label,
    required String value,
    required Color color,
  }) {
    final isSelected = _priority.toLowerCase() == value.toLowerCase();
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4.0),
        child: ChoiceChip(
          label: Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: isSelected ? Colors.white : color,
            ),
          ),
          selected: isSelected,
          selectedColor: color,
          backgroundColor: color.withOpacity(0.08),
          checkmarkColor: Colors.white,
          onSelected: (selected) {
            if (selected) {
              setState(() {
                _priority = value;
              });
            }
          },
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: BorderSide(color: isSelected ? Colors.transparent : color.withOpacity(0.3)),
          ),
        ),
      ),
    );
  }
}
