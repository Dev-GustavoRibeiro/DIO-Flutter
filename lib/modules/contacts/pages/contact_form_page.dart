import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../controllers/contact_controller.dart';
import '../models/contact_model.dart';
import '../widgets/contact_avatar_picker.dart';

class ContactFormPage extends StatefulWidget {
  const ContactFormPage({Key? key}) : super(key: key);

  @override
  State<ContactFormPage> createState() => _ContactFormPageState();
}

class _ContactFormPageState extends State<ContactFormPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  late TextEditingController _emailController;
  late TextEditingController _notesController;

  @override
  void initState() {
    super.initState();
    final contact = context.read<ContactController>().selectedContact;
    _nameController = TextEditingController(text: contact?.name ?? '');
    _phoneController = TextEditingController(text: contact?.phone ?? '');
    _emailController = TextEditingController(text: contact?.email ?? '');
    _notesController = TextEditingController(text: contact?.notes ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_formKey.currentState?.validate() ?? false) {
      final controller = context.read<ContactController>();
      final isEdit = controller.selectedContact != null;

      final contact = ContactModel(
        objectId: controller.selectedContact?.objectId,
        name: _nameController.text.trim(),
        phone: _phoneController.text.trim(),
        email: _emailController.text.trim(),
        imagePath: controller.selectedImagePath ?? '',
        notes: _notesController.text.trim(),
      );

      final success = isEdit
          ? await controller.updateContact(contact)
          : await controller.createContact(contact);

      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(isEdit ? 'Contato atualizado com sucesso!' : 'Contato cadastrado com sucesso!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.of(context).pop();
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(controller.errorMessage ?? 'Ocorreu um erro ao salvar o contato.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(context) {
    final controller = context.watch<ContactController>();
    final isEdit = controller.selectedContact != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Editar Contato' : 'Novo Contato'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ContactAvatarPicker(
                imagePath: controller.selectedImagePath,
                onTap: () => controller.pickImage(),
                onClear: () => controller.clearSelectedImage(),
              ),
              const SizedBox(height: 24),
              AppTextField(
                controller: _nameController,
                labelText: 'Nome',
                hintText: 'Digite o nome do contato',
                prefixIcon: Icons.person_rounded,
                validator: (val) => Validators.validateRequired(val, 'Nome é obrigatório'),
              ),
              const SizedBox(height: 16),
              AppTextField(
                controller: _phoneController,
                labelText: 'Telefone',
                hintText: '(00) 00000-0000',
                keyboardType: TextInputType.phone,
                prefixIcon: Icons.phone_rounded,
                validator: (val) => Validators.validateRequired(val, 'Telefone é obrigatório'),
              ),
              const SizedBox(height: 16),
              AppTextField(
                controller: _emailController,
                labelText: 'E-mail (opcional)',
                hintText: 'exemplo@email.com',
                keyboardType: TextInputType.emailAddress,
                prefixIcon: Icons.email_rounded,
                validator: Validators.validateEmail,
              ),
              const SizedBox(height: 16),
              AppTextField(
                controller: _notesController,
                labelText: 'Observações (opcional)',
                hintText: 'Adicione notas sobre este contato',
                prefixIcon: Icons.notes_rounded,
              ),
              const SizedBox(height: 32),
              AppButton(
                label: isEdit ? 'Salvar Alterações' : 'Salvar Contato',
                isLoading: controller.isLoading,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
