import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:simpleprojectone/pages/email_verification.dart';
/// Wrapper widget that handles authentication state and email verification
class AuthWrapper extends StatelessWidget {
  final Widget homeScreen;
  final Widget loginScreen;

  const AuthWrapper({
    super.key,
    required this.homeScreen,
    required this.loginScreen,
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        // Loading state
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        // User is signed in
        if (snapshot.hasData && snapshot.data != null) {
          final user = snapshot.data!;

          // Check if email is verified
          if (user.emailVerified) {
            return homeScreen;
          } else {
            return const EmailVerificationScreen();
          }
        }

        // User is not signed in
        return loginScreen;
      },
    );
  }
}