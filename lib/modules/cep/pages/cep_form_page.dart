import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../controllers/cep_controller.dart';

class CepFormPage extends StatefulWidget {
  const CepFormPage({Key? key}) : super(key: key);

  @override
  State<CepFormPage> createState() => _CepFormPageState();
}

class _CepFormPageState extends State<CepFormPage> {
  final _formKey = GlobalKey<FormState>();
  
  late TextEditingController _logradouroController;
  late TextEditingController _complementoController;
  late TextEditingController _bairroController;
  late TextEditingController _localidadeController;
  late TextEditingController _ufController;

  @override
  void initState() {
    super.initState();
    final cep = context.read<CepController>().selectedCep;
    
    _logradouroController = TextEditingController(text: cep?.logradouro ?? '');
    _complementoController = TextEditingController(text: cep?.complemento ?? '');
    _bairroController = TextEditingController(text: cep?.bairro ?? '');
    _localidadeController = TextEditingController(text: cep?.localidade ?? '');
    _ufController = TextEditingController(text: cep?.uf ?? '');
  }

  @override
  void dispose() {
    _logradouroController.dispose();
    _complementoController.dispose();
    _bairroController.dispose();
    _localidadeController.dispose();
    _ufController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_formKey.currentState?.validate() ?? false) {
      final controller = context.read<CepController>();
      final original = controller.selectedCep;
      if (original == null) return;

      final updated = original.copyWith(
        logradouro: _logradouroController.text,
        complemento: _complementoController.text,
        bairro: _bairroController.text,
        localidade: _localidadeController.text,
        uf: _ufController.text,
      );

      final success = await controller.updateCep(updated);
      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('CEP atualizado com sucesso!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.of(context).pop();
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(controller.errorMessage ?? 'Erro ao atualizar CEP'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(context) {
    final cep = context.watch<CepController>().selectedCep;
    if (cep == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Editar Endereço')),
        body: const Center(child: Text('Nenhum CEP selecionado')),
      );
    }

    String formattedCep = cep.cep;
    if (formattedCep.length == 8) {
      formattedCep = '${formattedCep.substring(0, 5)}-${formattedCep.substring(5)}';
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Editar CEP $formattedCep'),
      ),
      body: Consumer<CepController>(
        builder: (ctx, controller, child) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  AppTextField(
                    controller: _logradouroController,
                    labelText: 'Logradouro',
                    prefixIcon: Icons.location_on_rounded,
                    validator: (val) => val == null || val.isEmpty ? 'Logradouro é obrigatório' : null,
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    controller: _complementoController,
                    labelText: 'Complemento',
                    prefixIcon: Icons.info_outline_rounded,
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    controller: _bairroController,
                    labelText: 'Bairro',
                    prefixIcon: Icons.location_city_rounded,
                    validator: (val) => val == null || val.isEmpty ? 'Bairro é obrigatório' : null,
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    controller: _localidadeController,
                    labelText: 'Localidade',
                    prefixIcon: Icons.map_rounded,
                    validator: (val) => val == null || val.isEmpty ? 'Localidade é obrigatória' : null,
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    controller: _ufController,
                    labelText: 'UF',
                    prefixIcon: Icons.flag_rounded,
                    validator: (val) {
                      if (val == null || val.isEmpty) return 'UF é obrigatório';
                      if (val.trim().length != 2) return 'UF deve ter exatamente 2 caracteres';
                      return null;
                    },
                  ),
                  const SizedBox(height: 32),
                  AppButton(
                    label: 'Salvar Alterações',
                    isLoading: controller.isLoading,
                    onPressed: _submit,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
