import 'package:atmiya_sabha/student_app/features/auth/auth_screen.dart';
import 'package:atmiya_sabha/student_app/features/home/home_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      // This stream from Firebase notifies us of any auth state changes
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        // Show a loading spinner while we check the auth state
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // Check if the snapshot has a user object
        if (snapshot.hasData) {
          final user = snapshot.data!;
          // IMPORTANT: Also check if their email is verified
          if (user.emailVerified) {
            // If user is logged in AND verified, go to HomeScreen
            return const HomeScreen();
          }
        }

        // If user is not logged in, or their email is not verified, show the AuthScreen
        return const AuthScreen();
      },
    );
  }
}
