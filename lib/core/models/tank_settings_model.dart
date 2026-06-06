class TankSettingsModel {
  final int minLevel;
  final int maxLevel;
  final int tankCapacityLiter;

  const TankSettingsModel({
    this.minLevel = 15,
    this.maxLevel = 85,
    this.tankCapacityLiter = 1000,
  });

  Map<String, dynamic> toJson() => {
    'minLevel': minLevel,
    'maxLevel': maxLevel,
    'tankCapacityLiter': tankCapacityLiter,
  };

  factory TankSettingsModel.fromJson(Map<String, dynamic> json) =>
      TankSettingsModel(
        minLevel: json['minLevel'] ?? 15,
        maxLevel: json['maxLevel'] ?? 85,
        tankCapacityLiter: json['tankCapacityLiter'] ?? 1000,
      );

  TankSettingsModel copyWith({
    int? minLevel,
    int? maxLevel,
    int? tankCapacityLiter,
  }) => TankSettingsModel(
    minLevel: minLevel ?? this.minLevel,
    maxLevel: maxLevel ?? this.maxLevel,
    tankCapacityLiter: tankCapacityLiter ?? this.tankCapacityLiter,
  );
}

