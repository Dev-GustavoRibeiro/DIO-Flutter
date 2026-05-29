import 'package:flutter/material.dart';
import '../../../core/widgets/app_text_field.dart';

class CepSearchBox extends StatefulWidget {
  final Function(String) onSearch;
  final bool isLoading;

  const CepSearchBox({
    Key? key,
    required this.onSearch,
    required this.isLoading,
  }) : super(key: key);

  @override
  State<CepSearchBox> createState() => _CepSearchBoxState();
}

class _CepSearchBoxState extends State<CepSearchBox> {
  final _controller = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState?.validate() ?? false) {
      widget.onSearch(_controller.text);
      _controller.clear();
      FocusScope.of(context).unfocus();
    }
  }

  @override
  Widget build(context) {
    final theme = Theme.of(context);
    return Form(
      key: _formKey,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: AppTextField(
              controller: _controller,
              labelText: 'Buscar CEP',
              hintText: 'Digite o CEP (ex: 01001-000)',
              keyboardType: TextInputType.number,
              prefixIcon: Icons.search_rounded,
              validator: (val) {
                if (val == null || val.isEmpty) {
                  return 'Informe um CEP';
                }
                final clean = val.replaceAll(RegExp(r'\D'), '');
                if (clean.length != 8) {
                  return 'CEP deve ter 8 dígitos';
                }
                return null;
              },
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            height: 52,
            child: ElevatedButton(
              onPressed: widget.isLoading ? null : _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.colorScheme.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 18),
              ),
              child: widget.isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : const Text(
                      'Buscar',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
