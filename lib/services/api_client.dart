import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

class ApiClient {
  static const String baseUrl = 'https://mobile-backend-ndt8.onrender.com';

  final http.Client _httpClient;
  String? _authToken;
  bool get hasToken => _authToken != null && _authToken!.isNotEmpty;

  ApiClient({http.Client? httpClient}) : _httpClient = httpClient ?? http.Client();

  Future<void> loadToken() async {
    final prefs = await SharedPreferences.getInstance();
    _authToken = prefs.getString('auth_token');
  }

  Future<void> saveToken(String token) async {
    _authToken = token;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
  }

  Future<void> clearToken() async {
    _authToken = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
  }

  Future<bool> validateToken() async {
    if (!hasToken) return false;
    try {
      final uri = Uri.parse('$baseUrl/api/auth/me');
      final res = await _httpClient.get(uri, headers: _headers(withAuth: true));
      return res.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  Map<String, String> _headers({bool withAuth = false}) {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (withAuth && _authToken != null) {
      headers['Authorization'] = 'Bearer $_authToken';
    }
    return headers;
  }


  Future<String> login({required String email, required String password}) async {
    final uri = Uri.parse('$baseUrl/api/auth/login');
    final body = jsonEncode({'email': email, 'password': password});
    
    print('🔐 Login request to: $uri');
    print('📤 Request body: $body');
    print('📤 Headers: ${_headers()}');
    
    final res = await _httpClient.post(
      uri,
      headers: _headers(),
      body: body,
    );
    
    print('📥 Response status: ${res.statusCode}');
    print('📥 Response body: ${res.body}');
    
    if (res.statusCode >= 200 && res.statusCode < 300) {
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      final token = (data['token'] ?? '') as String;
      if (token.isEmpty) {
        throw Exception('Login succeeded but no token returned');
      }
      await saveToken(token);
      return token;
    } else if (res.statusCode == 500) {
      throw Exception('Server error: JWT configuration issue. Check JWT_EXPIRE environment variable on your backend.');
    } else if (res.statusCode == 400) {
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      throw Exception('Invalid credentials: ${data['message'] ?? 'Please check your email and password'}');
    }
    throw Exception('Login failed (${res.statusCode}): ${res.body}');
  }

  Future<String> getUserCardUid() async {
    // Get user's cards first, then extract cardUid from the first card
    final uri = Uri.parse('$baseUrl/api/cards/my');
    
    print('🆔 Fetching user cards to get cardUid from: $uri');
    print('📤 Headers: ${_headers(withAuth: true)}');
    
    final res = await _httpClient.get(uri, headers: _headers(withAuth: true));
    
    print('📥 Response status: ${res.statusCode}');
    print('📥 Response body: ${res.body}');
    
    if (res.statusCode >= 200 && res.statusCode < 300) {
      final decoded = jsonDecode(res.body);
      print('📊 Decoded response: $decoded');
      
      if (decoded is Map<String, dynamic>) {
        final data = decoded['data'];
        if (data is Map && data['cards'] is List) {
          final cards = (data['cards'] as List).cast<Map<String, dynamic>>();
          if (cards.isNotEmpty && cards.first['cardUid'] != null) {
            print('🆔 Found card UID: ${cards.first['cardUid']}');
            return cards.first['cardUid'].toString();
          }
        }
      }
      throw Exception('No card UID found in response: $decoded');
    } else if (res.statusCode == 401) {
      throw Exception('Authentication failed. Please login again.');
    }
    throw Exception('Fetch card UID failed (${res.statusCode}): ${res.body}');
  }

  Future<List<Map<String, dynamic>>> fetchCards() async {
    // Use the correct backend endpoint
    final uri = Uri.parse('$baseUrl/api/cards/my');
    
    print('📱 Fetching cards from: $uri');
    print('📤 Headers: ${_headers(withAuth: true)}');
    
    final res = await _httpClient.get(uri, headers: _headers(withAuth: true));
    
    print('📥 Response status: ${res.statusCode}');
    print('📥 Response body: ${res.body}');
    
    if (res.statusCode >= 200 && res.statusCode < 300) {
      final decoded = jsonDecode(res.body);
      print('📊 Decoded response: $decoded');
      
      if (decoded is Map<String, dynamic>) {
        // Expected: { success: true, data: { count, cards: [...] } }
        final data = decoded['data'];
        if (data is Map && data['cards'] is List) {
          final cards = (data['cards'] as List).cast<Map<String, dynamic>>();
          print('📋 Found ${cards.length} cards');
          return cards;
        }
      }
      throw Exception('Unexpected cards response format');
    } else if (res.statusCode == 401) {
      throw Exception('Authentication failed. Please login again.');
    }
    throw Exception('Fetch cards failed (${res.statusCode}): ${res.body}');
  }

  Future<Map<String, dynamic>> fetchAnalytics({String period = '7d'}) async {
    final uri = Uri.parse('$baseUrl/api/dashboard/analytics?period=$period');
    
    print('📊 Fetching analytics from: $uri');
    print('📤 Headers: ${_headers(withAuth: true)}');
    
    final res = await _httpClient.get(uri, headers: _headers(withAuth: true));
    
    print('📥 Response status: ${res.statusCode}');
    print('📥 Response body: ${res.body}');
    
    if (res.statusCode >= 200 && res.statusCode < 300) {
      final decoded = jsonDecode(res.body);
      print('📊 Decoded analytics response: $decoded');
      
      if (decoded is Map<String, dynamic> && decoded['success'] == true) {
        return decoded['data'] as Map<String, dynamic>;
      }
      throw Exception('Unexpected analytics response format');
    } else if (res.statusCode == 401) {
      throw Exception('Authentication failed. Please login again.');
    }
    throw Exception('Fetch analytics failed (${res.statusCode}): ${res.body}');
  }

  Future<Map<String, dynamic>> fetchUserStats() async {
    final uri = Uri.parse('$baseUrl/api/dashboard/stats');
    
    print('👤 Fetching user stats from: $uri');
    print('📤 Headers: ${_headers(withAuth: true)}');
    
    final res = await _httpClient.get(uri, headers: _headers(withAuth: true));
    
    print('📥 Response status: ${res.statusCode}');
    print('📥 Response body: ${res.body}');
    
    if (res.statusCode >= 200 && res.statusCode < 300) {
      final decoded = jsonDecode(res.body);
      print('👤 Decoded user stats response: $decoded');
      
      if (decoded is Map<String, dynamic> && decoded['success'] == true) {
        return decoded['data'] as Map<String, dynamic>;
      }
      throw Exception('Unexpected user stats response format');
    } else if (res.statusCode == 401) {
      throw Exception('Authentication failed. Please login again.');
    }
    throw Exception('Fetch user stats failed (${res.statusCode}): ${res.body}');
  }

  // ===== USER PROFILE CRUD =====
  
  Future<Map<String, dynamic>> fetchUserProfile() async {
    final uri = Uri.parse('$baseUrl/api/auth/me');
    
    print('👤 Fetching user profile from: $uri');
    print('📤 Headers: ${_headers(withAuth: true)}');
    
    final res = await _httpClient.get(uri, headers: _headers(withAuth: true));
    
    print('📥 Response status: ${res.statusCode}');
    print('📥 Response body: ${res.body}');
    
    if (res.statusCode >= 200 && res.statusCode < 300) {
      final decoded = jsonDecode(res.body);
      print('👤 Decoded user profile response: $decoded');
      
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
      throw Exception('Unexpected user profile response format');
    } else if (res.statusCode == 401) {
      throw Exception('Authentication failed. Please login again.');
    }
    throw Exception('Fetch user profile failed (${res.statusCode}): ${res.body}');
  }

  Future<Map<String, dynamic>> updateUserProfile({
    String? username,
    Map<String, dynamic>? preferences,
    String? deviceToken,
  }) async {
    final uri = Uri.parse('$baseUrl/api/auth/profile');
    final body = jsonEncode({
      if (username != null) 'username': username,
      if (preferences != null) 'preferences': preferences,
      if (deviceToken != null) 'deviceToken': deviceToken,
    });
    
    print('👤 Updating user profile');
    print('📤 Headers: ${_headers(withAuth: true)}');
    print('📤 Body: $body');
    
    final res = await _httpClient.put(
      uri,
      headers: _headers(withAuth: true),
      body: body,
    );
    
    print('📥 Response status: ${res.statusCode}');
    print('📥 Response body: ${res.body}');
    
    if (res.statusCode >= 200 && res.statusCode < 300) {
      final decoded = jsonDecode(res.body);
      print('✅ Profile updated successfully');
      return decoded;
    } else if (res.statusCode == 401) {
      throw Exception('Authentication failed. Please login again.');
    }
    throw Exception('Update profile failed (${res.statusCode}): ${res.body}');
  }

  // ===== SETTINGS CRUD =====
  
  Future<Map<String, dynamic>> fetchUserSettings() async {
    final uri = Uri.parse('$baseUrl/api/settings');
    
    print('⚙️ Fetching user settings from: $uri');
    print('📤 Headers: ${_headers(withAuth: true)}');
    
    final res = await _httpClient.get(uri, headers: _headers(withAuth: true));
    
    print('📥 Response status: ${res.statusCode}');
    print('📥 Response body: ${res.body}');
    
    if (res.statusCode >= 200 && res.statusCode < 300) {
      final decoded = jsonDecode(res.body);
      print('⚙️ Decoded user settings response: $decoded');
      
      if (decoded is Map<String, dynamic> && decoded['success'] == true) {
        return decoded['settings'] as Map<String, dynamic>;
      }
      throw Exception('Unexpected user settings response format');
    } else if (res.statusCode == 401) {
      throw Exception('Authentication failed. Please login again.');
    }
    throw Exception('Fetch user settings failed (${res.statusCode}): ${res.body}');
  }

  Future<Map<String, dynamic>> updateUserSettings({
    bool? notifications,
    String? theme,
    String? deviceToken,
  }) async {
    final uri = Uri.parse('$baseUrl/api/settings');
    final body = jsonEncode({
      if (notifications != null) 'notifications': notifications,
      if (theme != null) 'theme': theme,
      if (deviceToken != null) 'deviceToken': deviceToken,
    });
    
    print('⚙️ Updating user settings');
    print('📤 Headers: ${_headers(withAuth: true)}');
    print('📤 Body: $body');
    
    final res = await _httpClient.put(
      uri,
      headers: _headers(withAuth: true),
      body: body,
    );
    
    print('📥 Response status: ${res.statusCode}');
    print('📥 Response body: ${res.body}');
    
    if (res.statusCode >= 200 && res.statusCode < 300) {
      final decoded = jsonDecode(res.body);
      print('✅ Settings updated successfully');
      return decoded['settings'] as Map<String, dynamic>;
    } else if (res.statusCode == 401) {
      throw Exception('Authentication failed. Please login again.');
    }
    throw Exception('Update settings failed (${res.statusCode}): ${res.body}');
  }

  Future<String> updateTheme(String theme) async {
    final uri = Uri.parse('$baseUrl/api/settings/theme');
    final body = jsonEncode({'theme': theme});
    
    print('🎨 Updating theme to: $theme');
    print('📤 Headers: ${_headers(withAuth: true)}');
    print('📤 Body: $body');
    
    final res = await _httpClient.put(
      uri,
      headers: _headers(withAuth: true),
      body: body,
    );
    
    print('📥 Response status: ${res.statusCode}');
    print('📥 Response body: ${res.body}');
    
    if (res.statusCode >= 200 && res.statusCode < 300) {
      final decoded = jsonDecode(res.body);
      print('✅ Theme updated successfully');
      return decoded['theme'] as String;
    } else if (res.statusCode == 400) {
      final decoded = jsonDecode(res.body);
      throw Exception(decoded['message'] ?? 'Invalid theme value');
    } else if (res.statusCode == 401) {
      throw Exception('Authentication failed. Please login again.');
    }
    throw Exception('Update theme failed (${res.statusCode}): ${res.body}');
  }

  Future<bool> updateNotifications(bool notifications) async {
    final uri = Uri.parse('$baseUrl/api/settings/notifications');
    final body = jsonEncode({'notifications': notifications});
    
    print('🔔 Updating notifications to: $notifications');
    print('📤 Headers: ${_headers(withAuth: true)}');
    print('📤 Body: $body');
    
    final res = await _httpClient.put(
      uri,
      headers: _headers(withAuth: true),
      body: body,
    );
    
    print('📥 Response status: ${res.statusCode}');
    print('📥 Response body: ${res.body}');
    
    if (res.statusCode >= 200 && res.statusCode < 300) {
      final decoded = jsonDecode(res.body);
      print('✅ Notifications updated successfully');
      return decoded['notifications'] as bool;
    } else if (res.statusCode == 400) {
      final decoded = jsonDecode(res.body);
      throw Exception(decoded['message'] ?? 'Invalid notifications value');
    } else if (res.statusCode == 401) {
      throw Exception('Authentication failed. Please login again.');
    }
    throw Exception('Update notifications failed (${res.statusCode}): ${res.body}');
  }

  // ===== Notifications (client helpers) =====

  Future<void> registerDeviceToken(String deviceToken) async {
    print('🔔 Registering device token: ${deviceToken.substring(0, 20)}...');
    print('🔔 Full token length: ${deviceToken.length}');
    try {
      final result = await updateUserSettings(deviceToken: deviceToken);
      print('✅ Device token registered successfully: $result');
    } catch (e) {
      print('❌ Failed to register device token: $e');
      rethrow;
    }
  }

  Future<void> sendTestNotification() async {
    print('📤 Sending test notification...');
    final uri = Uri.parse('$baseUrl/api/notifications/test');
    print('🔗 Test notification URL: $uri');
    print('📤 Headers: ${_headers(withAuth: true)}');
    
    final res = await _httpClient.post(uri, headers: _headers(withAuth: true));
    
    print('📥 Test notification response status: ${res.statusCode}');
    print('📥 Test notification response body: ${res.body}');
    
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception('Send test notification failed (${res.statusCode}): ${res.body}');
    }
    print('✅ Test notification sent successfully');
  }


  // ===== LEGACY METHODS (for backward compatibility) =====
  
  Future<void> updateUserSetting(String key, dynamic value) async {
    // Map legacy method to new specific methods
    switch (key) {
      case 'notifications':
        await updateNotifications(value as bool);
        break;
      case 'theme':
        await updateTheme(value as String);
        break;
      default:
        await updateUserSettings(deviceToken: value.toString());
    }
  }
}
