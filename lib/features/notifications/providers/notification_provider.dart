import 'package:flutter/foundation.dart';

import 'package:flutter_basic/features/notifications/models/app_notification.dart';
import 'package:flutter_basic/features/notifications/services/notification_service.dart';

/// Holds the notification list, so the bell badge and the screen agree on
/// how many are still unread.
///
/// Reads are sent to the API and applied locally straight away, the same as
/// the web panel does, so a row does not sit there looking unread while the
/// request is in flight.
class NotificationProvider extends ChangeNotifier {
  NotificationProvider({NotificationService? service}) {
    _service = service ?? NotificationService();
  }

  late final NotificationService _service;

  List<AppNotification> _items = [];
  int _unreadCount = 0;
  bool _isLoading = false;
  String _errorMessage = '';

  List<AppNotification> get items => List.unmodifiable(_items);
  int get unreadCount => _unreadCount;
  bool get hasUnread => _unreadCount > 0;
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;

  Future<void> load() async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      final list = await _service.getNotifications();
      _items = list.notifications;
      _unreadCount = await _service.getUnreadCount();
    } catch (error) {
      _errorMessage = 'Could not load notifications.';
      debugPrint('Notifications failed to load: $error');
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Only the badge, for screens that show the bell without the list.
  Future<void> refreshUnreadCount() async {
    try {
      _unreadCount = await _service.getUnreadCount();
      notifyListeners();
    } catch (error) {
      debugPrint('Unread count failed to load: $error');
    }
  }

  Future<void> markRead(AppNotification notification) async {
    if (notification.isRead) return;

    _applyRead([notification.id]);

    try {
      await _service.markRead(notification.id);
    } catch (error) {
      debugPrint('Could not mark notification as read: $error');
      // The server did not take it, so put the row back as it was.
      await load();
    }
  }

  Future<void> markAllRead() async {
    if (!hasUnread) return;

    _applyRead(_items.map((item) => item.id).toList());

    try {
      await _service.markAllRead();
    } catch (error) {
      debugPrint('Could not mark all notifications as read: $error');
      await load();
    }
  }

  Future<bool> deleteNotification(AppNotification notification) async {
    final removedIndex = _items.indexWhere(
      (item) => item.id == notification.id,
    );
    if (removedIndex == -1) return false;

    final removed = _items[removedIndex];
    _items = [
      for (final item in _items)
        if (item.id != removed.id) item,
    ];
    if (!removed.isRead) {
      _unreadCount = _items.where((item) => !item.isRead).length;
    }
    notifyListeners();

    try {
      await _service.delete(removed.id);
      return true;
    } catch (error) {
      debugPrint('Could not delete notification: $error');
      // Put the row back where it was, rather than reloading everything.
      _items = [
        ..._items.sublist(0, removedIndex),
        removed,
        ..._items.sublist(removedIndex),
      ];
      _unreadCount = _items.where((item) => !item.isRead).length;
      notifyListeners();
      return false;
    }
  }

  void _applyRead(List<int> ids) {
    _items = [
      for (final item in _items)
        ids.contains(item.id) ? item.copyWith(isRead: true) : item,
    ];
    _unreadCount = _items.where((item) => !item.isRead).length;
    notifyListeners();
  }
}
