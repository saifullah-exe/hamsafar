import 'package:cloud_firestore/cloud_firestore.dart';

class MessageModel {
  final String? id; // <--- NEW: Store the Firestore Document ID
  final String senderId;
  final String text;
  final Timestamp timestamp;
  final String type;
  final bool isRead;

  MessageModel({
    this.id, // Optional because when sending, we don't have an ID yet
    required this.senderId,
    required this.text,
    required this.timestamp,
    this.type = 'text',
    this.isRead = false,
  });

  Map<String, dynamic> toMap() => {
    'senderId': senderId,
    'text': text,
    'timestamp': timestamp,
    'type': type,
    'isRead': isRead,
  };

  // UPDATED: Now accepts the docId from Firestore
  factory MessageModel.fromMap(Map<String, dynamic> map, String docId) {
    return MessageModel(
      id: docId, // Store it here
      senderId: map['senderId'] ?? '',
      text: map['text'] ?? '',
      timestamp: map['timestamp'] ?? Timestamp.now(),
      type: map['type'] ?? 'text',
      isRead: map['isRead'] ?? false,
    );
  }
}