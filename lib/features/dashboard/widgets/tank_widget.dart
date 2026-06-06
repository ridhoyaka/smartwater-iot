import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/providers/water_tank_provider.dart';

class TankWidget extends StatelessWidget {
  final double level;
  final WaterCondition condition;

  const TankWidget({super.key, required this.level, required this.condition});

  Color get _waterColor {
    switch (condition) {
      case WaterCondition.critical:
        return AppTheme.dangerRed;
      case WaterCondition.low:
        return AppTheme.warningAmber;
      case WaterCondition.normal:
        return AppTheme.primaryBlue;
      case WaterCondition.full:
        return AppTheme.secondaryGreen;
    }
  }

  Color get _waterColorLight {
    switch (condition) {
      case WaterCondition.critical:
        return const Color(0xFFFC8181);
      case WaterCondition.low:
        return const Color(0xFFFCD34D);
      case WaterCondition.normal:
        return const Color(0xFF60A5FA);
      case WaterCondition.full:
        return const Color(0xFF34D399);
    }
  }

  String get _conditionLabel {
    switch (condition) {
      case WaterCondition.critical:
        return 'KRITIS';
      case WaterCondition.low:
        return 'MENIPIS';
      case WaterCondition.normal:
        return 'CUKUP';
      case WaterCondition.full:
        return 'PENUH';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Tank body
        Container(
          width: 90,
          height: 130,
          decoration: BoxDecoration(
            color: AppTheme.backgroundGray,
            borderRadius: const BorderRadius.only(
              bottomLeft: Radius.circular(16),
              bottomRight: Radius.circular(16),
            ),
            border: Border.all(
              color: AppTheme.textPrimary.withValues(alpha: 0.6),
              width: 3,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            alignment: Alignment.bottomCenter,
            children: [
              // Water fill
              AnimatedContainer(
                duration: const Duration(milliseconds: 800),
                curve: Curves.easeInOut,
                width: double.infinity,
                height: 130 * (level / 100),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [_waterColor, _waterColorLight],
                  ),
                ),
              ),
              // Water surface wave effect
              if (level > 2)
                Positioned(
                  bottom: 130 * (level / 100) - 6,
                  left: 0,
                  right: 0,
                  child: Container(
                    height: 8,
                    decoration: BoxDecoration(
                      color: _waterColorLight.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              // Percentage text
              Center(
                child: Text(
                  '${level.toInt()}%',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: level > 50 ? Colors.white : AppTheme.textPrimary,
                    shadows: [
                      Shadow(
                        color: Colors.black.withValues(alpha: 0.2),
                        blurRadius: 4,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        // Condition badge
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(
            color: _waterColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: _waterColor.withValues(alpha: 0.3)),
          ),
          child: Text(
            _conditionLabel,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              color: _waterColor,
              letterSpacing: 0.8,
            ),
          ),
        ),
      ],
    );
  }
}

