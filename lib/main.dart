import 'package:flutter/material.dart';
import 'screens/get_started_screen.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'services/api_client.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'firebase_options.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool _isDarkMode = false;
  bool _showGetStarted = true;
  bool _showLogin = false;
  bool _isLoggedIn = false;
  final ApiClient _api = ApiClient();

  void _toggleTheme() {
    setState(() {
      _isDarkMode = !_isDarkMode;
    });
  }

  void _continueToLogin() {
    setState(() {
      _showGetStarted = false;
      _showLogin = true;
    });
  }

  Future<void> _tryAutoLogin() async {
    // Auto-login disabled - always show login screen
    setState(() {
      _isLoggedIn = false;
      _showGetStarted = false;
      _showLogin = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    Widget homeWidget;
    if (_showGetStarted) {
      homeWidget = GetStartedScreen(onContinue: _continueToLogin);
    } else if (_showLogin && !_isLoggedIn) {
      homeWidget = LoginScreen(api: _api, onLoggedIn: () {
        setState(() {
          _isLoggedIn = true;
          _showLogin = false;
        });
      });
    } else {
      homeWidget = OneTappHome(
        isDarkMode: _isDarkMode,
        onThemeToggle: _toggleTheme,
        onLogout: () {
          setState(() {
            _isLoggedIn = false;
            _showLogin = true;
            _showGetStarted = false;
          });
          _api.clearToken();
        },
        api: _api,
      );
    }

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'OneTapp',
      theme: _isDarkMode ? _darkTheme : _lightTheme,
      home: homeWidget,
    );
  }

  @override
  void initState() {
    super.initState();
    _tryAutoLogin();
    _initPush();
  }

  Future<void> _initPush() async {
    try {
      // Check if Firebase is already initialized
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp(
          options: DefaultFirebaseOptions.currentPlatform,
        );
      }
      
      await FirebaseMessaging.instance.requestPermission();
      
      // Only register device token if user is already logged in
      if (_api.hasToken) {
        final token = await FirebaseMessaging.instance.getToken();
        if (token != null) {
          await _api.registerDeviceToken(token);
          print('✅ Device token registered on app start');
        }
      }
      
      // Listen for token refresh and register if user is logged in
      FirebaseMessaging.instance.onTokenRefresh.listen((newToken) {
        if (_api.hasToken) {
          _api.registerDeviceToken(newToken);
          print('✅ Device token refreshed and registered');
        }
      });
    } catch (e) {
      print('⚠️ Firebase initialization error: $e');
      print('⚠️ Firebase may not be configured. Push notifications will not work.');
      print('⚠️ This is normal for web development. Use mobile device for testing.');
      // silently ignore if firebase not configured yet
    }
  }

  static final _lightTheme = ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFFFF6B35), // Official OneTapp orange
      primary: const Color(0xFFFF6B35),
      secondary: const Color(0xFF2D3748),
      surface: Colors.white,
      onSurface: const Color(0xFF2D3748),
    ),
    useMaterial3: true,
    brightness: Brightness.light,
  );

  static final _darkTheme = ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFFFF6B35), // Official OneTapp orange
      primary: const Color(0xFFFF6B35),
      secondary: const Color(0xFF4A5568),
      surface: const Color(0xFF1A202C),
      onSurface: Colors.white,
      brightness: Brightness.dark,
    ),
    useMaterial3: true,
    brightness: Brightness.dark,
  );
}
