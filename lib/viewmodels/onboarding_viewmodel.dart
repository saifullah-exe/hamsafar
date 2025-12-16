import 'dart:io';
import 'package:flutter/material.dart';

class OnboardingViewModel extends ChangeNotifier {
  // Screen 1: Name, Email, Phone
  String? name;
  String? email;
  String? phone;

  // Screen 2: Age
  int age = 25;

  // Screen 3: Gender
  String? gender;

  // Screen 4: Hobbies
  List<String> hobbies = [];

  // Screen 5: Images
  File? profilePic;
  List<File> otherImages = [];

  // Screen 6: Lifestyle (sect, hijab, beard, prayer)
  String? sect;
  String? appearance; // For hijab/beard
  String? prayerLevel;
  String? religion;

  // Screen 7: Personal Info (height, city, country, profession, education)
  String? height;
  String? city;
  String? country;
  String? profession;
  String? education;

  // Screen 8: Family Info
  String? familyInfo;


  String? maritalStatus;

  // Getters
  String get ageDisplay => age.toString();
  String get heightDisplay => height ?? 'Not set';
  String get cityDisplay => city ?? 'Not set';
  String get countryDisplay => country ?? 'Not set';
  String get professionDisplay => profession ?? 'Not set';
  String get educationDisplay => education ?? 'Not set';
  String get religionDisplay => religion ?? 'Not set';
  String get sectDisplay => sect ?? 'Not set';
  String get prayerLevelDisplay => prayerLevel ?? 'Not set';
  String get appearanceDisplay => appearance ?? 'Not set';
  String get familyInfoDisplay => familyInfo ?? 'Not set';
  String get hobbiesDisplay =>
      hobbies.isEmpty ? 'None selected' : hobbies.join(', ');

  

  
  // Setters

  void updateNameEmailPhone({String? n, String? e, String? p}) {
    name = n ?? name;
    email = e ?? email;
    phone = p ?? phone;
    notifyListeners();
  }

  void updateAge(int newAge) {
    age = newAge;
    notifyListeners();
  }

  void updateGender(String newGender) {
    gender = newGender;
    notifyListeners();
  }

  void updateHobbies(List<String> newHobbies) {
    hobbies = newHobbies;
    notifyListeners();
  }

  void setProfilePic(File? imageFile) {
    profilePic = imageFile;
    notifyListeners();
  }

  void addOtherImage(File imageFile) {
    if (otherImages.length < 5) {
      otherImages.add(imageFile);
      notifyListeners();
    }
  }

  void removeOtherImage(int index) {
    if (index >= 0 && index < otherImages.length) {
      otherImages.removeAt(index);
      notifyListeners();
    }
  }

  void updateLifestyleInfo({
    String? newSect,
    String? newAppearance,
    String? newPrayerLevel,
    String? newReligion, // <-- ADDED
  }) {
    sect = newSect ?? sect;
    appearance = newAppearance ?? appearance;
    prayerLevel = newPrayerLevel ?? prayerLevel;
    religion = newReligion ?? religion; // <-- ADDED
    notifyListeners();
  }

  void updatePersonalDetails({
    String? newHeight,
    String? newCity,
    String? newCountry,
    String? newProfession,
    String? newEducation,
  }) {
    height = newHeight ?? height;
    city = newCity ?? city;
    country = newCountry ?? country;
    profession = newProfession ?? profession;
    education = newEducation ?? education;
    notifyListeners();
  }

  void updateFamilyBio(String newBio) {
    familyInfo = newBio;
    notifyListeners();
  }

  void updateMaritalStatus(String newStatus) {
    maritalStatus = newStatus;
    notifyListeners();
  }
}
