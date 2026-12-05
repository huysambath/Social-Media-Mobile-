import 'package:flutter/material.dart';

class AuthSocialButtons extends StatelessWidget {
  const AuthSocialButtons();

  @override
  Widget build(BuildContext context) {
    return const Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        SocialLoginIcon(assetPath: 'assets/images/logo_google.png'),
        SocialLoginIcon(assetPath: 'assets/images/logo_facebook.png'),
        SocialLoginIcon(assetPath: 'assets/images/logo_apple.png'),
      ],
    );
  }
}

class SocialLoginIcon extends StatelessWidget {
  const SocialLoginIcon({required this.assetPath});

  final String assetPath;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 70,
      height: 70,
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Image.asset(assetPath),
      ),
    );
  }
}
