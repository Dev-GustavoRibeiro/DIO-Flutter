import 'package:dio/dio.dart';
import '../env/env_config.dart';
import 'dio_client.dart';

class Back4AppClient {
  final DioClient _dioClient;

  Back4AppClient() : _dioClient = DioClient(baseUrl: EnvConfig.back4AppBaseUrl) {
    _dioClient.dio.options.headers.addAll({
      'X-Parse-Application-Id': EnvConfig.back4AppAppId,
      'X-Parse-REST-API-Key': EnvConfig.back4AppRestApiKey,
    });
  }

  Dio get dio => _dioClient.dio;
}
