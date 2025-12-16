import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String name;
  final String email;
  final String? phone;
  final int age;
  final String gender;
  final List<String> hobbies;
  final String? profilePicUrl;
  final List<String> photoUrls;
  final String? sect;
  final String? appearance;
  final String? maritalStatus;
  final String? prayerLevel;
  final String? religion;
  final int? height;
  final String? city;
  final String? country;
  final String? profession;
  final String? education;
  final String? bio;
  final bool isPhotosBlurred;
  final String? familyInfo;
  final Timestamp createdAt;
  final bool isProfileComplete;
  final List<String> likedBy;
  final List<String> matches;
  final bool isVerified;

  UserModel({
    required this.uid,
    required this.name,
    required this.email,
    this.phone,
    required this.age,
    required this.gender,
    required this.hobbies,
    this.profilePicUrl,
    required this.photoUrls,
    this.sect,
    this.appearance,
    this.maritalStatus,
    this.prayerLevel,
    this.religion,
    this.height,
    this.city,
    this.country,
    this.profession,
    this.education,
    this.bio,
    required this.isPhotosBlurred,
    this.familyInfo,
    required this.createdAt,
    required this.isProfileComplete,
    required this.likedBy,
    required this.matches,
    this.isVerified = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'phone': phone,
      'age': age,
      'gender': gender,
      'hobbies': hobbies,
      'profilePicUrl': profilePicUrl,
      'photoUrls': photoUrls,
      'sect': sect,
      'appearance': appearance,
      'maritalStatus': maritalStatus,
      'prayerLevel': prayerLevel,
      'religion': religion,
      'height': height,
      'city': city,
      'country': country,
      'profession': profession,
      'education': education,
      'bio': bio,
      'isPhotosBlurred': isPhotosBlurred,
      'familyInfo': familyInfo,
      'createdAt': createdAt,
      'isProfileComplete': isProfileComplete,
      'likedBy': likedBy,
      'matches': matches,
      'isVerified': isVerified,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] as String? ?? '', // Added safety fallback
      name: map['name'] as String? ?? 'Unknown',
      email: map['email'] as String? ?? '',
      phone: map['phone'] as String?,

      // Safety: Handle if age is stored as String '25' or int 25
      age: map['age'] is int
          ? map['age'] as int
          : int.tryParse(map['age'].toString()) ?? 18,

      gender: map['gender'] as String? ?? 'Other',
      hobbies: List<String>.from(map['hobbies'] ?? []),
      profilePicUrl: map['profilePicUrl'] as String?,
      photoUrls: List<String>.from(map['photoUrls'] ?? []),
      sect: map['sect'] as String?,
      appearance: map['appearance'] as String?,
      maritalStatus: map['maritalStatus'] as String?,
      prayerLevel: map['prayerLevel'] as String?,
      religion: map['religion'] as String?,

      // --- THE FIX IS HERE ---
      // We check if it's a Number. If not (it's a String "5'5"), we return null
      // instead of crashing. This lets the profile load safely.
      height: map['height'] is int
          ? map['height'] as int
          : int.tryParse(map['height'].toString()),

      // -----------------------
      city: map['city'] as String?,
      country: map['country'] as String?,
      profession: map['profession'] as String?,
      education: map['education'] as String?,
      bio: map['bio'] as String?,
      isPhotosBlurred: map['isPhotosBlurred'] as bool? ?? false,
      familyInfo: map['familyInfo'] as String?,

      // Robust Timestamp handling
      createdAt: map['createdAt'] is Timestamp
          ? map['createdAt'] as Timestamp
          : Timestamp.now(),

      isProfileComplete: map['isProfileComplete'] as bool? ?? false,
      isVerified: map['isVerified'] as bool? ?? false,
      likedBy: List<String>.from(map['likedBy'] ?? []),
      matches: List<String>.from(map['matches'] ?? []),
    );
  }
}
