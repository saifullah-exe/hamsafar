import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import '../../../models/user_model.dart';
import '../../../theme/colors.dart';

class EditProfileScreen extends StatefulWidget {
  final UserModel user;
  const EditProfileScreen({super.key, required this.user});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final ImagePicker _picker = ImagePicker();
  bool _isLoading = false;

  // Controllers
  late TextEditingController _nameController;
  late TextEditingController _bioController;
  late TextEditingController _professionController;
  late TextEditingController _cityController;
  late TextEditingController _countryController;
  late TextEditingController _ageController;
  late TextEditingController _heightController;
  late TextEditingController _educationController;
  late TextEditingController _appearanceController;

  // Dropdown Values
  String? _gender;
  String? _religion;
  String? _sect;
  String? _maritalStatus;
  String? _prayerLevel;

  // Image State
  File? _newProfilePic;
  List<String> _currentPhotoUrls = [];
  final List<File> _newGalleryImages = [];

  @override
  void initState() {
    super.initState();
    // Initialize Text Fields
    _nameController = TextEditingController(text: widget.user.name);
    _bioController = TextEditingController(
      text: widget.user.bio ?? widget.user.familyInfo,
    );
    _professionController = TextEditingController(text: widget.user.profession);
    _cityController = TextEditingController(text: widget.user.city);
    _countryController = TextEditingController(text: widget.user.country);
    _ageController = TextEditingController(text: widget.user.age.toString());
    _heightController = TextEditingController(
      text: widget.user.height?.toString() ?? "",
    );
    _educationController = TextEditingController(text: widget.user.education);
    _appearanceController = TextEditingController(text: widget.user.appearance);

    // Initialize Dropdowns
    _gender = widget.user.gender;
    _religion = widget.user.religion;
    _sect = widget.user.sect;
    _maritalStatus = widget.user.maritalStatus;
    _prayerLevel = widget.user.prayerLevel;

    // Initialize Images
    _currentPhotoUrls = List.from(widget.user.photoUrls);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _bioController.dispose();
    _professionController.dispose();
    _cityController.dispose();
    _countryController.dispose();
    _ageController.dispose();
    _heightController.dispose();
    _educationController.dispose();
    _appearanceController.dispose();
    super.dispose();
  }

  // --- Image Logic ---
  Future<void> _pickProfileImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() => _newProfilePic = File(image.path));
    }
  }

  Future<void> _pickGalleryImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() => _newGalleryImages.add(File(image.path)));
    }
  }

  void _removeCurrentPhoto(int index) {
    setState(() {
      _currentPhotoUrls.removeAt(index);
    });
  }

  void _removeNewGalleryImage(int index) {
    setState(() => _newGalleryImages.removeAt(index));
  }

  // --- Save Logic ---
  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      final storageRef = FirebaseStorage.instance.ref();
      String? newProfileUrl = widget.user.profilePicUrl;

      // 1. Upload New Profile Pic
      if (_newProfilePic != null) {
        final profileRef = storageRef.child(
          'user_images/${widget.user.uid}/profile_${DateTime.now().millisecondsSinceEpoch}.jpg',
        );
        await profileRef.putFile(_newProfilePic!);
        newProfileUrl = await profileRef.getDownloadURL();
      }

      // 2. Upload New Gallery Images
      for (var file in _newGalleryImages) {
        final photoRef = storageRef.child(
          'user_images/${widget.user.uid}/photo_${DateTime.now().millisecondsSinceEpoch}.jpg',
        );
        await photoRef.putFile(file);
        String url = await photoRef.getDownloadURL();
        _currentPhotoUrls.add(url);
      }

      // 3. Update Firestore
      await FirebaseFirestore.instance
          .collection('users')
          .doc(widget.user.uid)
          .update({
            'name': _nameController.text.trim(),
            'age': int.tryParse(_ageController.text) ?? 18,
            'gender': _gender,
            'height': int.tryParse(_heightController.text),
            'bio': _bioController.text.trim(),
            'familyInfo': _bioController.text
                .trim(), // Sync bio with familyInfo
            'profession': _professionController.text.trim(),
            'city': _cityController.text.trim(),
            'country': _countryController.text.trim(),
            'education': _educationController.text.trim(),
            'appearance': _appearanceController.text.trim(),
            'religion': _religion,
            'sect': (_religion == 'Islam') ? _sect : null,
            'prayerLevel': (_religion == 'Islam') ? _prayerLevel : null,
            'maritalStatus': _maritalStatus,
            'profilePicUrl': newProfileUrl,
            'photoUrls': _currentPhotoUrls,
          });

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Profile Updated!"),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Error: $e")));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          "Edit Profile",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
        actions: [
          TextButton(
            onPressed: _isLoading ? null : _saveProfile,
            child: _isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.kPrimaryPink,
                    ),
                  )
                : const Text(
                    "Save",
                    style: TextStyle(
                      color: AppColors.kPrimaryPink,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        physics: const BouncingScrollPhysics(),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- Profile Pic ---
              Center(
                child: GestureDetector(
                  onTap: _pickProfileImage,
                  child: Stack(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.kPrimaryPink,
                            width: 2,
                          ),
                        ),
                        child: CircleAvatar(
                          radius: 55,
                          backgroundImage: _newProfilePic != null
                              ? FileImage(_newProfilePic!)
                              : (widget.user.profilePicUrl != null
                                        ? NetworkImage(
                                            widget.user.profilePicUrl!,
                                          )
                                        : null)
                                    as ImageProvider?,
                          backgroundColor: Colors.grey[200],
                          child:
                              _newProfilePic == null &&
                                  widget.user.profilePicUrl == null
                              ? const Icon(
                                  Icons.person,
                                  size: 50,
                                  color: Colors.grey,
                                )
                              : null,
                        ),
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: CircleAvatar(
                          radius: 18,
                          backgroundColor: AppColors.kPrimaryPink,
                          child: const Icon(
                            Icons.camera_alt,
                            size: 18,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 30),

              // --- Basic Info ---
              _buildSectionTitle("Basic Info"),
              _buildTextField("Name", _nameController),
              Row(
                children: [
                  Expanded(
                    child: _buildTextField(
                      "Age",
                      _ageController,
                      isNumber: true,
                    ),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: _buildTextField(
                      "Height (cm)",
                      _heightController,
                      isNumber: true,
                    ),
                  ),
                ],
              ),
              _buildDropdown(
                "Gender",
                ["Male", "Female"],
                _gender,
                (val) => setState(() => _gender = val),
              ),

              // --- Location ---
              _buildSectionTitle("Location"),
              Row(
                children: [
                  Expanded(child: _buildTextField("City", _cityController)),
                  const SizedBox(width: 15),
                  Expanded(
                    child: _buildTextField("Country", _countryController),
                  ),
                ],
              ),

              // --- Career & Edu ---
              _buildSectionTitle("Career & Education"),
              _buildTextField("Profession", _professionController),
              _buildTextField("Education", _educationController),

              // --- Faith ---
              _buildSectionTitle("Faith & Background"),
              _buildDropdown(
                "Religion",
                ["Islam", "Christianity", "Hinduism", "Sikhism", "Other"],
                _religion,
                (val) {
                  setState(() {
                    _religion = val;
                    if (val != "Islam") {
                      _sect = null;
                      _prayerLevel = null;
                    }
                  });
                },
              ),
              if (_religion == "Islam") ...[
                _buildDropdown(
                  "Sect",
                  ["Sunni", "Shia", "Salafi", "Just Muslim"],
                  _sect,
                  (val) => setState(() => _sect = val),
                ),
                _buildDropdown(
                  "Prayer Level",
                  ["Always", "Sometimes", "Friday Only", "Never"],
                  _prayerLevel,
                  (val) => setState(() => _prayerLevel = val),
                ),
              ],
              _buildDropdown(
                "Marital Status",
                ["Single", "Divorced", "Widowed"],
                _maritalStatus,
                (val) => setState(() => _maritalStatus = val),
              ),

              // --- Bio ---
              _buildSectionTitle("About Me"),
              _buildTextField("Appearance", _appearanceController),
              _buildTextField("Bio", _bioController, maxLines: 4),

              // --- Gallery ---
              _buildSectionTitle("Gallery"),
              SizedBox(
                height: 110,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    // Add Button
                    GestureDetector(
                      onTap: _pickGalleryImage,
                      child: Container(
                        width: 80,
                        margin: const EdgeInsets.only(
                          right: 10,
                          top: 5,
                          bottom: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.kSplashBackground.withOpacity(0.5),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: AppColors.kPrimaryPink.withOpacity(0.5),
                            width: 1,
                            style: BorderStyle.solid,
                          ),
                        ),
                        child: const Icon(
                          Icons.add,
                          color: AppColors.kPrimaryPink,
                          size: 30,
                        ),
                      ),
                    ),
                    // Existing Photos
                    ..._currentPhotoUrls.asMap().entries.map((entry) {
                      return _buildImageThumb(
                        imageProvider: NetworkImage(entry.value),
                        onRemove: () => _removeCurrentPhoto(entry.key),
                      );
                    }),
                    // New Photos
                    ..._newGalleryImages.asMap().entries.map((entry) {
                      return _buildImageThumb(
                        imageProvider: FileImage(entry.value),
                        onRemove: () => _removeNewGalleryImage(entry.key),
                      );
                    }),
                  ],
                ),
              ),
              const SizedBox(height: 50),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImageThumb({
    required ImageProvider imageProvider,
    required VoidCallback onRemove,
  }) {
    return Stack(
      children: [
        Container(
          width: 80,
          margin: const EdgeInsets.only(right: 10, top: 5, bottom: 5),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            image: DecorationImage(image: imageProvider, fit: BoxFit.cover),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
        ),
        Positioned(
          top: 0,
          right: 5,
          child: GestureDetector(
            onTap: onRemove,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(
                color: Colors.red,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.close, size: 10, color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 25, bottom: 12),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w700,
          color: Colors.black87,
        ),
      ),
    );
  }

  Widget _buildTextField(
    String label,
    TextEditingController controller, {
    int maxLines = 1,
    bool isNumber = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: isNumber ? TextInputType.number : TextInputType.text,
        validator: (val) => val!.isEmpty ? "Required" : null,
        style: const TextStyle(fontWeight: FontWeight.w500),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(color: Colors.grey[600]),
          filled: true,
          fillColor: Colors.grey[50],
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey[200]!),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.kPrimaryPink),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.redAccent),
          ),
        ),
      ),
    );
  }

  Widget _buildDropdown(
    String label,
    List<String> items,
    String? currentValue,
    Function(String?) onChanged,
  ) {
    // FIX: Dynamically add missing values to prevent crash
    Set<String> uniqueItems = {...items};
    if (currentValue != null && currentValue.isNotEmpty) {
      uniqueItems.add(currentValue);
    }
    List<String> finalItems = uniqueItems.toList();

    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: DropdownButtonFormField<String>(
        value: currentValue,
        items: finalItems
            .map((e) => DropdownMenuItem(value: e, child: Text(e)))
            .toList(),
        onChanged: onChanged,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(color: Colors.grey[600]),
          filled: true,
          fillColor: Colors.grey[50],
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey[200]!),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.kPrimaryPink),
          ),
        ),
      ),
    );
  }
}
