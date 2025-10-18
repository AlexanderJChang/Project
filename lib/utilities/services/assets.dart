class AssetsPathBuilder {
  /// Builds paths for animation assets
  static String buildAnimationPath(String fileName) {
    return "assets/animations/$fileName";
  }

  /// Builds paths for image assets (your existing method)
  static String buildImagePath(String fileName) {
    return "assets/images/test/$fileName";
  }
}