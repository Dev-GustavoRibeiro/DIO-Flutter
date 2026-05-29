import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import '../models/contact_model.dart';
import '../repositories/contact_repository.dart';

class ContactController extends ChangeNotifier {
  final ContactRepository _contactRepository;
  final ImagePicker _picker = ImagePicker();

  ContactController({required ContactRepository contactRepository})
      : _contactRepository = contactRepository;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  List<ContactModel> _contacts = [];
  List<ContactModel> get contacts => _contacts;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  String? _selectedImagePath;
  String? get selectedImagePath => _selectedImagePath;

  ContactModel? _selectedContact;
  ContactModel? get selectedContact => _selectedContact;

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String? message) {
    _errorMessage = message;
    notifyListeners();
  }

  void selectContact(ContactModel? contact) {
    _selectedContact = contact;
    _selectedImagePath = contact?.imagePath;
    notifyListeners();
  }

  void clearSelectedImage() {
    _selectedImagePath = null;
    notifyListeners();
  }

  Future<void> loadContacts() async {
    _setLoading(true);
    _setError(null);
    try {
      _contacts = await _contactRepository.getContacts();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> createContact(ContactModel contact) async {
    _setLoading(true);
    _setError(null);
    try {
      final saved = await _contactRepository.createContact(contact);
      _contacts.add(saved);
      notifyListeners();
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> updateContact(ContactModel contact) async {
    _setLoading(true);
    _setError(null);
    try {
      final updated = await _contactRepository.updateContact(contact);
      final index = _contacts.indexWhere((c) => c.objectId == updated.objectId);
      if (index != -1) {
        _contacts[index] = updated;
      }
      notifyListeners();
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> deleteContact(String objectId) async {
    _setLoading(true);
    _setError(null);
    try {
      await _contactRepository.deleteContact(objectId);
      _contacts.removeWhere((c) => c.objectId == objectId);
      notifyListeners();
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> pickImage() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85,
      );
      
      if (image != null) {
        final appDir = await getApplicationDocumentsDirectory();
        final fileName = 'contact_${DateTime.now().millisecondsSinceEpoch}.jpg';
        final savedFile = await File(image.path).copy('${appDir.path}/$fileName');
        _selectedImagePath = savedFile.path;
        notifyListeners();
      }
    } catch (e) {
      _setError('Erro ao selecionar imagem: $e');
    }
  }
}
