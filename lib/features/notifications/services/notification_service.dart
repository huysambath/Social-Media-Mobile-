import 'package:flutter_basic/core/constants/api_constants.dart';
import 'package:flutter_basic/core/network/api_client.dart';
import 'package:flutter_basic/core/utils/json_utils.dart';
import 'package:flutter_basic/features/notifications/models/app_notification.dart';

class NotificationService {
  NotificationService({ApiClient? client}) {
    _client = client ?? ApiClient();
  }

  late final ApiClient _client;

  Future<NotificationList> getNotifications({
    int page = 1,
    int perPage = 20,
  }) async {
    final response = await _client.dio.get(
      ApiConstants.notificationsPath,
      queryParameters: {'page': page, 'perpage': perPage},
      options: await _client.authOptions(),
    );

    return NotificationList.fromResponse(response.data);
  }

  Future<int> getUnreadCount() async {
    final response = await _client.dio.get(
      ApiConstants.unreadNotificationCountPath,
      options: await _client.authOptions(),
    );

    final data = readMap(readMap(response.data)['data']);

    return readInt(data['unread_count']);
  }

  Future<void> markRead(int notificationId) async {
    await _client.dio.put(
      ApiConstants.readNotificationPath(notificationId),
      options: await _client.authOptions(),
    );
  }

  Future<void> markAllRead() async {
    await _client.dio.put(
      ApiConstants.readAllNotificationsPath,
      options: await _client.authOptions(),
    );
  }

  Future<void> delete(int notificationId) async {
    await _client.dio.delete(
      ApiConstants.deleteNotificationPath(notificationId),
      options: await _client.authOptions(),
    );
  }
}
