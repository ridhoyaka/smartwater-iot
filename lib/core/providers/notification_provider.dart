import 'package:flutter/foundation.dart';
import '../models/notification_model.dart';

class NotificationProvider extends ChangeNotifier {
  final List<NotificationModel> _notifications = [
    NotificationModel(
      id: 1,
      type: 'info',
      title: 'Sistem Aktif',
      message: 'Sistem tandon air berjalan dalam mode Otomatis.',
      isRead: false,
      timestamp: DateTime.now().subtract(const Duration(minutes: 5)),
    ),
    NotificationModel(
      id: 2,
      type: 'warning',
      title: 'Peringatan Level Air',
      message: 'Volume air sempat menyentuh batas bawah 15%.',
      isRead: true,
      timestamp: DateTime.now().subtract(const Duration(hours: 2)),
    ),
  ];

  List<NotificationModel> get allNotifications => _notifications;

  List<NotificationModel> get unreadNotifications =>
      _notifications.where((n) => !n.isRead).toList();

  int get unreadCount => unreadNotifications.length;

  void addNotification({
    required String type,
    required String title,
    required String message,
  }) {
    final id = _notifications.isEmpty
        ? 1
        : _notifications.map((n) => n.id).reduce((a, b) => a > b ? a : b) + 1;

    _notifications.insert(
      0,
      NotificationModel(
        id: id,
        type: type,
        title: title,
        message: message,
        isRead: false,
        timestamp: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  void markAsRead(int id) {
    final notif = _notifications.firstWhere(
      (n) => n.id == id,
      orElse: () => NotificationModel(
        id: -1,
        type: '',
        title: '',
        message: '',
        timestamp: DateTime.now(),
      ),
    );
    if (notif.id != -1) {
      notif.isRead = true;
      notifyListeners();
    }
  }

  void markAllAsRead() {
    for (var n in _notifications) {
      n.isRead = true;
    }
    notifyListeners();
  }

  void deleteNotification(int id) {
    _notifications.removeWhere((n) => n.id == id);
    notifyListeners();
  }
}

