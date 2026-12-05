import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'package:flutter_basic/app/routes/app_routes.dart';
import 'package:flutter_basic/features/auth/utils/auth_validators.dart';
import 'package:flutter_basic/features/auth/widgets/auth_divider.dart';
import 'package:flutter_basic/features/auth/widgets/auth_logo.dart';
import 'package:flutter_basic/features/auth/widgets/auth_primary_button.dart';
import 'package:flutter_basic/features/auth/widgets/auth_social_buttons.dart';
import 'package:flutter_basic/features/auth/widgets/auth_switch_link.dart';
import 'package:flutter_basic/features/auth/widgets/auth_text_field.dart';
import 'package:flutter_basic/features/auth/widgets/auth_title.dart';
import 'package:flutter_basic/features/auth/widgets/forgot_password_button.dart';

class LoginForm extends StatelessWidget {
  const LoginForm({
    required this.usernameController,
    required this.passwordController,
    required this.hidePassword,
    required this.isLoading,
    required this.onTogglePassword,
    required this.onLogin,
  });

  final TextEditingController usernameController;
  final TextEditingController passwordController;
  final bool hidePassword;
  final bool isLoading;
  final VoidCallback onTogglePassword;
  final VoidCallback onLogin;

  @override
  Widget build(BuildContext context) {
    return Form(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 40),
          const AuthLogo(),
          const SizedBox(height: 24),
          const AuthTitle(
            title: 'Welcome to Kaifin',
            subtitle: 'Login to continue',
          ),
          const SizedBox(height: 40),
          AuthTextField(
            controller: usernameController,
            label: 'Username',
            icon: LucideIcons.user,
            validator: (value) => requiredText(value, 'Username is required'),
          ),
          const SizedBox(height: 16),
          AuthTextField(
            controller: passwordController,
            label: 'Password',
            icon: LucideIcons.lock,
            obscureText: hidePassword,
            suffix: IconButton(
              onPressed: onTogglePassword,
              icon: Icon(
                hidePassword ? LucideIcons.eyeOff : LucideIcons.eye,
                color: Colors.grey.shade600,
              ),
            ),
            validator: (value) => requiredText(value, 'Password is required'),
          ),
          ForgotPasswordButton(onPressed: () {}),
          const SizedBox(height: 16),
          Builder(
            builder: (formContext) => AuthPrimaryButton(
              label: 'Login',
              isLoading: isLoading,
              onPressed: () {
                if (Form.of(formContext).validate()) onLogin();
              },
            ),
          ),
          const SizedBox(height: 24),
          const AuthDivider(),
          const SizedBox(height: 16),
          const AuthSocialButtons(),
          const SizedBox(height: 24),
          AuthSwitchLink(
            text: "Don't have an account?",
            actionText: 'Sign up',
            onPressed: () => Navigator.pushNamed(context, AppRoutes.register),
          ),
        ],
      ),
    );
  }
}
