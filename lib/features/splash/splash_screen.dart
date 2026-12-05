import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

import 'package:flutter_basic/app/routes/app_routes.dart';
import 'package:flutter_basic/core/storage/secure_storage.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen();

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final _storage = SecureStorage();

  @override
  void initState() {
    super.initState();
    _checkLogin();
  }

  Future<void> _checkLogin() async {
    await Future.delayed(const Duration(seconds: 2));

    final token = await _storage.getToken();
    if (!mounted) return;

    if (token != null && token.isNotEmpty) {
      Navigator.pushReplacementNamed(context, AppRoutes.home);
      return;
    }
    Navigator.pushReplacementNamed(context, AppRoutes.login);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFAAC9FF), Color(0xFF7BB0FF), Color(0xFF6FA1DA)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const Spacer(flex: 2),
              Image.asset(
                'assets/images/kaifin_logo.png',
                width: 90,
                height: 90,
              ),
              const SizedBox(height: 12),
              const Text(
                'Kaifin',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Study anytime, anywhere with KaiFin',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.white.withValues(alpha: 0.7),
                  letterSpacing: 1,
                ),
              ),
              const Spacer(),
              SizedBox(
                width: 300,
                height: 300,
                child: Lottie.asset('assets/animations/student.json'),
              ),
              const Spacer(flex: 2),
              SizedBox(
                width: 70,
                height: 70,
                child: Lottie.asset('assets/animations/loading.json'),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}
