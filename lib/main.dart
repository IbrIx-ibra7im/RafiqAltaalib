import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'theme/app_theme.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ZaakerApp());
}

class ZaakerApp extends StatelessWidget {
  const ZaakerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ذاكر - رفيقك في رحلة المذاكرة',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.themeData,
      home: const AuthChecker(),
    );
  }
}

/// التحقق من حالة تسجيل الدخول وتوجيه المستخدم
class AuthChecker extends StatefulWidget {
  const AuthChecker({super.key});

  @override
  State<AuthChecker> createState() => _AuthCheckerState();
}

class _AuthCheckerState extends State<AuthChecker> {
  bool _isLoading = true;
  bool _isLoggedIn = false;

  @override
  void initState() {
    super.initState();
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    final prefs = await SharedPreferences.getInstance();
    final loggedIn = prefs.getBool('is_logged_in') ?? false;
    if (!mounted) return;
    setState(() {
      _isLoggedIn = loggedIn;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          backgroundColor: AppTheme.primaryMaroon,
          body: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: const [
                Icon(Icons.school_rounded, color: Colors.white, size: 70),
                SizedBox(height: 16),
                Text(
                  'ذاكر',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 36,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.5,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'رفيقك في رحلة المذاكرة',
                  style: TextStyle(
                    color: Color(0xFFF3D5D7),
                    fontSize: 16,
                  ),
                ),
                SizedBox(height: 30),
                CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
              ],
            ),
          ),
        ),
      );
    }

    return Directionality(
      textDirection: TextDirection.rtl,
      child: _isLoggedIn ? const HomeScreen() : const LoginScreen(),
    );
  }
}
