import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';
import '../models/user_model.dart';
import '../screens/auth/login_screen.dart';
import '../screens/owner/owner_home.dart';
import '../screens/renter/renter_main.dart';

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = AuthService();

    return StreamBuilder<User?>(
      stream: authService.authStateChanges,
      builder: (context, snapshot) {
        // Show loading while checking auth state
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        // If user is logged in, check their role and navigate accordingly
        if (snapshot.hasData) {
          return FutureBuilder<AppUser?>(
            future: authService.getUserData(snapshot.data!.uid),
            builder: (context, userSnapshot) {
              if (userSnapshot.connectionState == ConnectionState.waiting) {
                return const Scaffold(
                  body: Center(
                    child: CircularProgressIndicator(),
                  ),
                );
              }

              final appUser = userSnapshot.data;
              if (appUser != null) {
                // Navigate based on role
                return appUser.role == 'Owner'
                    ? const OwnerHome()
                    : const RenterMain();
              }

              // If user data not found, show login
              return const LoginScreen();
            },
          );
        }

        // If no user, show login screen
        return const LoginScreen();
      },
    );
  }
}

