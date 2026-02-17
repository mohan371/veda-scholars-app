import '../config/app_config.dart';

class ApiConstants {
  // Proxied to AppConfig for single source of truth
  static String get baseUrl => AppConfig.baseUrl;
  static String get socketUrl => AppConfig.socketUrl;
}
