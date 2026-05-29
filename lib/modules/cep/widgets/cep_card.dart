import 'package:flutter/material.dart';
import '../../../core/widgets/app_card.dart';
import '../models/cep_model.dart';

class CepCard extends StatelessWidget {
  final CepModel cep;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const CepCard({
    Key? key,
    required this.cep,
    required this.onEdit,
    required this.onDelete,
  }) : super(key: key);

  @override
  Widget build(key) {
    final theme = Theme.of(key);
    
    // Format CEP to 00000-000 for presentation
    String formattedCep = cep.cep;
    if (formattedCep.length == 8) {
      formattedCep = '${formattedCep.substring(0, 5)}-${formattedCep.substring(5)}';
    }

    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.location_on_rounded,
              color: theme.colorScheme.primary,
              size: 28,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  formattedCep,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  cep.logradouro.isNotEmpty ? cep.logradouro : 'Sem logradouro',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  '${cep.localidade} - ${cep.uf}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: const Icon(Icons.edit_rounded, color: Colors.blueAccent),
                onPressed: onEdit,
                tooltip: 'Editar CEP',
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent),
                onPressed: onDelete,
                tooltip: 'Excluir CEP',
              ),
            ],
          ),
        ],
      ),
    );
  }
}
