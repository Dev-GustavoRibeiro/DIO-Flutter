import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../errors/app_exception.dart';

class DioClient {
  final Dio dio;

  DioClient({required String baseUrl})
      : dio = Dio(
          BaseOptions(
            baseUrl: baseUrl,
            connectTimeout: const Duration(seconds: 15),
            receiveTimeout: const Duration(seconds: 15),
            headers: {
              'Content-Type': 'application/json',
            },
          ),
        ) {
    if (kDebugMode) {
      dio.interceptors.add(LogInterceptor(
        requestHeader: true,
        requestBody: true,
        responseBody: true,
        responseHeader: false,
        error: true,
      ));
    }
  }

  static AppException handleError(dynamic error) {
    if (error is DioException) {
      switch (error.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
        case DioExceptionType.connectionError:
          return NetworkException('Não foi possível conectar ao servidor. Verifique sua conexão.');
        case DioExceptionType.badResponse:
          final statusCode = error.response?.statusCode;
          if (statusCode == 404) {
            return NotFoundException('Recurso não encontrado no servidor.');
          } else if (statusCode != null && statusCode >= 500) {
            return ServerException('Erro interno do servidor. Tente novamente mais tarde.');
          }
          final errorData = error.response?.data;
          if (errorData is Map && errorData.containsKey('error')) {
            return ServerException(errorData['error'].toString());
          }
          return ServerException('Erro de servidor ($statusCode).');
        default:
          return UnknownException('Ocorreu um erro inesperado na comunicação com o servidor.');
      }
    }
    return UnknownException(error.toString());
  }
}
