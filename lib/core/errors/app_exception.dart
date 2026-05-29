class AppException implements Exception {
  final String message;
  final String? code;

  AppException(this.message, [this.code]);

  @override
  String toString() => message;
}

class NetworkException extends AppException {
  NetworkException([String message = 'Não foi possível conectar ao servidor.']) : super(message);
}

class NotFoundException extends AppException {
  NotFoundException([String message = 'Recurso não encontrado.']) : super(message);
}

class ValidationException extends AppException {
  ValidationException([String message = 'Preencha todos os campos obrigatórios.']) : super(message);
}

class ServerException extends AppException {
  ServerException([String message = 'Erro ao processar dados no servidor.']) : super(message);
}

class UnknownException extends AppException {
  UnknownException([String message = 'Ocorreu um erro inesperado.']) : super(message);
}
