import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import '../../core/constants.dart';
import '../models/analysis_result.dart';
import '../models/session_model.dart';
import '../models/vector_stats.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  String? _token;

  // Login via Python Backend (Proxy to PocketBase)
  // Returns Map with 'success' bool and optional 'error' message
  Future<Map<String, dynamic>> login(String username, String password) async {
    final uri = Uri.parse(
      '${Constants.baseUrl}/api/auth/login',
    ); // Python Endpoint
    try {
      // Send as Form Data (OAuth2 standard)
      final response = await http.post(
        uri,
        headers: {'ngrok-skip-browser-warning': 'true'},
        body: {'username': username, 'password': password},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        _token = data['access_token'];

        _token = data['access_token'];

        // 🚀 Speed Hack: Save to disk in background (don't await)
        SharedPreferences.getInstance().then((prefs) {
          prefs.setString('auth_token', _token!);
          if (data['record'] != null && data['record']['id'] != null) {
            prefs.setString('user_id', data['record']['id']);
          }
        });

        return {'success': true};
      }

      // Parse error message from backend
      String errorMsg = 'Akun belum terdaftar atau password salah.';
      try {
        final errorData = jsonDecode(response.body);
        if (errorData['detail'] != null) {
          errorMsg = errorData['detail'];
        }
      } catch (e) {
        // Keep default error message
      }
      print('Login Failed: ${response.statusCode} ${response.body}');
      return {'success': false, 'error': errorMsg};
    } catch (e) {
      print('Login logic error: $e');
      final msg = e.toString().toLowerCase();
      if (msg.contains('socketexception') ||
          msg.contains('connection refused') ||
          msg.contains('clientexception')) {
        return {
          'success': false,
          'error': 'Server terputus. Pastikan input link server benar.',
        };
      }
      return {'success': false, 'error': 'Tidak dapat terhubung ke server'};
    }
  }

  // Register via Python Backend (Proxy to PocketBase)
  // Returns Map with 'success' bool and optional 'error' message
  Future<Map<String, dynamic>> register(
    String email,
    String password,
    String name,
  ) async {
    final uri = Uri.parse('${Constants.baseUrl}/api/auth/register');

    try {
      final request = http.Request('POST', uri);
      request.headers['Content-Type'] = 'application/json';
      request.headers['ngrok-skip-browser-warning'] = 'true';
      request.body = jsonEncode({
        'email': email,
        'password': password,
        'username': name,
      });

      // 🚀 Speed Hack: Send request and check headers only
      final streamedResponse = await request.send();

      if (streamedResponse.statusCode == 200) {
        // Don't wait for body download/parsing
        return {'success': true};
      }

      // If failed, we need the body for error message
      final response = await http.Response.fromStream(streamedResponse);

      // Parse error message from backend
      String errorMsg = 'Registrasi gagal.';
      try {
        final errorData = jsonDecode(response.body);
        if (errorData['detail'] != null) {
          errorMsg = errorData['detail'];
        }
      } catch (e) {
        // Keep default error message
      }
      print('Register Failed: ${response.body}');
      return {'success': false, 'error': errorMsg};
    } catch (e) {
      print('Register error: $e');
      return {'success': false, 'error': 'Tidak dapat terhubung ke server'};
    }
  }

  Future<void> logout() async {
    _token = null;
    // Clear token from disk
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    await prefs.remove('user_id');
    await prefs.remove('user_name');
    await prefs.remove('user_email');
  }

  Future<Map<String, dynamic>> deleteAccount() async {
    try {
      final token = await _getToken();
      if (token == null) {
        return {'success': false, 'error': 'Not authenticated'};
      }

      final response = await http.delete(
        Uri.parse('${Constants.baseUrl}/auth/delete-account'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        // Clear token after successful deletion
        final prefs = await SharedPreferences.getInstance();
        await prefs.remove('auth_token');
        return {'success': true};
      } else {
        final data = jsonDecode(response.body);
        return {
          'success': false,
          'error': data['detail'] ?? 'Failed to delete account',
        };
      }
    } catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }

  // Update Profile

  Future<void> _loadAuth() async {
    if (_token != null) return;
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('auth_token');
  }

  Future<String?> _getToken() async {
    await _loadAuth();
    return _token;
  }

  Future<Map<String, String>> _getHeaders() async {
    await _loadAuth();
    final headers = <String, String>{};
    if (_token != null) {
      headers['Authorization'] = 'Bearer $_token';
    }
    // Bypass Ngrok Browser Warning (Free Tier)
    headers['ngrok-skip-browser-warning'] = 'true';
    return headers;
  }

  Future<AnalysisResult> analyzeAudioMode1(String filePath) async {
    final uri = Uri.parse('${Constants.baseUrl}${Constants.mode1Endpoint}');
    final request = http.MultipartRequest('POST', uri);

    // Add file
    request.files.add(await http.MultipartFile.fromPath('file', filePath));

    // Auth Header
    request.headers.addAll(await _getHeaders());

    try {
      // Use a client with extended timeout for Whisper+LLM processing
      final client = http.Client();
      final streamedResponse = await request.send().timeout(
        const Duration(minutes: 4), // Extended timeout to 4 mins for Mistral 7B
        onTimeout: () {
          client.close();
          throw Exception(
            'Timeout: Analisis memakan waktu terlalu lama. Coba dengan audio lebih pendek.',
          );
        },
      );
      final response = await http.Response.fromStream(streamedResponse);
      client.close();

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        return AnalysisResult.fromJson(json);
      } else {
        throw Exception(
          'Failed to analyze audio (Mode 1): ${response.statusCode} ${response.body}',
        );
      }
    } catch (e) {
      throw Exception('Network Error (Mode 1): $e');
    }
  }

  // Mode 2: Video/Holistic Analysis
  // Uploads video, extracts audio on backend, and performs combined analysis
  Future<Mode2AnalysisResponse> analyzeVideoSession(
    String videoPath,
    VectorStats stats,
  ) async {
    final uri = Uri.parse('${Constants.baseUrl}${Constants.mode2Endpoint}');
    final request = http.MultipartRequest('POST', uri);

    request.files.add(await http.MultipartFile.fromPath('file', videoPath));
    request.fields['stats'] = jsonEncode(stats.toJson());

    // Auth Header
    request.headers.addAll(await _getHeaders());

    // Add API Key
    // request.headers['X-API-Key'] = Constants.apiKey;

    try {
      final streamedResponse = await request.send().timeout(
        const Duration(minutes: 5), // Video upload + processing needs more time
        onTimeout: () {
          throw Exception(
            'Timeout: Video terlalu besar atau analisis terlalu lama. Coba video lebih pendek.',
          );
        },
      );
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        return Mode2AnalysisResponse.fromJson(jsonDecode(response.body));
      } else {
        throw Exception(
          'Failed to analyze session (Mode 3): ${response.statusCode} ${response.body}',
        );
      }
    } catch (e) {
      throw Exception('Network Error (Mode 3): $e');
    }
  }

  // History API
  static const String historyEndpoint = '/api/history';

  Future<List<SessionModel>> getHistory() async {
    final uri = Uri.parse('${Constants.baseUrl}$historyEndpoint');

    // Add API Key header if needed (currently optional based on main.py)
    // final headers = {'X-API-Key': Constants.apiKey};

    try {
      final response = await http.get(uri, headers: await _getHeaders());

      if (response.statusCode == 200) {
        final List<dynamic> body = jsonDecode(response.body);
        return body.map((dynamic item) => SessionModel.fromJson(item)).toList();
      } else {
        throw Exception('Failed to load history: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network Error (History): $e');
    }
  }

  Future<Map<String, dynamic>> getDashboardStats() async {
    final uri = Uri.parse('${Constants.baseUrl}$historyEndpoint/stats');
    try {
      // Add 5 second timeout for fast loading
      final response = await http
          .get(uri, headers: await _getHeaders())
          .timeout(
            const Duration(seconds: 5),
            onTimeout: () {
              throw Exception('Timeout: Server tidak merespon');
            },
          );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to load stats: ${response.statusCode}');
      }
    } catch (e) {
      // Return zeroes on error to prevent dashboard crash
      print('Stats Error: $e');
      return {"mode1_count": 0, "mode2_avg_wpm": 0.0};
    }
  }

  /// Lightweight history list (no transcript/feedback)
  Future<List<Map<String, dynamic>>> getHistoryList() async {
    final uri = Uri.parse('${Constants.baseUrl}$historyEndpoint/list');
    try {
      final response = await http.get(uri, headers: await _getHeaders());
      if (response.statusCode == 200) {
        final List<dynamic> body = jsonDecode(response.body);
        return body.cast<Map<String, dynamic>>();
      } else {
        throw Exception('Failed to load history list: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network Error (History List): $e');
    }
  }

  /// Get full session detail (includes transcript/feedback)
  Future<SessionModel> getSessionDetail(int sessionId) async {
    final uri = Uri.parse('${Constants.baseUrl}$historyEndpoint/$sessionId');
    try {
      final response = await http.get(uri, headers: await _getHeaders());
      if (response.statusCode == 200) {
        return SessionModel.fromJson(jsonDecode(response.body));
      } else {
        throw Exception(
          'Failed to load session detail: ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Network Error (Session Detail): $e');
    }
  }

  /// Delete a session
  Future<void> deleteSession(int sessionId) async {
    final uri = Uri.parse('${Constants.baseUrl}$historyEndpoint/$sessionId');
    try {
      final response = await http.delete(uri, headers: await _getHeaders());
      if (response.statusCode != 200 && response.statusCode != 204) {
        throw Exception(
          'Failed to delete session: ${response.statusCode} - ${response.body}',
        );
      }
    } catch (e) {
      throw Exception('Network Error (Delete Session): $e');
    }
  }

  // ========================================
  // Notification Endpoints
  // ========================================

  Future<List<Map<String, dynamic>>> getNotifications() async {
    final uri = Uri.parse('${Constants.baseUrl}/api/notifications/');
    try {
      final response = await http.get(uri, headers: await _getHeaders());
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.cast<Map<String, dynamic>>();
      } else {
        throw Exception('Failed to load notifications');
      }
    } catch (e) {
      throw Exception('Network Error (Notifications): $e');
    }
  }

  Future<int> getUnreadNotificationCount() async {
    final uri = Uri.parse(
      '${Constants.baseUrl}/api/notifications/unread/count',
    );
    try {
      final response = await http.get(uri, headers: await _getHeaders());
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['count'] as int? ?? 0;
      }
      return 0;
    } catch (e) {
      debugPrint('Unread count error: $e');
      return 0;
    }
  }

  Future<void> markNotificationAsRead(int notificationId) async {
    final uri = Uri.parse(
      '${Constants.baseUrl}/api/notifications/$notificationId/read',
    );
    try {
      await http.post(uri, headers: await _getHeaders());
    } catch (e) {
      debugPrint('Mark as read error: $e');
    }
  }

  Future<void> markAllNotificationsAsRead() async {
    final uri = Uri.parse('${Constants.baseUrl}/api/notifications/read-all');
    try {
      await http.post(uri, headers: await _getHeaders());
    } catch (e) {
      debugPrint('Mark all as read error: $e');
    }
  }

  Future<void> resolveNotificationBySession(int sessionId) async {
    try {
      final notifs = await getNotifications();
      // Find notification(s) linking to this session
      final matches = notifs.where((n) {
        if (n['is_read'] == true) return false; // Already handled
        final metadata = n['metadata'];
        if (metadata == null) return false;
        // Check for session ID (ensure type compatibility)
        if (metadata['sessionId'] == sessionId ||
            metadata['sessionId'] == sessionId.toString()) {
          return true;
        }
        return false;
      }).toList();

      for (var n in matches) {
        final id = n['id'];
        // Use delete or mark as read based on requirement
        // Usually marking as read is safer, but "removing" implies delete for some users.
        // We will mark strictly as Read to clear the badge.
        if (id is int) {
          await markNotificationAsRead(id);
        }
      }
    } catch (_) {
      // Silent fail
    }
  }

  Future<void> deleteNotification(int notificationId) async {
    final uri = Uri.parse(
      '${Constants.baseUrl}/api/notifications/$notificationId',
    );
    try {
      await http.delete(uri, headers: await _getHeaders());
    } catch (e) {
      debugPrint('Delete notification error: $e');
    }
  }

  /// Get User Profile
  Future<Map<String, dynamic>> getProfile() async {
    final uri = Uri.parse('${Constants.baseUrl}/api/auth/profile');
    try {
      final response = await http.get(uri, headers: await _getHeaders());

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to load profile: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network Error (Profile): $e');
    }
  }

  /// Update User Profile
  Future<Map<String, dynamic>> updateProfile({
    String? name,
    String? email,
  }) async {
    final uri = Uri.parse('${Constants.baseUrl}/api/auth/profile');
    try {
      final headers = await _getHeaders();
      headers['Content-Type'] = 'application/json';

      final body = <String, dynamic>{};
      if (name != null) body['name'] = name;
      if (email != null) body['email'] = email;

      final response = await http.put(
        uri,
        headers: headers,
        body: jsonEncode(body),
      );

      if (response.statusCode == 200) {
        return {'success': true};
      }

      String errorMsg = 'Update profil gagal';
      try {
        final errorData = jsonDecode(response.body);
        if (errorData['detail'] != null) {
          errorMsg = errorData['detail'];
        }
      } catch (_) {}

      return {'success': false, 'error': errorMsg};
    } catch (e) {
      return {'success': false, 'error': 'Network error: $e'};
    }
  }

  /// Change Password
  Future<Map<String, dynamic>> changePassword({
    required String oldPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    final uri = Uri.parse('${Constants.baseUrl}/api/auth/password');
    try {
      final headers = await _getHeaders();
      headers['Content-Type'] = 'application/json';

      final body = {
        'old_password': oldPassword,
        'new_password': newPassword,
        'new_password_confirm': confirmPassword,
      };

      final response = await http.put(
        uri,
        headers: headers,
        body: jsonEncode(body),
      );

      if (response.statusCode == 200) {
        return {'success': true};
      }

      String errorMsg = 'Ganti password gagal';
      try {
        final errorData = jsonDecode(response.body);
        if (errorData['detail'] != null) {
          errorMsg = errorData['detail'];
        }
      } catch (_) {}

      return {'success': false, 'error': errorMsg};
    } catch (e) {
      return {'success': false, 'error': 'Network error: $e'};
    }
  }
}
