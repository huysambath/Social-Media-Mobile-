import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'package:flutter_basic/features/auth/widgets/auth_divider.dart';
import 'package:flutter_basic/features/auth/widgets/auth_logo.dart';
import 'package:flutter_basic/features/auth/widgets/auth_primary_button.dart';
import 'package:flutter_basic/features/auth/widgets/auth_social_buttons.dart';
import 'package:flutter_basic/features/auth/widgets/auth_switch_link.dart';
import 'package:flutter_basic/features/auth/widgets/auth_text_field.dart';
import 'package:flutter_basic/features/auth/widgets/auth_title.dart';
import 'package:flutter_basic/features/auth/utils/auth_validators.dart';

class RegisterForm extends StatelessWidget {
  const RegisterForm({
    required this.firstNameController,
    required this.lastNameController,
    required this.usernameController,
    required this.emailController,
    required this.passwordController,
    required this.hidePassword,
    required this.isLoading,
    required this.onTogglePassword,
    required this.onCreateUser,
    required this.onSignIn,
  });

  final TextEditingController firstNameController;
  final TextEditingController lastNameController;
  final TextEditingController usernameController;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final bool hidePassword;
  final bool isLoading;
  final VoidCallback onTogglePassword;
  final VoidCallback onCreateUser;
  final VoidCallback onSignIn;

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
            title: 'Create Account',
            subtitle: 'Sign up to get started',
          ),
          const SizedBox(height: 40),
          Row(
            children: [
              Expanded(
                child: AuthTextField(
                  controller: firstNameController,
                  label: 'First Name',
                  validator: (value) => requiredText(value, 'Required'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AuthTextField(
                  controller: lastNameController,
                  label: 'Last Name',
                  validator: (value) => requiredText(value, 'Required'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          AuthTextField(
            controller: usernameController,
            label: 'Username',
            icon: LucideIcons.user,
            validator: (value) => requiredText(value, 'Username is required'),
          ),
          const SizedBox(height: 16),
          AuthTextField(
            controller: emailController,
            label: 'Email',
            icon: LucideIcons.mail,
            keyboardType: TextInputType.emailAddress,
            validator: validateEmail,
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
            validator: validatePassword,
          ),
          const SizedBox(height: 16),
          Builder(
            builder: (formContext) => AuthPrimaryButton(
              label: 'Create Account',
              isLoading: isLoading,
              onPressed: () {
                if (Form.of(formContext).validate()) onCreateUser();
              },
            ),
          ),
          const SizedBox(height: 24),
          const AuthDivider(),
          const SizedBox(height: 16),
          const AuthSocialButtons(),
          const SizedBox(height: 24),
          AuthSwitchLink(
            text: 'Already have an account?',
            actionText: 'Sign in',
            onPressed: onSignIn,
          ),
        ],
      ),
    );
  }
}
