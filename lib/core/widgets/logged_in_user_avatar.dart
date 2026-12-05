import 'package:flutter/material.dart';
import 'package:flutter_basic/core/constants/api_constants.dart';
import 'package:flutter_basic/features/auth/provider/auth_provider.dart';
import 'package:provider/provider.dart';

/// Displays the current user's avatar across home interfaces.
class LoggedInUserAvatar extends StatelessWidget {
  const LoggedInUserAvatar({required this.radius});

  final double radius;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return UserProfileAvatar(
      radius: radius,
      profileImage: auth.profileImage,
      initials: auth.initials,
    );
  }
}

class UserProfileAvatar extends StatelessWidget {
  const UserProfileAvatar({
    required this.radius,
    required this.profileImage,
    required this.initials,
  });

  final double radius;
  final String? profileImage;
  final String initials;

  @override
  Widget build(BuildContext context) {
    final imageUrl = ApiConstants.mediaUrl(profileImage ?? '');
    final Widget avatar;

    if (imageUrl.isNotEmpty) {
      avatar = CircleAvatar(
        radius: radius,
        backgroundColor: const Color(0xFFF3F4F6),
        backgroundImage: NetworkImage(imageUrl),
      );
    } else {
      avatar = CircleAvatar(
        radius: radius,
        backgroundColor: const Color(0xFFE0F2FE),
        child: Text(
          initials,
          style: TextStyle(
            color: const Color(0xFF0369A1),
            fontSize: radius * 0.7,
            fontWeight: FontWeight.w800,
          ),
        ),
      );
    }

    return avatar;
  }
}
