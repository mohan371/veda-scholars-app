class AppConfig {
  static const String baseUrl =
      'https://veda-scholars-backend.onrender.com/api';

  static const String socketUrl =
      'https://veda-scholars-backend.onrender.com';

  static const Duration requestTimeout = Duration(seconds: 40);

  static const int maxRetries = 2;
  
  // Helper for conditional checks if needed elsewhere
  static const bool isProduction = true; 
}
