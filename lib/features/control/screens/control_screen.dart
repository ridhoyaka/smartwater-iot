import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/providers/water_tank_provider.dart';

class ControlScreen extends StatelessWidget {
  const ControlScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundGray,
      appBar: AppBar(
        title: const Text('Kontrol Pompa'),
        automaticallyImplyLeading: false,
      ),
      body: Consumer<WaterTankProvider>(
        builder: (_, tank, __) => SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // Pump status card
              _buildPumpStatusCard(context, tank),
              const SizedBox(height: 16),
              // Mode toggle card
              _buildModeCard(context, tank),
              const SizedBox(height: 16),
              // Manual control (only visible in manual mode)
              AnimatedOpacity(
                opacity: tank.systemMode == SystemMode.manual ? 1.0 : 0.4,
                duration: const Duration(milliseconds: 300),
                child: IgnorePointer(
                  ignoring: tank.systemMode == SystemMode.automatic,
                  child: _buildManualControlCard(context, tank),
                ),
              ),
              const SizedBox(height: 16),
              // Simulation card
              _buildSimulationCard(context, tank),
              const SizedBox(height: 16),
              // Info card
              _buildInfoCard(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPumpStatusCard(BuildContext context, WaterTankProvider tank) {
    final isOn = tank.pumpStatus == PumpStatus.on;
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.borderColor),
      ),
      child: Column(
        children: [
          // Pump icon
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: isOn
                  ? AppTheme.secondaryGreenLight
                  : AppTheme.dangerRedLight,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.water_rounded,
              size: 48,
              color: isOn ? AppTheme.secondaryGreen : AppTheme.dangerRed,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Pompa Air',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppTheme.textMuted,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            tank.pumpStatusLabel,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              color: isOn ? AppTheme.secondaryGreen : AppTheme.dangerRed,
            ),
          ),
          const SizedBox(height: 8),
          // Level indicator
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: AppTheme.primaryBlueLight,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              'Volume Air: ${tank.waterLevel.toInt()}% — ${tank.waterConditionLabel}',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppTheme.primaryBlue,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModeCard(BuildContext context, WaterTankProvider tank) {
    final isAuto = tank.systemMode == SystemMode.automatic;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.borderColor),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Mode Sistem',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  isAuto
                      ? 'Sistem berjalan otomatis berdasarkan sensor'
                      : 'Kontrol pompa secara manual',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppTheme.textMuted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: () => tank.toggleSystemMode(),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: isAuto ? AppTheme.primaryBlue : AppTheme.warningAmber,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                isAuto ? 'Set Manual' : 'Set Otomatis',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildManualControlCard(BuildContext context, WaterTankProvider tank) {
    final isOn = tank.pumpStatus == PumpStatus.on;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.tune_rounded,
                color: AppTheme.primaryBlue,
                size: 18,
              ),
              const SizedBox(width: 8),
              const Text(
                'Kendali Manual Pompa',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.textPrimary,
                ),
              ),
              if (tank.systemMode == SystemMode.automatic)
                Container(
                  margin: const EdgeInsets.only(left: 8),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.backgroundGray,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text(
                    'KUNCI',
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.textMuted,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'Aktifkan mode Manual terlebih dahulu untuk mengontrol pompa.',
            style: TextStyle(fontSize: 11, color: AppTheme.textMuted),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: isOn ? () => tank.setPumpManual(false) : null,
                  icon: const Icon(Icons.power_off_rounded, size: 16),
                  label: const Text('Matikan'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.dangerRed,
                    side: const BorderSide(color: AppTheme.dangerRed),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: !isOn ? () => tank.setPumpManual(true) : null,
                  icon: const Icon(Icons.power_rounded, size: 16),
                  label: const Text('Nyalakan'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.secondaryGreen,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSimulationCard(BuildContext context, WaterTankProvider tank) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.science_outlined,
                color: AppTheme.warningAmber,
                size: 18,
              ),
              const SizedBox(width: 8),
              const Text(
                'Simulator Kondisi Air',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          const Text(
            'Simulasikan kondisi level air untuk menguji sistem otomatis.',
            style: TextStyle(fontSize: 11, color: AppTheme.textMuted),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _simButton(
                  label: 'Habis\n(${tank.settings.minLevel}%)',
                  color: AppTheme.dangerRed,
                  bgColor: AppTheme.dangerRedLight,
                  onTap: () => tank.simulateWaterLevel(
                    tank.settings.minLevel.toDouble(),
                    'CRITICAL',
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _simButton(
                  label: 'Tengah\n(50%)',
                  color: AppTheme.warningAmber,
                  bgColor: AppTheme.warningAmberLight,
                  onTap: () => tank.simulateWaterLevel(50, 'NORMAL'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _simButton(
                  label: 'Penuh\n(${tank.settings.maxLevel}%)',
                  color: AppTheme.secondaryGreen,
                  bgColor: AppTheme.secondaryGreenLight,
                  onTap: () => tank.simulateWaterLevel(
                    tank.settings.maxLevel.toDouble(),
                    'FULL',
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _simButton({
    required String label,
    required Color color,
    required Color bgColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
      ),
    );
  }

  Widget _buildInfoCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.primaryBlueLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.primaryBlue.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.info_outline_rounded,
            color: AppTheme.primaryBlue,
            size: 18,
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'Mode Otomatis: Pompa menyala saat air ≤ batas bawah, dan mati saat ≥ batas atas. Atur batas di menu Pengaturan.',
              style: TextStyle(
                fontSize: 11,
                color: AppTheme.primaryBlue,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

