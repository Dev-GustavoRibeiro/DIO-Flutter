import 'dart:convert';
import 'package:dio/dio.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/network/back4app_client.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/network/viacep_client.dart';
import '../models/cep_model.dart';

class CepRepository {
  final Back4AppClient _back4AppClient;
  final ViaCepClient _viaCepClient;

  CepRepository({
    required Back4AppClient back4AppClient,
    required ViaCepClient viaCepClient,
  })  : _back4AppClient = back4AppClient,
        _viaCepClient = viaCepClient;

  Future<CepModel> getCepFromViaCep(String cep) async {
    try {
      final cleanCep = cep.replaceAll(RegExp(r'\D'), '');
      final response = await _viaCepClient.dio.get('/$cleanCep/json');
      
      if (response.data == null || response.data['erro'] == true) {
        throw NotFoundException('CEP não encontrado na base do ViaCEP.');
      }
      
      return CepModel.fromJson(response.data);
    } catch (e) {
      if (e is AppException) rethrow;
      throw DioClient.handleError(e);
    }
  }

  Future<List<CepModel>> getAllCeps() async {
    try {
      final response = await _back4AppClient.dio.get('/classes/Cep');
      final results = response.data['results'] as List?;
      if (results == null) return [];
      return results.map((json) => CepModel.fromJson(json)).toList();
    } catch (e) {
      throw DioClient.handleError(e);
    }
  }

  Future<CepModel?> findCepByNumber(String cep) async {
    try {
      final cleanCep = cep.replaceAll(RegExp(r'\D'), '');
      final whereClause = jsonEncode({'cep': cleanCep});
      
      final response = await _back4AppClient.dio.get(
        '/classes/Cep',
        queryParameters: {'where': whereClause},
      );
      
      final results = response.data['results'] as List?;
      if (results == null || results.isEmpty) {
        return null;
      }
      return CepModel.fromJson(results.first);
    } catch (e) {
      throw DioClient.handleError(e);
    }
  }

  Future<CepModel> createCep(CepModel cep) async {
    try {
      final response = await _back4AppClient.dio.post(
        '/classes/Cep',
        data: cep.toJson(),
      );
      
      final objectId = response.data['objectId'] as String;
      return cep.copyWith(objectId: objectId);
    } catch (e) {
      throw DioClient.handleError(e);
    }
  }

  Future<CepModel> updateCep(CepModel cep) async {
    if (cep.objectId == null) {
      throw ValidationException('ID de objeto inválido para atualização.');
    }
    try {
      await _back4AppClient.dio.put(
        '/classes/Cep/${cep.objectId}',
        data: cep.toJson(),
      );
      return cep;
    } catch (e) {
      throw DioClient.handleError(e);
    }
  }

  Future<void> deleteCep(String objectId) async {
    try {
      await _back4AppClient.dio.delete('/classes/Cep/$objectId');
    } catch (e) {
      throw DioClient.handleError(e);
    }
  }
}
