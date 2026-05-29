import 'package:cloud_firestore/cloud_firestore.dart';

class MessageModel {
  final String id;
  final String text;
  final String authorName;
  final DateTime? createdAt;

  MessageModel({
    required this.id,
    required this.text,
    required this.authorName,
    this.createdAt,
  });

  factory MessageModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};

    DateTime? created;
    final rawCreated = data['createdAt'];
    if (rawCreated is Timestamp) {
      created = rawCreated.toDate();
    }

    return MessageModel(
      id: doc.id,
      text: data['text']?.toString() ?? '',
      authorName: data['authorName']?.toString() ?? '',
      createdAt: created,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'text': text,
      'authorName': authorName,
      'createdAt': createdAt != null ? Timestamp.fromDate(createdAt!) : FieldValue.serverTimestamp(),
    };
  }
}
