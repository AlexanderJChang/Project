import 'package:flutter/material.dart';

/// Utility class for building asset pathsfluffnvnpm install -g firebase-toolsnpm install -g firebase-toolsnpm install -g firebase-tools
class AssetsPathBuilder {
  /// Builds the full path for an image asset
  static String buildImagePath(String fileName) {
    return "assets/images/test/$fileName";
  }
}

/// Utility class for navigation services
class NavigationService {
  /// Navigates to a new page
  static void navigateTo(BuildContext context, Widget pageObject) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => pageObject),
    );
  }

  /// Returns to the previous page
  static void goBack(BuildContext context) {
    Navigator.pop(context);
  }
}