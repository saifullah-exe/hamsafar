import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../models/message_model.dart';
import '../../../models/user_model.dart';
import '../../../services/chat_service.dart';
import '../../../services/llm_service.dart'; // <--- IMPORT THIS
import '../../../theme/colors.dart';
import '../profile/profile_screen.dart';
import '../payment_screen.dart';

class ChatRoomScreen extends StatefulWidget {
  final String matchId;
  final String currentUserId;
  final String otherUserId;

  const ChatRoomScreen({
    super.key,
    required this.matchId,
    required this.currentUserId,
    required this.otherUserId,
  });

  @override
  State<ChatRoomScreen> createState() => _ChatRoomScreenState();
}

class _ChatRoomScreenState extends State<ChatRoomScreen> {
  final ChatService _chatService = ChatService();
  final TextEditingController _controller = TextEditingController();

  UserModel? _otherUserProfile;
  bool _isSending = false; // <--- To show loading state

  @override
  void initState() {
    super.initState();
    _chatService.markMessagesAsRead(widget.matchId, widget.currentUserId);
    _fetchOtherUser();
  }

  Future<void> _fetchOtherUser() async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(widget.otherUserId)
          .get();

      if (doc.exists && doc.data() != null) {
        if (mounted) {
          setState(() {
            _otherUserProfile = UserModel.fromMap(doc.data()!);
          });
        }
      }
    } catch (e) {
      print("Error fetching chat header info: $e");
    }
  }

  Future<void> _sendMessage() async {
    String text = _controller.text.trim();
    if (text.isEmpty) return;

    setState(() => _isSending = true); // Start Loading

    // 1. Check with LLM
    bool isSafe = await LlmService.checkContentSafety(text);
    print("Is message safe? $isSafe");
    if (!isSafe) {
      // Block the message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Message blocked: Inappropriate content detected."),
            backgroundColor: Colors.red,
          ),
        );
        setState(() => _isSending = false);
      }
      return;
    }

    // 2. If Safe, Send to Firebase
    final newMessage = MessageModel(
      senderId: widget.currentUserId,
      text: text,
      timestamp: Timestamp.now(),
      type: 'text',
      isRead: false,
    );

    await _chatService.sendMessage(widget.matchId, newMessage);

    if (mounted) {
      _controller.clear();
      setState(() => _isSending = false); // Stop Loading
    }
  }

  void _navigateToProfile() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProfileScreen(userId: widget.otherUserId),
      ),
    );
  }

  void _showDeleteDialog(String messageId) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.delete_outline_rounded,
                  color: Colors.redAccent,
                  size: 32,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                "Delete Message?",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                "Are you sure you want to remove this message?",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: Colors.grey[600]),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        side: BorderSide(color: Colors.grey.shade300),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        "Cancel",
                        style: TextStyle(color: Colors.black),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        _chatService.deleteMessage(widget.matchId, messageId);
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.redAccent,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        "Delete",
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        iconTheme: const IconThemeData(color: AppColors.kPrimaryPink),
        titleSpacing: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.call, color: AppColors.kPrimaryPink),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PaymentScreen()),
              );
            },
          ),
          const SizedBox(width: 10),
        ],
        title: InkWell(
          onTap: _navigateToProfile,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 4.0),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: AppColors.kLightPlaceholder,
                  backgroundImage: _otherUserProfile?.profilePicUrl != null
                      ? NetworkImage(_otherUserProfile!.profilePicUrl!)
                      : null,
                  child: _otherUserProfile?.profilePicUrl == null
                      ? const Icon(
                          Icons.person,
                          size: 20,
                          color: AppColors.kPrimaryPink,
                        )
                      : null,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _otherUserProfile?.name ?? "Loading...",
                        style: const TextStyle(
                          color: Colors.black,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const Text(
                        "Tap to view profile",
                        style: TextStyle(color: Colors.grey, fontSize: 10),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<List<MessageModel>>(
              stream: _chatService.getMessagesStream(widget.matchId),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(
                      color: AppColors.kPrimaryPink,
                    ),
                  );
                }
                if (snapshot.hasError) {
                  return Center(child: Text("Error: ${snapshot.error}"));
                }

                final messages = snapshot.data ?? [];

                if (messages.isEmpty) {
                  return const Center(
                    child: Text(
                      "Say Assalamu Alaikum! 👋",
                      style: TextStyle(color: Colors.grey),
                    ),
                  );
                }

                if (messages.isNotEmpty &&
                    messages.first.senderId != widget.currentUserId &&
                    !messages.first.isRead) {
                  _chatService.markMessagesAsRead(
                    widget.matchId,
                    widget.currentUserId,
                  );
                }

                return ListView.builder(
                  reverse: true,
                  padding: const EdgeInsets.all(10),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final msg = messages[index];
                    final isMe = msg.senderId == widget.currentUserId;

                    return GestureDetector(
                      onLongPress: () {
                        if (isMe) _showDeleteDialog(msg.id!);
                      },
                      child: Align(
                        alignment: isMe
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.symmetric(
                            vertical: 4,
                            horizontal: 8,
                          ),
                          constraints: BoxConstraints(
                            maxWidth: MediaQuery.of(context).size.width * 0.75,
                          ),
                          padding: const EdgeInsets.symmetric(
                            vertical: 10,
                            horizontal: 14,
                          ),
                          decoration: BoxDecoration(
                            color: isMe
                                ? AppColors.kPrimaryPink
                                : AppColors.kLightPlaceholder,
                            borderRadius: BorderRadius.only(
                              topLeft: const Radius.circular(12),
                              topRight: const Radius.circular(12),
                              bottomLeft: isMe
                                  ? const Radius.circular(12)
                                  : Radius.zero,
                              bottomRight: isMe
                                  ? Radius.zero
                                  : const Radius.circular(12),
                            ),
                          ),
                          child: Stack(
                            children: [
                              Padding(
                                padding: EdgeInsets.only(
                                  bottom: isMe ? 10.0 : 0,
                                  right: isMe ? 20.0 : 0,
                                ),
                                child: Text(
                                  msg.text,
                                  style: TextStyle(
                                    color: isMe ? Colors.white : Colors.black87,
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                              if (isMe)
                                Positioned(
                                  bottom: 0,
                                  right: 0,
                                  child: Icon(
                                    Icons.done_all,
                                    size: 16,
                                    color: msg.isRead
                                        ? Colors.blue[100]
                                        : Colors.white60,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    enabled: !_isSending, // Disable input while checking
                    decoration: InputDecoration(
                      hintText: _isSending
                          ? "Checking safety..."
                          : "Type a message...",
                      filled: true,
                      fillColor: AppColors.kSplashBackground.withOpacity(0.3),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 10,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                CircleAvatar(
                  backgroundColor: _isSending
                      ? Colors.grey
                      : AppColors.kPrimaryPink,
                  child: _isSending
                      ? const Padding(
                          padding: EdgeInsets.all(10.0),
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : IconButton(
                          icon: const Icon(
                            Icons.send,
                            color: Colors.white,
                            size: 20,
                          ),
                          onPressed: _sendMessage,
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
