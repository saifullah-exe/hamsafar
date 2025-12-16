import 'package:cloud_firestore/cloud_firestore.dart';

class MatchModel {
  final String id; // docId (user1Id_user2Id)
  final List<String> users; // [uid1, uid2]
  final String lastMessage;
  final Timestamp lastMessageTime;

  MatchModel({
    required this.id,
    required this.users,
    required this.lastMessage,
    required this.lastMessageTime,
  });

  Map<String, dynamic> toMap() => {
    'users': users,
    'lastMessage': lastMessage,
    'lastMessageTime': lastMessageTime,
  };

  factory MatchModel.fromMap(Map<String, dynamic> map, String docId) {
    return MatchModel(
      id: docId,
      users: List<String>.from(map['users'] ?? []),
      lastMessage: map['lastMessage'] ?? '',
      lastMessageTime: map['lastMessageTime'] ?? Timestamp.now(),
    );
  }
}
