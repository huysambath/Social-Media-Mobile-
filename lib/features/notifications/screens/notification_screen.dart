import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import 'package:flutter_basic/core/utils/user_text_utils.dart';
import 'package:flutter_basic/features/notifications/models/app_notification.dart';
import 'package:flutter_basic/features/notifications/providers/notification_provider.dart';
import 'package:flutter_basic/features/notifications/widgets/notification_row.dart';
import 'package:flutter_basic/features/posts/screens/post_detail_screen.dart';
import 'package:flutter_basic/features/profile/screens/user_profile_screen.dart';

const _blue = Color(0xFF2563EB);

/// The notifications list. The web shows it in a dropdown under the bell;
/// a phone has no room for that, so it gets the whole screen.
class NotificationScreen extends StatefulWidget {
  const NotificationScreen();

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  @override
  void initState() {
    super.initState();
    // The list is fetched on open, the same moment the web opens its panel.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<NotificationProvider>().load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<NotificationProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFFF7FAFF),
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text(
          'Notifications',
          style: TextStyle(
            color: Color(0xFF0F172A),
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: Column(
        children: [
          _CountBar(
            unreadCount: provider.unreadCount,
            onMarkAllRead: provider.markAllRead,
          ),
          Expanded(child: _Body(provider: provider)),
        ],
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.provider});

  final NotificationProvider provider;

  @override
  Widget build(BuildContext context) {
    final items = provider.items;

    if (provider.isLoading && items.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.errorMessage.isNotEmpty && items.isEmpty) {
      return _Message(
        icon: LucideIcons.triangleAlert,
        title: provider.errorMessage,
        subtitle: 'Pull down to try again.',
        onRetry: provider.load,
      );
    }

    // RefreshIndicator needs something scrollable underneath it, so the
    // empty message sits in a list that can still be pulled.
    return RefreshIndicator(
      onRefresh: provider.load,
      child: items.isEmpty
          ? ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: const [
                SizedBox(height: 120),
                _Message(
                  icon: LucideIcons.bellOff,
                  title: 'You are all caught up.',
                  subtitle: 'New notifications show up here.',
                ),
              ],
            )
          : ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              itemCount: items.length,
              separatorBuilder: (_, _) =>
                  const Divider(height: 1, color: Color(0xFFE9EDF3)),
              itemBuilder: (context, index) => NotificationRow(
                notification: items[index],
                onTap: () => _openNotification(context, items[index]),
                onDelete: () => provider.deleteNotification(items[index]),
              ),
            ),
    );
  }

  void _openNotification(BuildContext context, AppNotification notification) {
    provider.markRead(notification);

    if (notification.kind == NotificationKind.follow) {
      Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (_) => UserProfileScreen(
            userId: notification.senderId,
            displayName: notification.senderName,
            userName: notification.senderName,
            profileImage: notification.senderImage,
            initials: buildInitials(userName: notification.senderName),
          ),
        ),
      );
      return;
    }

    final postId = notification.postId;
    if (postId == null) return;

    Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => PostDetailScreen(postId: postId)),
    );
  }
}

/// "3 unread" on the left, "Mark all as read" on the right.
class _CountBar extends StatelessWidget {
  const _CountBar({required this.unreadCount, required this.onMarkAllRead});

  final int unreadCount;
  final VoidCallback onMarkAllRead;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 0, 8, 12),
      child: Row(
        children: [
          Text(
            '$unreadCount unread',
            style: const TextStyle(
              color: Color(0xFF64748B),
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const Spacer(),
          TextButton(
            onPressed: unreadCount == 0 ? null : onMarkAllRead,
            style: TextButton.styleFrom(
              foregroundColor: _blue,
              disabledForegroundColor: const Color(0xFF94A3B8),
              textStyle: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
            child: const Text('Mark all as read'),
          ),
        ],
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onRetry,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 44, color: const Color(0xFF94A3B8)),
          const SizedBox(height: 14),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFF475569),
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 14),
          ),
          if (onRetry != null) ...[
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: onRetry,
              style: OutlinedButton.styleFrom(
                foregroundColor: _blue,
                side: const BorderSide(color: Color(0xFFBFD4FF)),
              ),
              child: const Text('Try again'),
            ),
          ],
        ],
      ),
    );
  }
}

/// Bell with the unread count over it, for the app bars.
class NotificationBell extends StatelessWidget {
  const NotificationBell({this.color = Colors.black87, this.size = 24});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final unread = context.watch<NotificationProvider>().unreadCount;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        IconButton(
          tooltip: 'Notifications',
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const NotificationScreen()),
          ),
          icon: Icon(LucideIcons.bell, size: size, color: color),
        ),
        if (unread > 0)
          Positioned(
            top: 5,
            right: 3,
            child: Container(
              width: 16,
              height: 16,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: Color(0xFFFF4D5E),
                shape: BoxShape.circle,
              ),
              child: Text(
                unread > 9 ? '9+' : '$unread',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 9,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
