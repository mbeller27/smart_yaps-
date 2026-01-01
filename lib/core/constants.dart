import 'package:shared_preferences/shared_preferences.dart';

// Core utilities
class Constants {
  static const String appName = 'SmartYaps';

  // Networking
  // Networking Configuration
  // Set [usePublicUrl] to true if using Ngrok or a public domain (no port 8000 required).
  // Set to false for local development (uses port 8000).
  static bool usePublicUrl = true;
  static String serverHost =
      "photographically-blustery-jacqueline.ngrok-free.dev";

  static const String _prefsKeyHost = 'custom_server_host';
  static const String _prefsKeyPublic = 'use_public_url';

  static Future<void> loadConnectionSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (prefs.containsKey(_prefsKeyHost)) {
        serverHost = prefs.getString(_prefsKeyHost)!;
      }
      if (prefs.containsKey(_prefsKeyPublic)) {
        usePublicUrl = prefs.getBool(_prefsKeyPublic)!;
      }
    } catch (e) {
      print('Error loading settings: $e');
    }
  }

  static Future<void> updateServerHost(String newHost, bool isPublic) async {
    serverHost = newHost;
    usePublicUrl = isPublic;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsKeyHost, newHost);
    await prefs.setBool(_prefsKeyPublic, isPublic);
  }

  // Dynamic Base URL Generator
  static String get baseUrl {
    if (usePublicUrl) {
      return "https://$serverHost"; // Public/Ngrok usually uses HTTPS
    }
    return "http://$serverHost:8000"; // Local FastAPI default
  }

  // PocketBase (Internal access only typically, or requires separate tunnel)
  static String get pocketBaseUrl => "http://$serverHost:8090";

  // Endpoints - 2 Mode System
  static const String mode1Endpoint =
      "/api/mode1/analyze"; // Filler Word & Content
  static const String mode2Endpoint =
      '/api/mode2/analyze'; // Face & Voice Holistic
}
