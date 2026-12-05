import 'package:flutter/material.dart';
import 'package:flutter_basic/core/widgets/logged_in_user_avatar.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class ProfileCreatePostBox extends StatelessWidget {
  const ProfileCreatePostBox({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 68,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x080F172A),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          const LoggedInUserAvatar(radius: 20),
          const SizedBox(width: 10),
          Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: onTap,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 1,
                  vertical: 12,
                ),
                child: const Text(
                  "What's on your mind?",
                  style: TextStyle(
                    color: Color(0xFF8A96AA),
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 2),
          const SizedBox(
            width: 100,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Icon(LucideIcons.image, color: Color(0xFF38A836), size: 22),
                Icon(LucideIcons.video, color: Color(0xFF2563EB), size: 22),
                Icon(LucideIcons.smile, color: Color(0xFFF59E0B), size: 22),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
