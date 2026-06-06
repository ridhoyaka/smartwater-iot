import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/tank_settings_model.dart';

enum SystemMode { automatic, manual }

enum WaterCondition { critical, low, normal, full }

enum PumpStatus { on, off }

class WaterTankProvider extends ChangeNotifier {
  // Water level state
  double _waterLevel = 75.0;
  SystemMode _systemMode = SystemMode.automatic;
  PumpStatus _pumpStatus = PumpStatus.on;
  bool _isConnected = true;
  bool _notifLowSent = false;
  bool _notifFullSent = false;
  Timer? _simulationTimer;

  // Settings
  TankSettingsModel _settings = const TankSettingsModel();

  // Chart data (last 6 readings)
  final List<double> _chartData = [50, 85, 70, 55, 30, 75];
  final List<String> _chartLabels = [
    '14:00',
    '15:00',
    '16:00',
    '17:00',
    '18:00',
    '19:00',
  ];

  // Statistics
  double _estimatedUsedLiters = 1240;
  int _fillingDurationMinutes = 38;
  String _wifiSignal = '-54 dBm';

  // Getters
  double get waterLevel => _waterLevel;
  SystemMode get systemMode => _systemMode;
  PumpStatus get pumpStatus => _pumpStatus;
  bool get isConnected => _isConnected;
  TankSettingsModel get settings => _settings;
  List<double> get chartData => _chartData;
  List<String> get chartLabels => _chartLabels;
  double get estimatedUsedLiters => _estimatedUsedLiters;
  int get fillingDurationMinutes => _fillingDurationMinutes;
  String get wifiSignal => _wifiSignal;

  bool get notifLowSent => _notifLowSent;
  bool get notifFullSent => _notifFullSent;

  WaterCondition get waterCondition {
    if (_waterLevel <= _settings.minLevel) return WaterCondition.critical;
    if (_waterLevel <= 50) return WaterCondition.low;
    if (_waterLevel >= _settings.maxLevel) return WaterCondition.full;
    return WaterCondition.normal;
  }

  String get waterConditionLabel {
    switch (waterCondition) {
      case WaterCondition.critical:
        return 'Kritis';
      case WaterCondition.low:
        return 'Menipis';
      case WaterCondition.normal:
        return 'Cukup';
      case WaterCondition.full:
        return 'Penuh';
    }
  }

  String get pumpStatusLabel {
    if (_systemMode == SystemMode.automatic) {
      return _pumpStatus == PumpStatus.on ? 'Menyala (Auto)' : 'Mati (Auto)';
    }
    return _pumpStatus == PumpStatus.on ? 'Menyala (Manual)' : 'Mati (Manual)';
  }

  String get systemModeLabel =>
      _systemMode == SystemMode.automatic ? 'OTOMATIS' : 'MANUAL';

  WaterTankProvider() {
    _loadSettings();
    _startSimulation();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final minLevel = prefs.getInt('cfg_min_level') ?? 15;
    final maxLevel = prefs.getInt('cfg_max_level') ?? 85;
    final capacity = prefs.getInt('cfg_capacity') ?? 1000;
    _settings = TankSettingsModel(
      minLevel: minLevel,
      maxLevel: maxLevel,
      tankCapacityLiter: capacity,
    );
    notifyListeners();
  }

  Future<void> saveSettings(TankSettingsModel newSettings) async {
    _settings = newSettings;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('cfg_min_level', newSettings.minLevel);
    await prefs.setInt('cfg_max_level', newSettings.maxLevel);
    await prefs.setInt('cfg_capacity', newSettings.tankCapacityLiter);
    _notifLowSent = false;
    _notifFullSent = false;
    notifyListeners();
  }

  void _startSimulation() {
    _simulationTimer = Timer.periodic(const Duration(seconds: 2), (_) {
      _runAutoLogic();
    });
  }

  void _runAutoLogic() {
    if (_pumpStatus == PumpStatus.on) {
      _waterLevel = (_waterLevel + 5).clamp(0, 100);
    } else {
      _waterLevel = (_waterLevel - 1).clamp(0, 100);
    }

    // Update chart (rolling window)
    if (_chartData.length >= 6) {
      _chartData.removeAt(0);
    }
    _chartData.add(_waterLevel);

    // Update stats
    _estimatedUsedLiters += 0.5;
    if (_pumpStatus == PumpStatus.on) {
      _fillingDurationMinutes += 0;
    }

    if (_systemMode == SystemMode.automatic) {
      _applyAutomaticControl();
    }

    notifyListeners();
  }

  void _applyAutomaticControl() {
    if (_waterLevel <= _settings.minLevel) {
      if (_pumpStatus != PumpStatus.on) {
        _pumpStatus = PumpStatus.on;
      }
      if (!_notifLowSent) {
        _notifLowSent = true;
        _notifFullSent = false;
        _onLowWaterAlert();
      }
    } else if (_waterLevel >= _settings.maxLevel) {
      if (_pumpStatus != PumpStatus.off) {
        _pumpStatus = PumpStatus.off;
      }
      if (!_notifFullSent) {
        _notifFullSent = true;
        _notifLowSent = false;
        _onFullWaterAlert();
      }
    }

    // Reset notification flags when in mid range
    if (_waterLevel > (_settings.minLevel + 5) &&
        _waterLevel < (_settings.maxLevel - 5)) {
      _notifLowSent = false;
      _notifFullSent = false;
    }
  }

  // Callbacks for notifications (set externally)
  Function(double level)? onLowWater;
  Function(double level)? onFullWater;
  Function(String action)? onPumpAction;

  void _onLowWaterAlert() {
    onLowWater?.call(_waterLevel);
  }

  void _onFullWaterAlert() {
    onFullWater?.call(_waterLevel);
  }

  void toggleSystemMode() {
    if (_systemMode == SystemMode.automatic) {
      _systemMode = SystemMode.manual;
      _pumpStatus = PumpStatus.off;
    } else {
      _systemMode = SystemMode.automatic;
      _notifLowSent = false;
      _notifFullSent = false;
    }
    onPumpAction?.call('Mode diubah ke $systemModeLabel');
    notifyListeners();
  }

  void setPumpManual(bool turnOn) {
    if (_systemMode == SystemMode.manual) {
      _pumpStatus = turnOn ? PumpStatus.on : PumpStatus.off;
      onPumpAction?.call(
        'Pompa ${turnOn ? "dinyalakan" : "dimatikan"} secara manual',
      );
      notifyListeners();
    }
  }

  void simulateWaterLevel(double level, String label) {
    _waterLevel = level.clamp(0, 100);
    if (label == 'CRITICAL') _waterLevel = _settings.minLevel.toDouble();
    if (label == 'FULL') _waterLevel = _settings.maxLevel.toDouble();

    if (_waterLevel <= _settings.minLevel) {
      _notifFullSent = false;
    } else if (_waterLevel >= _settings.maxLevel) {
      _notifLowSent = false;
    } else {
      _notifLowSent = false;
      _notifFullSent = false;
    }

    onPumpAction?.call('Simulasi: Air $label (${_waterLevel.toInt()}%)');
    notifyListeners();
  }

  @override
  void dispose() {
    _simulationTimer?.cancel();
    super.dispose();
  }
}

