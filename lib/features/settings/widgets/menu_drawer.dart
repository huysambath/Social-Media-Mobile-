import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import 'package:flutter_basic/app/routes/app_routes.dart';
import 'package:flutter_basic/core/widgets/logged_in_user_avatar.dart';
import 'package:flutter_basic/features/auth/provider/auth_provider.dart';
import 'package:flutter_basic/features/friends/providers/follow_provider.dart';
import 'package:flutter_basic/features/friends/providers/suggested_friends_provider.dart';
import 'package:flutter_basic/features/home/providers/main_tab_provider.dart';
import 'package:flutter_basic/features/posts/providers/post_provider.dart';
import 'package:flutter_basic/features/stories/providers/story_provider.dart';

/// The tabs the shortcuts jump to, in bottom navigation order.
class MenuTabs {
  const MenuTabs._();

  static const home = 0;
  static const friends = 1;
  static const courses = 2;
  static const articles = 3;
  static const music = 4;
  static const profile = 5;
}

/// One shortcut tile in the grid at the top of the menu.
class _Shortcut {
  const _Shortcut({
    required this.icon,
    required this.label,
    required this.color,
    required this.tabIndex,
  });

  final IconData icon;
  final String label;
  final Color color;
  final int tabIndex;
}

const _shortcuts = [
  _Shortcut(
    icon: LucideIcons.users,
    label: 'Friends',
    color: Color(0xFF2563EB),
    tabIndex: MenuTabs.friends,
  ),
  _Shortcut(
    icon: LucideIcons.graduationCap,
    label: 'My Learning',
    color: Color(0xFF16A34A),
    tabIndex: MenuTabs.courses,
  ),
  _Shortcut(
    icon: LucideIcons.newspaper,
    label: 'Articles',
    color: Color(0xFFF97316),
    tabIndex: MenuTabs.articles,
  ),
  _Shortcut(
    icon: LucideIcons.bookmark,
    label: 'Saved',
    color: Color(0xFF8B5CF6),
    tabIndex: MenuTabs.profile,
  ),
  _Shortcut(
    icon: LucideIcons.house,
    label: 'Feed',
    color: Color(0xFF0EA5E9),
    tabIndex: MenuTabs.home,
  ),
  _Shortcut(
    icon: LucideIcons.music,
    label: 'Music',
    color: Color(0xFFEC4899),
    tabIndex: MenuTabs.music,
  ),
];

/// The slide-in menu behind the hamburger button, laid out like the
/// Facebook menu: your profile, shortcuts, then the settings sections.
class MenuDrawer extends StatelessWidget {
  const MenuDrawer({required this.onSelectTab});

  /// Switches the bottom navigation to the given tab.
  final ValueChanged<int> onSelectTab;

  void _goToTab(BuildContext context, int tabIndex) {
    Navigator.pop(context);
    onSelectTab(tabIndex);
  }

  // These settings have no screen behind them yet.
  void _showComingSoon(BuildContext context, String label) {
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text('$label is not available yet'),
      ),
    );
  }

  Future<void> _logout(BuildContext context) async {
    final navigator = Navigator.of(context);
    final postProvider = context.read<PostProvider>();
    final storyProvider = context.read<StoryProvider>();
    final followProvider = context.read<FollowProvider>();
    final suggestedFriendsProvider = context.read<SuggestedFriendsProvider>();
    final mainTabProvider = context.read<MainTabProvider>();

    await context.read<AuthProvider>().logout();

    postProvider.clearPosts();
    storyProvider.clearStories();
    followProvider.clearFollows();
    suggestedFriendsProvider.clearFriends();
    mainTabProvider.select(MainTabProvider.home);

    navigator.pushNamedAndRemoveUntil(AppRoutes.login, (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: const Color(0xFFF7F8FA),
      width: MediaQuery.sizeOf(context).width * 0.86,
      child: SafeArea(
        child: Column(
          children: [
            const _MenuTitleBar(),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(14, 0, 14, 20),
                children: [
                  _ProfileCard(
                    onTap: () => _goToTab(context, MenuTabs.profile),
                  ),
                  const SizedBox(height: 14),
                  _ShortcutGrid(
                    onSelected: (shortcut) =>
                        _goToTab(context, shortcut.tabIndex),
                  ),
                  const SizedBox(height: 14),
                  _MenuSection(
                    icon: LucideIcons.settings,
                    title: 'Settings & privacy',
                    children: [
                      _MenuLink(
                        icon: LucideIcons.settings,
                        label: 'Settings',
                        onTap: () => _showComingSoon(context, 'Settings'),
                      ),
                      _MenuLink(
                        icon: LucideIcons.lock,
                        label: 'Privacy checkup',
                        onTap: () =>
                            _showComingSoon(context, 'Privacy checkup'),
                      ),
                      _MenuLink(
                        icon: LucideIcons.bell,
                        label: 'Notification settings',
                        onTap: () =>
                            _showComingSoon(context, 'Notification settings'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _MenuSection(
                    icon: LucideIcons.circleHelp,
                    title: 'Help & support',
                    children: [
                      _MenuLink(
                        icon: LucideIcons.circleHelp,
                        label: 'Help centre',
                        onTap: () => _showComingSoon(context, 'Help centre'),
                      ),
                      _MenuLink(
                        icon: LucideIcons.flag,
                        label: 'Report a problem',
                        onTap: () =>
                            _showComingSoon(context, 'Report a problem'),
                      ),
                      _MenuLink(
                        icon: LucideIcons.fileText,
                        label: 'Terms & policies',
                        onTap: () =>
                            _showComingSoon(context, 'Terms & policies'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _LogoutButton(onPressed: () => _logout(context)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuTitleBar extends StatelessWidget {
  const _MenuTitleBar();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 12, 8),
      child: Row(
        children: [
          const Expanded(
            child: Text(
              'Menu',
              style: TextStyle(
                color: Color(0xFF111827),
                fontSize: 26,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          _CircleIconButton(
            icon: LucideIcons.x,
            tooltip: 'Close menu',
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }
}

class _CircleIconButton extends StatelessWidget {
  const _CircleIconButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      style: IconButton.styleFrom(
        backgroundColor: const Color(0xFFE9EBEF),
        foregroundColor: const Color(0xFF111827),
        minimumSize: const Size.square(38),
      ),
      icon: Icon(icon, size: 20),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final username = auth.userName?.trim() ?? '';

    return _MenuCard(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              const LoggedInUserAvatar(radius: 24),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      auth.displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF111827),
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      username.isEmpty ? 'See your profile' : '@$username',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF6B7280),
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                LucideIcons.chevronRight,
                size: 20,
                color: Color(0xFF94A3B8),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ShortcutGrid extends StatelessWidget {
  const _ShortcutGrid({required this.onSelected});

  final ValueChanged<_Shortcut> onSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Two shortcuts per row, like the Facebook menu grid.
        for (var index = 0; index < _shortcuts.length; index += 2) ...[
          if (index > 0) const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _ShortcutTile(
                  shortcut: _shortcuts[index],
                  onTap: () => onSelected(_shortcuts[index]),
                ),
              ),
              const SizedBox(width: 10),
              if (index + 1 < _shortcuts.length)
                Expanded(
                  child: _ShortcutTile(
                    shortcut: _shortcuts[index + 1],
                    onTap: () => onSelected(_shortcuts[index + 1]),
                  ),
                )
              else
                const Expanded(child: SizedBox()),
            ],
          ),
        ],
      ],
    );
  }
}

class _ShortcutTile extends StatelessWidget {
  const _ShortcutTile({required this.shortcut, required this.onTap});

  final _Shortcut shortcut;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return _MenuCard(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          child: Row(
            children: [
              Icon(shortcut.icon, size: 22, color: shortcut.color),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  shortcut.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF111827),
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MenuSection extends StatelessWidget {
  const _MenuSection({
    required this.icon,
    required this.title,
    required this.children,
  });

  final IconData icon;
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return _MenuCard(
      child: Theme(
        // Hide the divider lines the default ExpansionTile draws.
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          shape: const Border(),
          collapsedShape: const Border(),
          tilePadding: const EdgeInsets.symmetric(horizontal: 12),
          childrenPadding: const EdgeInsets.only(bottom: 6),
          leading: Icon(icon, size: 22, color: const Color(0xFF475569)),
          title: Text(
            title,
            style: const TextStyle(
              color: Color(0xFF111827),
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
          iconColor: const Color(0xFF475569),
          collapsedIconColor: const Color(0xFF475569),
          children: children,
        ),
      ),
    );
  }
}

class _MenuLink extends StatelessWidget {
  const _MenuLink({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      dense: true,
      contentPadding: const EdgeInsets.only(left: 20, right: 12),
      leading: Icon(icon, size: 20, color: const Color(0xFF64748B)),
      minLeadingWidth: 20,
      title: Text(
        label,
        style: const TextStyle(
          color: Color(0xFF334155),
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

// White rounded surface shared by every block in the menu.
class _MenuCard extends StatelessWidget {
  const _MenuCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }
}

class _LogoutButton extends StatelessWidget {
  const _LogoutButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: const Color(0xFFE9EBEF),
          foregroundColor: const Color(0xFF111827),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
        ),
        child: const Text('Log out'),
      ),
    );
  }
}
