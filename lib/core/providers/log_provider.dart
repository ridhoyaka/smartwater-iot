import 'package:flutter/foundation.dart';
import '../models/log_model.dart';

class LogProvider extends ChangeNotifier {
  final List<LogModel> _logs = [
    LogModel(
      id: '1',
      message: 'Sistem monitoring aktif',
      timestamp: DateTime.now().subtract(const Duration(minutes: 30)),
      type: 'info',
    ),
    LogModel(
      id: '2',
      message: 'Pompa Dinyalakan (Auto)',
      timestamp: DateTime.now().subtract(const Duration(hours: 1)),
      type: 'success',
    ),
    LogModel(
      id: '3',
      message: 'Air tandon mencapai batas atas, pompa dimatikan',
      timestamp: DateTime.now().subtract(const Duration(hours: 2)),
      type: 'warning',
    ),
    LogModel(
      id: '4',
      message: 'Pengguna login: dika@email.com',
      timestamp: DateTime.now().subtract(const Duration(hours: 3)),
      type: 'info',
    ),
  ];

  List<LogModel> get allLogs => _logs;
  List<LogModel> get recentLogs => _logs.take(3).toList();

  void addLog(String message, {String type = 'info'}) {
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    _logs.insert(
      0,
      LogModel(id: id, message: message, timestamp: DateTime.now(), type: type),
    );
    if (_logs.length > 50) {
      _logs.removeLast();
    }
    notifyListeners();
  }
}

