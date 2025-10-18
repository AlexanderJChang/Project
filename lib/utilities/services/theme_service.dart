import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ThemeService {
  static const String _themeKey = 'is_dark_mode';
  static const bool _defaultTheme = true; // Dark mode as default

  // Save theme to SharedPreferences
  static Future<void> saveThemeMode(bool isDarkMode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_themeKey, isDarkMode);

    // Also save to Firestore if user is logged in
    _saveToFirestore(isDarkMode);
  }

  // Load theme from SharedPreferences
  static Future<bool> getThemeMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_themeKey) ?? _defaultTheme;
  }

  // Convert boolean to ThemeMode
  static ThemeMode getThemeModeFromBool(bool isDarkMode) {
    return isDarkMode ? ThemeMode.dark : ThemeMode.light;
  }

  // Save to Firestore
  static Future<void> _saveToFirestore(bool isDarkMode) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        await FirebaseFirestore.instance
            .collection('user_preferences')
            .doc(user.uid)
            .set({
          'is_dark_mode': isDarkMode,
          'updated_at': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      }
    } catch (e) {
      print('Error saving theme to Firestore: $e');
    }
  }

  // Load from Firestore
  static Future<bool?> loadFromFirestore() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        final doc = await FirebaseFirestore.instance
            .collection('user_preferences')
            .doc(user.uid)
            .get();

        if (doc.exists) {
          final data = doc.data() as Map<String, dynamic>;
          return data['is_dark_mode'] as bool?;
        }
      }
    } catch (e) {
      print('Error loading theme from Firestore: $e');
    }
    return null;
  }
}