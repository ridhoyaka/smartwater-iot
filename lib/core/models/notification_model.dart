class NotificationModel {
  final int id;
  final String type; // 'info', 'warning', 'success', 'danger'
  final String message;
  final String title;
  bool isRead;
  final DateTime timestamp;

  NotificationModel({
    required this.id,
    required this.type,
    required this.message,
    required this.title,
    this.isRead = false,
    required this.timestamp,
  });

  void markAsRead() {
    isRead = true;
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'type': type,
    'message': message,
    'title': title,
    'isRead': isRead,
    'timestamp': timestamp.toIso8601String(),
  };

  factory NotificationModel.fromJson(Map<String, dynamic> json) =>
      NotificationModel(
        id: json['id'] ?? 0,
        type: json['type'] ?? 'info',
        message: json['message'] ?? '',
        title: json['title'] ?? '',
        isRead: json['isRead'] ?? false,
        timestamp: DateTime.parse(json['timestamp']),
      );

  String get timeAgo {
    final now = DateTime.now();
    final diff = now.difference(timestamp);

    if (diff.inSeconds < 60) return 'Baru saja';
    if (diff.inMinutes < 60) return '${diff.inMinutes} menit lalu';
    if (diff.inHours < 24) return '${diff.inHours} jam lalu';
    return '${diff.inDays} hari lalu';
  }
}

