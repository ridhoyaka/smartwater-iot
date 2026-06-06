class LogModel {
  final String id;
  final String message;
  final DateTime timestamp;
  final String type; // 'info', 'warning', 'danger', 'success'

  LogModel({
    required this.id,
    required this.message,
    required this.timestamp,
    required this.type,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'message': message,
    'timestamp': timestamp.toIso8601String(),
    'type': type,
  };

  factory LogModel.fromJson(Map<String, dynamic> json) => LogModel(
    id: json['id'] ?? '',
    message: json['message'] ?? '',
    timestamp: DateTime.parse(json['timestamp']),
    type: json['type'] ?? 'info',
  );

  String get formattedTime {
    return '${timestamp.hour.toString().padLeft(2, '0')}:${timestamp.minute.toString().padLeft(2, '0')} WIB';
  }

  String get formattedDate {
    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    return '${timestamp.day} ${months[timestamp.month - 1]} ${timestamp.year}';
  }
}

