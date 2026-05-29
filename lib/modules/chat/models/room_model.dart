import 'package:cloud_firestore/cloud_firestore.dart';

class RoomModel {
  final String id;
  final String name;
  final String description;
  final String lastMessage;
  final DateTime? lastMessageAt;
  final DateTime? createdAt;

  RoomModel({
    required this.id,
    required this.name,
    required this.description,
    required this.lastMessage,
    this.lastMessageAt,
    this.createdAt,
  });

  factory RoomModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};

    DateTime? lastMsgAt;
    final rawLastMsgAt = data['lastMessageAt'];
    if (rawLastMsgAt is Timestamp) {
      lastMsgAt = rawLastMsgAt.toDate();
    }

    DateTime? created;
    final rawCreated = data['createdAt'];
    if (rawCreated is Timestamp) {
      created = rawCreated.toDate();
    }

    return RoomModel(
      id: doc.id,
      name: data['name']?.toString() ?? '',
      description: data['description']?.toString() ?? '',
      lastMessage: data['lastMessage']?.toString() ?? '',
      lastMessageAt: lastMsgAt,
      createdAt: created,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'description': description,
      'lastMessage': lastMessage,
      'lastMessageAt': lastMessageAt != null ? Timestamp.fromDate(lastMessageAt!) : null,
      'createdAt': createdAt != null ? Timestamp.fromDate(createdAt!) : null,
    };
  }
}
