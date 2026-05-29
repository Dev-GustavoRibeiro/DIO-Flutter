import 'package:flutter/material.dart';
import '../models/room_model.dart';
import '../repositories/chat_repository.dart';

class ChatController extends ChangeNotifier {
  final ChatRepository _chatRepository;

  ChatController({required ChatRepository chatRepository})
      : _chatRepository = chatRepository;

  String _userName = '';
  String get userName => _userName;

  RoomModel? _selectedRoom;
  RoomModel? get selectedRoom => _selectedRoom;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String? message) {
    _errorMessage = message;
    notifyListeners();
  }

  void selectRoom(RoomModel? room) {
    _selectedRoom = room;
    notifyListeners();
  }

  void setUserName(String name) {
    _userName = name.trim();
    notifyListeners();
  }

  Future<bool> createRoom(String name, String description) async {
    _setLoading(true);
    _setError(null);
    try {
      await _chatRepository.createRoom(name, description);
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> sendMessage(String text) async {
    if (_selectedRoom == null) {
      _setError('Nenhuma sala de chat ativa selecionada.');
      return false;
    }
    if (text.trim().isEmpty) return false;

    try {
      await _chatRepository.sendMessage(
        roomId: _selectedRoom!.id,
        text: text.trim(),
        authorName: _userName,
      );
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    }
  }
}
