import 'package:flutter/material.dart';
import '../../../core/errors/app_exception.dart';
import '../models/cep_model.dart';
import '../repositories/cep_repository.dart';

class CepController extends ChangeNotifier {
  final CepRepository _cepRepository;

  CepController({required CepRepository cepRepository})
      : _cepRepository = cepRepository;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  List<CepModel> _ceps = [];
  List<CepModel> get ceps => _ceps;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  CepModel? _selectedCep;
  CepModel? get selectedCep => _selectedCep;

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String? message) {
    _errorMessage = message;
    notifyListeners();
  }

  void clearError() {
    _setError(null);
  }

  void selectCep(CepModel? cep) {
    _selectedCep = cep;
    notifyListeners();
  }

  Future<void> loadCeps() async {
    _setLoading(true);
    _setError(null);
    try {
      _ceps = await _cepRepository.getAllCeps();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> searchAndSaveCep(String cep) async {
    final cleanCep = cep.replaceAll(RegExp(r'\D'), '');
    if (cleanCep.length != 8) {
      _setError('CEP deve possuir 8 dígitos.');
      return false;
    }

    _setLoading(true);
    _setError(null);
    try {
      // 1. Check if CEP already exists in Back4App
      final existingCep = await _cepRepository.findCepByNumber(cleanCep);
      if (existingCep != null) {
        _setError('Este CEP já está cadastrado.');
        return false;
      }

      // 2. Fetch from ViaCEP
      final viacepResult = await _cepRepository.getCepFromViaCep(cleanCep);

      // 3. Save to Back4App
      final savedCep = await _cepRepository.createCep(viacepResult);
      _ceps.insert(0, savedCep); // Add to the top of list
      notifyListeners();
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> updateCep(CepModel cep) async {
    _setLoading(true);
    _setError(null);
    try {
      final updated = await _cepRepository.updateCep(cep);
      final index = _ceps.indexWhere((c) => c.objectId == updated.objectId);
      if (index != -1) {
        _ceps[index] = updated;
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

  Future<bool> deleteCep(String objectId) async {
    _setLoading(true);
    _setError(null);
    try {
      await _cepRepository.deleteCep(objectId);
      _ceps.removeWhere((c) => c.objectId == objectId);
      notifyListeners();
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }
}
