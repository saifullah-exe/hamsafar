import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../models/user_model.dart';
import '../../../services/explore_service.dart';
import '../../../theme/colors.dart';
import '../chat/chat_room_screen.dart';
import 'edit_profile_screen.dart';

class ProfileScreen extends StatefulWidget {
  final String userId;

  const ProfileScreen({super.key, required this.userId});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final String currentUserId = FirebaseAuth.instance.currentUser!.uid;
  final ExploreService _exploreService = ExploreService();
  bool get isCurrentUser => widget.userId == currentUserId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _buildAppBar(),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .doc(widget.userId)
            .snapshots(),
        builder: (context, targetSnapshot) {
          if (!targetSnapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.kPrimaryPink),
            );
          }
          if (!targetSnapshot.data!.exists) {
            return const Center(child: Text("User not found"));
          }

          UserModel targetUser = UserModel.fromMap(
            targetSnapshot.data!.data() as Map<String, dynamic>,
          );

          return StreamBuilder<DocumentSnapshot>(
            stream: FirebaseFirestore.instance
                .collection('users')
                .doc(currentUserId)
                .snapshots(),
            builder: (context, mySnapshot) {
              if (!mySnapshot.hasData) return const SizedBox();

              UserModel currentUser = UserModel.fromMap(
                mySnapshot.data!.data() as Map<String, dynamic>,
              );

              return SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(targetUser, currentUser),
                    _buildBioSection(targetUser),
                    _buildDetailsChips(targetUser),
                    const Divider(height: 40, thickness: 1),
                    _buildPhotoGrid(targetUser, currentUser),
                    const SizedBox(height: 40),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      centerTitle: true,
      title: Text(
        isCurrentUser ? "My Profile" : "Profile",
        style: const TextStyle(
          color: Colors.black,
          fontWeight: FontWeight.bold,
          fontSize: 18,
        ),
      ),
      iconTheme: const IconThemeData(color: Colors.black),
      actions: [
        if (isCurrentUser)
          IconButton(
            icon: const Icon(
              Icons.settings_outlined,
              color: AppColors.kPrimaryPink,
            ),
            onPressed: _showSettingsBottomSheet,
          ),
      ],
    );
  }

  Widget _buildHeader(UserModel targetUser, UserModel currentUser) {
    bool isMatched = currentUser.matches.contains(targetUser.uid);
    bool shouldBlur =
        targetUser.isPhotosBlurred && !isCurrentUser && !isMatched;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        children: [
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.kPrimaryPink.withOpacity(0.5),
                width: 3,
              ),
            ),
            padding: const EdgeInsets.all(3),
            child: ClipOval(
              child: ImageFiltered(
                imageFilter: ImageFilter.blur(
                  sigmaX: shouldBlur ? 15 : 0,
                  sigmaY: shouldBlur ? 15 : 0,
                ),
                child: CircleAvatar(
                  radius: 45,
                  backgroundColor: Colors.grey[200],
                  backgroundImage: NetworkImage(
                    targetUser.profilePicUrl ??
                        "https://via.placeholder.com/150",
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildStatItem("Age", "${targetUser.age}"),
                    _buildStatItem(
                      "Height",
                      targetUser.height != null ? "${targetUser.height}" : "-",
                    ),
                    _buildStatItem("City", targetUser.city ?? "-"),
                  ],
                ),
                const SizedBox(height: 15),
                isCurrentUser
                    ? _buildEditButton(targetUser)
                    : _buildSmartButton(targetUser, currentUser),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        Text(label, style: TextStyle(fontSize: 13, color: Colors.grey[600])),
      ],
    );
  }

  // --- SMART BUTTON LOGIC ---
  Widget _buildSmartButton(UserModel targetUser, UserModel currentUser) {
    // 1. MATCHED -> Message
    if (currentUser.matches.contains(targetUser.uid)) {
      return _buildActionButton(
        "Message",
        Icons.chat_bubble,
        AppColors.kPrimaryPink,
        () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ChatRoomScreen(
                matchId: _getMatchId(targetUser.uid),
                currentUserId: currentUserId,
                otherUserId: targetUser.uid,
              ),
            ),
          );
        },
      );
    }

    // 2. I LIKED THEM -> Undo Like (ACTIVE BUTTON)
    if (targetUser.likedBy.contains(currentUserId)) {
      return _buildActionButton(
        "Liked",
        Icons.check,
        Colors.grey, // Grey color to indicate state, but clickable
        () async {
          // Action: UNLIKE
          await _exploreService.unLikeUser(
            currentUser: currentUser,
            targetUser: targetUser,
          );
        },
      );
    }

    // 3. THEY LIKED ME -> Like Back
    if (currentUser.likedBy.contains(targetUser.uid)) {
      return _buildActionButton(
        "Like Back",
        Icons.favorite,
        AppColors.kPrimaryPink,
        () async {
          await _exploreService.handleSwipe(
            currentUser: currentUser,
            targetUser: targetUser,
            type: 'like',
          );
        },
      );
    }

    // 4. NO RELATION -> Like
    return _buildActionButton(
      "Like",
      Icons.favorite_border,
      AppColors.kPrimaryPink,
      () async {
        await _exploreService.handleSwipe(
          currentUser: currentUser,
          targetUser: targetUser,
          type: 'like',
        );
      },
    );
  }

  Widget _buildActionButton(
    String text,
    IconData icon,
    Color color,
    VoidCallback? onTap,
  ) {
    return SizedBox(
      height: 40,
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: onTap,
        icon: Icon(icon, size: 18),
        label: Text(text),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
    );
  }

  Widget _buildEditButton(UserModel user) {
    return SizedBox(
      height: 35,
      width: double.infinity,
      child: OutlinedButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => EditProfileScreen(user: user)),
          );
        },
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: Colors.grey),
          foregroundColor: Colors.black,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        child: const Text("Edit Profile"),
      ),
    );
  }

  Widget _buildBioSection(UserModel user) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            user.name,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
          ),
          if (user.profession != null)
            Text(
              user.profession!,
              style: TextStyle(
                fontSize: 15,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
          const SizedBox(height: 12),
          Text(
            user.bio ?? "No bio available.",
            style: const TextStyle(
              fontSize: 15,
              height: 1.4,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailsChips(UserModel user) {
    List<String> details = [
      if (user.religion != null) user.religion!,
      if (user.sect != null) user.sect!,
      if (user.maritalStatus != null) user.maritalStatus!,
      if (user.education != null) user.education!,
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        children: details.map((detail) {
          return Container(
            margin: const EdgeInsets.only(right: 8),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.kSplashBackground,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: AppColors.kPrimaryPink.withOpacity(0.2),
              ),
            ),
            child: Text(
              detail,
              style: const TextStyle(
                color: AppColors.kPrimaryPink,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildPhotoGrid(UserModel targetUser, UserModel currentUser) {
    bool isMatched = currentUser.matches.contains(targetUser.uid);
    // Unblur if Me OR Matched
    bool shouldBlur =
        targetUser.isPhotosBlurred && !isCurrentUser && !isMatched;

    List<String> allPhotos = [
      if (targetUser.profilePicUrl != null) targetUser.profilePicUrl!,
      ...targetUser.photoUrls,
    ];

    if (allPhotos.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(20.0),
          child: Text("No photos added yet."),
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 2,
        mainAxisSpacing: 2,
      ),
      itemCount: allPhotos.length,
      itemBuilder: (context, index) {
        return GestureDetector(
          onTap: () =>
              _showFullScreenImage(context, allPhotos[index], shouldBlur),
          child: ImageFiltered(
            imageFilter: ImageFilter.blur(
              sigmaX: shouldBlur ? 20 : 0,
              sigmaY: shouldBlur ? 20 : 0,
            ),
            child: Image.network(allPhotos[index], fit: BoxFit.cover),
          ),
        );
      },
    );
  }

  void _showSettingsBottomSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return FutureBuilder<DocumentSnapshot>(
              future: FirebaseFirestore.instance
                  .collection('users')
                  .doc(currentUserId)
                  .get(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(
                    child: CircularProgressIndicator(
                      color: AppColors.kPrimaryPink,
                    ),
                  );
                }
                bool isBlurred = snapshot.data!.get('isPhotosBlurred') ?? false;

                return Padding(
                  padding: const EdgeInsets.all(25.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: Colors.grey[300],
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        "Settings",
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: AppColors.kPrimaryPink,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          color: AppColors.kSplashBackground.withOpacity(0.3),
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(
                            color: AppColors.kPrimaryPink.withOpacity(0.2),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Row(
                              children: [
                                Icon(
                                  Icons.blur_on,
                                  color: AppColors.kPrimaryPink,
                                ),
                                SizedBox(width: 15),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "Blur Photos",
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    Text(
                                      "Halal Mode (Privacy)",
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            Switch(
                              value: isBlurred,
                              activeColor: AppColors.kPrimaryPink,
                              onChanged: (val) async {
                                setModalState(() => isBlurred = val);
                                await FirebaseFirestore.instance
                                    .collection('users')
                                    .doc(currentUserId)
                                    .update({'isPhotosBlurred': val});
                                if (mounted) setState(() {});
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 30),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            await FirebaseAuth.instance.signOut();
                            Navigator.of(
                              // ignore: use_build_context_synchronously
                              context,
                            ).popUntil((route) => route.isFirst);
                          },
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Colors.redAccent),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          icon: const Icon(
                            Icons.logout,
                            color: Colors.redAccent,
                          ),
                          label: const Text(
                            "Log Out",
                            style: TextStyle(
                              color: Colors.redAccent,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  void _showFullScreenImage(BuildContext context, String url, bool isBlurred) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            backgroundColor: Colors.black,
            iconTheme: const IconThemeData(color: Colors.white),
          ),
          body: Center(
            child: ImageFiltered(
              imageFilter: ImageFilter.blur(
                sigmaX: isBlurred ? 30 : 0,
                sigmaY: isBlurred ? 30 : 0,
              ),
              child: Image.network(url),
            ),
          ),
        ),
      ),
    );
  }

  String _getMatchId(String otherId) {
    List<String> ids = [currentUserId, otherId]..sort();
    return "${ids[0]}_${ids[1]}";
  }
}
