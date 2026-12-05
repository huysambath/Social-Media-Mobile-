import 'package:flutter/material.dart';
import 'package:flutter_basic/features/auth/widgets/register_form.dart';
import 'package:provider/provider.dart';

import 'package:flutter_basic/features/auth/models/register_request.dart';
import 'package:flutter_basic/features/auth/provider/auth_provider.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen();

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _hidePassword = true;

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _createUser() async {
    final request = RegisterRequest(
      firstName: _firstNameController.text.trim(),
      lastName: _lastNameController.text.trim(),
      username: _usernameController.text.trim(),
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );

    final success = await context.read<AuthProvider>().register(request);
    if (!mounted) return;

    if (success) {
      _showSnackBar('Registration successful', Colors.green);
      Navigator.pop(context);
    } else {
      final error = context.read<AuthProvider>().errorMessage;
      _showSnackBar(error ?? 'Registration failed', Colors.redAccent);
    }
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _togglePassword() {
    setState(() => _hidePassword = !_hidePassword);
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<AuthProvider>().isLoading;

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
            child: RegisterForm(
              firstNameController: _firstNameController,
              lastNameController: _lastNameController,
              usernameController: _usernameController,
              emailController: _emailController,
              passwordController: _passwordController,
              hidePassword: _hidePassword,
              isLoading: isLoading,
              onTogglePassword: _togglePassword,
              onCreateUser: _createUser,
              onSignIn: () => Navigator.pop(context),
            ),
          ),
        ),
      ),
    );
  }
}
