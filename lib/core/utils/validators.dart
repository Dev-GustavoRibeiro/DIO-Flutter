class Validators {
  static String? validateRequired(String? value, [String message = 'Campo obrigatório']) {
    if (value == null || value.trim().isEmpty) {
      return message;
    }
    return null;
  }

  static String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null; // Email can be optional
    }
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value)) {
      return 'Informe um e-mail válido';
    }
    return null;
  }

  static String? validateCep(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'CEP é obrigatório';
    }
    final cleanCep = value.replaceAll(RegExp(r'\D'), '');
    if (cleanCep.length != 8) {
      return 'CEP deve conter exatamente 8 dígitos';
    }
    return null;
  }

  static String? validatePhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Telefone é obrigatório';
    }
    return null;
  }
}
