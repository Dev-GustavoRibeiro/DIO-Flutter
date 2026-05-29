import 'package:dio/dio.dart';
import '../env/env_config.dart';
import 'dio_client.dart';

class ViaCepClient {
  final DioClient _dioClient;

  ViaCepClient() : _dioClient = DioClient(baseUrl: EnvConfig.viaCepBaseUrl);

  Dio get dio => _dioClient.dio;
}
