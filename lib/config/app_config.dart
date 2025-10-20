/// App configuration for enabling/disabling features
class AppConfig {
  // Performance settings
  static const bool enableGoogleMaps = false; // Set to false for faster testing
  static const bool enableCharts = true;
  static const bool enableAnimations = true;
  static const bool enableImageCaching = false; // Disable for faster loading
  
  // Debug settings
  static const bool enableDebugLogs = true;
  static const bool showPerformanceOverlay = false;
  
  // Feature flags
  static const bool useMockData = true; // Already using mock data
  static const bool enableOfflineMode = true;
  
  // UI settings
  static const double animationDuration = 200; // ms - reduced for performance
  static const int maxCachedImages = 50; // Reduced for lower memory usage
}
