import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

class LoginFailAnimation extends StatelessWidget {
  const LoginFailAnimation();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Center(
          child: Lottie.asset(
            'assets/animations/login_fail.json',
            repeat: false,
            width: 150,
            height: 150,
          ),
        ),
      ],
    );
  }
}
