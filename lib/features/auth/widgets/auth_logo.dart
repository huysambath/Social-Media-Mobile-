import 'package:flutter/material.dart';

class AuthLogo extends StatelessWidget {
  const AuthLogo();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        width: 90,
        height: 90,
        child: Image.asset('assets/images/kaifin_logo.png'),
      ),
    );
  }
}
