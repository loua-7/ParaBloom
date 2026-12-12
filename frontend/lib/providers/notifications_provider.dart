import 'package:flutter/foundation.dart';

import '../core/api/api_client.dart';
import '../models/app_notification.dart';

/// In-app notifications backed by `/api/notifications`.
class NotificationsProvider extends ChangeNotifier {
  NotificationsProvider(this._api);

  final ApiClient _api;

  List<AppNotification> _notifications = const [];
  bool _loading = false;
  String? _error;
  Set<int> _knownIds = {};

  List<AppNotification> get notifications => _notifications;
  bool get loading => _loading;
  String? get error => _error;
  int get unreadCount => _notifications.where((item) => !item.read).length;

  /// Loads the list. When [detectNew] is true, returns the unread entries that
  /// were not known before, so the shell can raise a device notification.
  Future<List<AppNotification>> load({bool detectNew = false}) async {
    _loading = _loading || _notifications.isEmpty;
    _error = null;
    notifyListeners();
    try {
      final data = await _api.get('/api/notifications') as List<dynamic>;
      final loaded = data
          .map((json) => AppNotification.fromJson(json as Map<String, dynamic>))
          .toList();
      final fresh = detectNew
          ? loaded
              .where((item) => !_knownIds.contains(item.id) && !item.read)
              .toList()
          : <AppNotification>[];
      _notifications = loaded;
      _knownIds = loaded.map((item) => item.id).toSet();
      return fresh;
    } on ApiException catch (error) {
      _error = error.message;
      return const [];
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> markAllRead() async {
    try {
      await _api.post('/api/notifications/read');
      _notifications = _notifications
          .map(
            (item) => AppNotification(
              id: item.id,
              type: item.type,
              status: item.status,
              reference: item.reference,
              orderId: item.orderId,
              createdAt: item.createdAt,
              read: true,
            ),
          )
          .toList();
      notifyListeners();
    } on ApiException catch (error) {
      _error = error.message;
      notifyListeners();
    }
  }

  void clear() {
    _notifications = const [];
    _knownIds = {};
    _error = null;
    notifyListeners();
  }
}
