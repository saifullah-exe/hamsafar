import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// screens
import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'screens/onboarding/name_email_phone_screen.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  bool _minSplashTimePassed = false;

  @override
  void initState() {
    super.initState();
    Timer(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _minSplashTimePassed = true;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, authSnapshot) {
        if (!_minSplashTimePassed ||
            authSnapshot.connectionState == ConnectionState.waiting) {
          return const SplashScreen();
        }

        if (authSnapshot.data == null) {
          return const ContinueWithGoogleScreen();
        }

        return ProfileCompletionGate(uid: authSnapshot.data!.uid);
      },
    );
  }
}

class ProfileCompletionGate extends StatelessWidget {
  final String uid;
  const ProfileCompletionGate({super.key, required this.uid});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .snapshots(),
      builder: (context, userDocSnapshot) {
        if (userDocSnapshot.connectionState == ConnectionState.waiting) {
          return const SplashScreen();
        }
        if (userDocSnapshot.hasError) {
          return Scaffold(
            body: Center(child: Text("Error occured, try again")),
          );
        }

        if (!userDocSnapshot.hasData) {
          return const SplashScreen();
        }
        if (!userDocSnapshot.data!.exists) {
          return const NameEmailPhoneScreen();
        }

        final data = userDocSnapshot.data!.data() as Map<String, dynamic>?;

        if (data == null) {
          return const NameEmailPhoneScreen();
        }

        final bool isComplete = data['isProfileComplete'] ?? false;

        if (isComplete) {
          return const HomeScreen();
        } else {
          return const NameEmailPhoneScreen();
        }
      },
    );
  }
}
