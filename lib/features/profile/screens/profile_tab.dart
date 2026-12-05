import 'package:flutter/material.dart';
import 'package:flutter_basic/app/routes/app_routes.dart';
import 'package:flutter_basic/features/auth/provider/auth_provider.dart';
import 'package:flutter_basic/features/posts/providers/post_provider.dart';
import 'package:flutter_basic/features/posts/providers/save_provider.dart';
import 'package:flutter_basic/features/profile/widgets/profile_content_section.dart';
import 'package:flutter_basic/features/profile/widgets/profile_create_post_box.dart';
import 'package:flutter_basic/features/profile/widgets/profile_header.dart';
import 'package:flutter_basic/features/profile/widgets/profile_info.dart';
import 'package:provider/provider.dart';

class ProfileTab extends StatefulWidget {
  const ProfileTab();

  @override
  State<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
  String _selectedProfileTab = 'All';

  void _openCreatePostScreen() {
    Navigator.of(context).pushNamed<bool>(AppRoutes.createPost);
  }

  void _selectProfileTab(String tab) {
    setState(() => _selectedProfileTab = tab);
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final postProvider = context.watch<PostProvider>();
    final saveProvider = context.watch<SaveProvider>();

    return ColoredBox(
      color: Colors.white,
      child: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 110),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const ProfileHeader(),
              const SizedBox(height: 14),
              const ProfileBio(),
              const SizedBox(height: 14),
              const ProfileStats(),
              const SizedBox(height: 20),
              ProfileCreatePostBox(onTap: _openCreatePostScreen),
              const SizedBox(height: 16),
              ProfileContentTabs(
                selectedTab: _selectedProfileTab,
                onChanged: _selectProfileTab,
              ),
              const SizedBox(height: 16),
              ProfileContentSection(
                postProvider: postProvider,
                saveProvider: saveProvider,
                auth: auth,
                selectedTab: _selectedProfileTab,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
