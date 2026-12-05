import 'package:flutter/material.dart';
import 'package:flutter_basic/features/auth/widgets/login_fail_animation.dart';
import 'package:flutter_basic/features/auth/widgets/login_form.dart';
import 'package:provider/provider.dart';

import 'package:flutter_basic/app/routes/app_routes.dart';
import 'package:flutter_basic/features/auth/models/login_request.dart';
import 'package:flutter_basic/features/auth/provider/auth_provider.dart';
import 'package:flutter_basic/features/home/providers/main_tab_provider.dart';
import 'package:flutter_basic/features/posts/providers/post_provider.dart';
import 'package:flutter_basic/features/stories/providers/story_provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen();

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _hidePassword = true;
  bool _showFailAnimation = false;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    final request = LoginRequest(
      username: _usernameController.text.trim(),
      password: _passwordController.text,
    );

    final success = await context.read<AuthProvider>().login(request);
    if (!mounted) return;

    if (success) {
      context.read<PostProvider>().clearPosts();
      context.read<StoryProvider>().clearStories();
      context.read<MainTabProvider>().select(MainTabProvider.home);
      Navigator.pushReplacementNamed(context, AppRoutes.home);
    } else {
      _showLoginFailAnimation();
    }
  }

  void _showLoginFailAnimation() {
    setState(() => _showFailAnimation = true);

    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _showFailAnimation = false);
    });
  }

  void _togglePassword() {
    setState(() => _hidePassword = !_hidePassword);
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<AuthProvider>().isLoading;

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      body: Stack(
        children: [
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 40,
                ),
                child: LoginForm(
                  usernameController: _usernameController,
                  passwordController: _passwordController,
                  hidePassword: _hidePassword,
                  isLoading: isLoading,
                  onTogglePassword: _togglePassword,
                  onLogin: _login,
                ),
              ),
            ),
          ),
          if (_showFailAnimation) const LoginFailAnimation(),
        ],
      ),
    );
  }
}
