import '../../../core/network/back4app_client.dart';
import '../../../core/network/dio_client.dart';
import '../models/contact_model.dart';

class ContactRepository {
  final Back4AppClient _back4AppClient;

  ContactRepository({required Back4AppClient back4AppClient})
      : _back4AppClient = back4AppClient;

  Future<List<ContactModel>> getContacts() async {
    try {
      final response = await _back4AppClient.dio.get('/classes/Contact');
      final results = response.data['results'] as List?;
      if (results == null) return [];
      return results.map((json) => ContactModel.fromJson(json)).toList();
    } catch (e) {
      throw DioClient.handleError(e);
    }
  }

  Future<ContactModel> createContact(ContactModel contact) async {
    try {
      final response = await _back4AppClient.dio.post(
        '/classes/Contact',
        data: contact.toJson(),
      );
      final objectId = response.data['objectId'] as String;
      return contact.copyWith(objectId: objectId);
    } catch (e) {
      throw DioClient.handleError(e);
    }
  }

  Future<ContactModel> updateContact(ContactModel contact) async {
    if (contact.objectId == null) {
      throw ArgumentError('ID do contato inválido para atualização.');
    }
    try {
      await _back4AppClient.dio.put(
        '/classes/Contact/${contact.objectId}',
        data: contact.toJson(),
      );
      return contact;
    } catch (e) {
      throw DioClient.handleError(e);
    }
  }

  Future<void> deleteContact(String objectId) async {
    try {
      await _back4AppClient.dio.delete('/classes/Contact/$objectId');
    } catch (e) {
      throw DioClient.handleError(e);
    }
  }
}
