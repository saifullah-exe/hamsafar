import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../../viewmodels/onboarding_viewmodel.dart';
import '../../models/user_model.dart';
import '../../theme/colors.dart';

class ReviewScreen extends StatefulWidget {
  const ReviewScreen({super.key});

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  bool _isLoading = false;

  Future<void> _handleSubmitProfile() async {
    setState(() => _isLoading = true);

    final viewModel = Provider.of<OnboardingViewModel>(context, listen: false);
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Error: Not logged in!')),
        );
        setState(() => _isLoading = false);
      }
      return;
    }

    try {
      // 1. Upload Images
      final storageRef = FirebaseStorage.instance.ref();
      String? profilePicUrl;
      List<String> otherImageUrls = [];

      // Upload Profile Pic
      if (viewModel.profilePic != null) {
        final profileRef =
            storageRef.child('user_images/${user.uid}/profile.jpg');
        await profileRef.putFile(viewModel.profilePic!);
        profilePicUrl = await profileRef.getDownloadURL();
      }

      // Upload Gallery Images
      for (int i = 0; i < viewModel.otherImages.length; i++) {
        final String timestamp =
            DateTime.now().millisecondsSinceEpoch.toString();
        final otherRef =
            storageRef.child('user_images/${user.uid}/other_${i}_$timestamp.jpg');
        await otherRef.putFile(viewModel.otherImages[i]);
        String url = await otherRef.getDownloadURL();
        otherImageUrls.add(url);
      }

      // 2. Create User Model
      UserModel finalProfile = UserModel(
        uid: user.uid,
        name: viewModel.name ?? 'N/A',
        email: viewModel.email ?? user.email ?? 'N/A',
        phone: viewModel.phone,
        age: viewModel.age,
        gender: viewModel.gender ?? 'N/A',
        hobbies: viewModel.hobbies,
        profilePicUrl: profilePicUrl,
        photoUrls: otherImageUrls,

        // Religion & Culture
        religion: viewModel.religion,
        // CONDITIONAL FIELDS: Only save these if religion is Islam, else null
        sect: (viewModel.religion == 'Islam') ? viewModel.sect : null,
        prayerLevel: (viewModel.religion == 'Islam') ? viewModel.prayerLevel : null,
        
        appearance: viewModel.appearance,
        maritalStatus: viewModel.maritalStatus,

        // Physical & Location
        height: (viewModel.height != null && viewModel.height!.isNotEmpty)
            ? int.tryParse(viewModel.height!)
            : null,
        city: viewModel.city,
        country: viewModel.country,

        // Professional
        profession: viewModel.profession,
        education: viewModel.education,

        // Personal
        bio: viewModel.familyInfo,
        familyInfo: viewModel.familyInfo,

        // System
        createdAt: Timestamp.now(),
        isProfileComplete: true,
        isVerified: false,
        likedBy: [],
        matches: [],
        isPhotosBlurred: false,
      );

      // 3. Save to Firestore
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .set(finalProfile.toMap());

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profile Created Successfully!'),
            backgroundColor: Colors.green,
          ),
        );

        // Navigate to Main App (Pop all onboarding screens)
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
    } catch (e) {
      print('Error saving profile: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}')),
        );
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = Provider.of<OnboardingViewModel>(context);
    final bool isMuslim = viewModel.religion == 'Islam';

    return Scaffold(
      backgroundColor: AppColors.kSplashBackground,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.kPrimaryPink),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Review Profile',
          style: TextStyle(
              color: AppColors.kPrimaryPink, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 10),
          child: Column(
            children: [
              // --- Profile Picture Preview ---
              Stack(
                alignment: Alignment.bottomRight,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border:
                          Border.all(color: AppColors.kPrimaryPink, width: 3),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 15,
                          offset: const Offset(0, 8),
                        )
                      ],
                    ),
                    child: CircleAvatar(
                      radius: 65,
                      backgroundColor: Colors.white,
                      backgroundImage: viewModel.profilePic != null
                          ? FileImage(viewModel.profilePic!)
                          : null,
                      child: viewModel.profilePic == null
                          ? const Icon(Icons.person,
                              size: 60, color: Colors.grey)
                          : null,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: const BoxDecoration(
                      color: AppColors.kPrimaryPink,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.check, color: Colors.white, size: 20),
                  )
                ],
              ),
              const SizedBox(height: 20),
              
              Text(
                viewModel.name ?? "Your Name",
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: Colors.black87,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                "${viewModel.ageDisplay} • ${viewModel.gender ?? 'N/A'}",
                style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 35),

              // --- Info Cards ---
              
              // 1. About You (Location, Height, Marital Status)
              _buildSectionCard("About You", [
                _buildInfoRow(Icons.location_on_outlined, "Location",
                    "${viewModel.city ?? ''}, ${viewModel.country ?? ''}"),
                _buildInfoRow(Icons.height, "Height",
                    viewModel.height != null ? "${viewModel.height} cm" : "N/A"),
                _buildInfoRow(Icons.favorite_border, "Marital Status",
                    viewModel.maritalStatus ?? "N/A"),
              ]),

              // 2. Faith & Background (Conditional Logic Here)
              _buildSectionCard("Faith & Background", [
                _buildInfoRow(Icons.mosque_outlined, "Religion",
                    viewModel.religion ?? "N/A"),
                
                // --- CONDITIONAL RENDERING ---
                if (isMuslim) ...[
                  _buildInfoRow(Icons.category_outlined, "Sect",
                      viewModel.sect ?? "N/A"),
                  _buildInfoRow(Icons.access_time, "Prayer Level",
                      viewModel.prayerLevel ?? "N/A"),
                ],
                
                _buildInfoRow(Icons.face, "Beard/Hijab",
                    viewModel.appearance ?? "N/A"),
              ]),

              // 3. Career & Education
              _buildSectionCard("Career & Education", [
                _buildInfoRow(Icons.work_outline, "Profession",
                    viewModel.profession ?? "N/A"),
                _buildInfoRow(Icons.school_outlined, "Education",
                    viewModel.education ?? "N/A"),
              ]),

              // 4. Bio
              _buildSectionCard("Bio", [
                Padding(
                  padding: const EdgeInsets.only(top: 5),
                  child: Text(
                    viewModel.familyInfo ?? "No bio provided.",
                    style: const TextStyle(
                        fontSize: 15, height: 1.5, color: Colors.black87),
                  ),
                ),
              ]),

              const SizedBox(height: 30),

              // --- Action Button ---
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _handleSubmitProfile,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.kPrimaryPink,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor:
                        AppColors.kAccentPink.withOpacity(0.5),
                    elevation: 8,
                    shadowColor: AppColors.kPrimaryPink.withOpacity(0.4),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          height: 24,
                          width: 24,
                          child: CircularProgressIndicator(
                              strokeWidth: 2.5, color: Colors.white),
                        )
                      : const Text(
                          'Create Profile',
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionCard(String title, List<Widget> children) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.08),
            spreadRadius: 5,
            blurRadius: 20,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppColors.kPrimaryPink,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 20),
          ...children,
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    // Clean up empty location strings like ", "
    if (value.trim() == ",") value = "N/A";

    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.kLightPlaceholder.withOpacity(0.5),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 20, color: AppColors.kPrimaryPink),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[500],
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value.isEmpty ? "N/A" : value,
                  style: const TextStyle(
                    fontSize: 16,
                    color: Colors.black87,
                    fontWeight: FontWeight.w600,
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