import 'package:flutter/material.dart';
import '../controllers/task_controller.dart';

class TaskFilterBar extends StatelessWidget {
  final TaskFilter activeFilter;
  final ValueChanged<TaskFilter> onFilterChanged;

  const TaskFilterBar({
    Key? key,
    required this.activeFilter,
    required this.onFilterChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildFilterChip(context, label: 'Todas', filter: TaskFilter.all),
          _buildFilterChip(context, label: 'Pendentes', filter: TaskFilter.pending),
          _buildFilterChip(context, label: 'Concluídas', filter: TaskFilter.completed),
        ],
      ),
    );
  }

  Widget _buildFilterChip(
    BuildContext context, {
    required String label,
    required TaskFilter filter,
  }) {
    final theme = Theme.of(context);
    final isSelected = activeFilter == filter;

    return ChoiceChip(
      label: Text(
        label,
        style: TextStyle(
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          color: isSelected ? Colors.white : Colors.grey[700],
        ),
      ),
      selected: isSelected,
      selectedColor: theme.colorScheme.primary,
      backgroundColor: Colors.grey[200],
      checkmarkColor: Colors.white,
      onSelected: (selected) {
        if (selected) {
          onFilterChanged(filter);
        }
      },
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: const BorderSide(color: Colors.transparent),
      ),
    );
  }
}
