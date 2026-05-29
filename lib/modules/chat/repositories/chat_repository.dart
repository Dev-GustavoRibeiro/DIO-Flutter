import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/message_model.dart';
import '../models/room_model.dart';
class ChatRepository {
  FirebaseFirestore get _firestore => FirebaseFirestore.instance;

  Stream<List<RoomModel>> watchRooms() {
    return _firestore
        .collection('rooms')
        .orderBy('lastMessageAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => RoomModel.fromFirestore(doc)).toList();
    });
  }

  Future<void> createRoom(String name, String description) async {
    try {
      await _firestore.collection('rooms').add({
        'name': name,
        'description': description,
        'lastMessage': 'Nenhuma mensagem enviada.',
        'lastMessageAt': FieldValue.serverTimestamp(),
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      rethrow;
    }
  }

  Stream<List<MessageModel>> watchMessages(String roomId) {
    return _firestore
        .collection('rooms')
        .doc(roomId)
        .collection('messages')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => MessageModel.fromFirestore(doc)).toList();
    });
  }

  Future<void> sendMessage({
    required String roomId,
    required String text,
    required String authorName,
  }) async {
    try {
      final batch = _firestore.batch();
      
      final msgRef = _firestore
          .collection('rooms')
          .doc(roomId)
          .collection('messages')
          .doc();
          
      final roomRef = _firestore.collection('rooms').doc(roomId);

      batch.set(msgRef, {
        'text': text,
        'authorName': authorName,
        'createdAt': FieldValue.serverTimestamp(),
      });

      batch.update(roomRef, {
        'lastMessage': text,
        'lastMessageAt': FieldValue.serverTimestamp(),
      });

      await batch.commit();
    } catch (e) {
      rethrow;
    }
  }
}
