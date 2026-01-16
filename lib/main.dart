import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'services/auth_wrapper.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Modern, vibrant color palette
    const Color primaryTeal = Color(0xFF00BFA5); // More vibrant teal
    const Color secondaryGold = Color(0xFFFFD700); // Premium gold
    const Color backgroundLight = Color(0xFFF8FAFC);
    const Color textMain = Color(0xFF0F172A);
    const Color textSecondary = Color(0xFF64748B);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Habesha Home',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: primaryTeal,
          primary: primaryTeal,
          secondary: secondaryGold,
          surface: Colors.white,
          background: backgroundLight,
          onPrimary: Colors.white,
          onSecondary: textMain,
          onSurface: textMain,
        ),
        scaffoldBackgroundColor: backgroundLight,
        textTheme: const TextTheme(
          displayLarge: TextStyle(color: textMain, fontWeight: FontWeight.bold),
          displayMedium: TextStyle(color: textMain, fontWeight: FontWeight.bold),
          displaySmall: TextStyle(color: textMain, fontWeight: FontWeight.bold),
          headlineLarge: TextStyle(color: textMain, fontWeight: FontWeight.bold),
          headlineMedium: TextStyle(color: textMain, fontWeight: FontWeight.bold),
          headlineSmall: TextStyle(color: textMain, fontWeight: FontWeight.bold),
          titleLarge: TextStyle(color: textMain, fontWeight: FontWeight.w700),
          titleMedium: TextStyle(color: textMain, fontWeight: FontWeight.w600),
          titleSmall: TextStyle(color: textMain, fontWeight: FontWeight.w600),
          bodyLarge: TextStyle(color: textMain),
          bodyMedium: TextStyle(color: textSecondary),
          labelLarge: TextStyle(color: textSecondary, fontWeight: FontWeight.w600),
        ),
        appBarTheme: AppBarTheme(
          elevation: 0,
          centerTitle: false,
          backgroundColor: Colors.transparent,
          foregroundColor: textMain,
          titleTextStyle: const TextStyle(
            color: textMain,
            fontSize: 20,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
          ),
        ),
        cardTheme: CardThemeData(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          color: Colors.white,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: primaryTeal,
            foregroundColor: Colors.white,
            elevation: 8,
            shadowColor: primaryTeal.withOpacity(0.4),
            padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 32),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            textStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.5,
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: const BorderSide(color: primaryTeal, width: 2),
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
          hintStyle: const TextStyle(color: textSecondary, fontSize: 15),
        ),
        bottomNavigationBarTheme: BottomNavigationBarThemeData(
          backgroundColor: Colors.white,
          selectedItemColor: primaryTeal,
          unselectedItemColor: textSecondary.withOpacity(0.5),
          selectedLabelStyle: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w800,
          ),
          unselectedLabelStyle: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
          type: BottomNavigationBarType.fixed,
          elevation: 20,
        ),
      ),
      home: const AuthWrapper(),
    );
  }
}
