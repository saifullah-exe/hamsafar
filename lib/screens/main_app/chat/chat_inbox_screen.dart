import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../models/match_model.dart';
import '../../../models/user_model.dart';
import '../../../services/chat_service.dart';
import '../../../theme/colors.dart';
import 'chat_room_screen.dart';

class ChatInboxScreen extends StatelessWidget {
  final String currentUserId;
  final ChatService _chatService = ChatService();

  ChatInboxScreen({super.key, required this.currentUserId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          "Messages",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.kPrimaryPink),
        // REMOVED: actions: [IconButton(...)]
      ),
      body: StreamBuilder<List<MatchModel>>(
        stream: _chatService.getMatchesStream(currentUserId),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.kPrimaryPink),
            );
          }

          final matches = snapshot.data ?? [];

          if (matches.isEmpty) {
            return _buildEmptyState();
          }

          return ListView.separated(
            itemCount: matches.length,
            separatorBuilder: (ctx, i) => const Divider(height: 1, indent: 70),
            itemBuilder: (context, index) {
              final match = matches[index];
              final otherUserId = match.users.firstWhere(
                (uid) => uid != currentUserId,
                orElse: () => "",
              );

              if (otherUserId.isEmpty) return const SizedBox();

              return _ChatInboxTile(
                otherUserId: otherUserId,
                match: match,
                currentUserId: currentUserId,
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.mark_chat_unread_outlined, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 15),
          Text(
            "No matches yet",
            style: TextStyle(color: Colors.grey[600], fontSize: 18),
          ),
        ],
      ),
    );
  }
}

class _ChatInboxTile extends StatelessWidget {
  final String otherUserId;
  final MatchModel match;
  final String currentUserId;

  const _ChatInboxTile({
    required this.otherUserId,
    required this.match,
    required this.currentUserId,
  });

  Future<UserModel?> _fetchUserProfile() async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(otherUserId)
          .get();
      if (doc.exists && doc.data() != null) {
        return UserModel.fromMap(doc.data()!);
      }
    } catch (e) {
      print("Error fetching user $otherUserId: $e");
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<UserModel?>(
      future: _fetchUserProfile(),
      builder: (context, snapshot) {
        String displayName = "Loading...";
        String? photoUrl;

        if (snapshot.hasData && snapshot.data != null) {
          final user = snapshot.data!;
          displayName = user.name;
          photoUrl = user.profilePicUrl;
        }

        return ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          leading: CircleAvatar(
            radius: 28,
            backgroundColor: AppColors.kLightPlaceholder,
            backgroundImage: photoUrl != null ? NetworkImage(photoUrl) : null,
            child: photoUrl == null
                ? const Icon(Icons.person, color: AppColors.kPrimaryPink)
                : null,
          ),
          title: Text(
            displayName,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          subtitle: Text(
            match.lastMessage,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: Colors.grey[600], fontWeight: FontWeight.normal),
          ),
          trailing: Text(
            _formatTimestamp(match.lastMessageTime),
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ChatRoomScreen(
                  matchId: match.id,
                  currentUserId: currentUserId,
                  otherUserId: otherUserId,
                ),
              ),
            );
          },
        );
      },
    );
  }

  String _formatTimestamp(dynamic timestamp) {
    if (timestamp == null) return "";
    DateTime date = timestamp.toDate();
    final now = DateTime.now();
    if (date.year == now.year && date.month == now.month && date.day == now.day) {
      return "${date.hour}:${date.minute.toString().padLeft(2, '0')}";
    }
    return "${date.day}/${date.month}";
  }
}