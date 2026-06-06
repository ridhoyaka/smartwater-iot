import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/providers/water_tank_provider.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/providers/log_provider.dart';
import '../widgets/tank_widget.dart';
import '../widgets/status_card.dart';
import '../widgets/stat_row.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundGray,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            _buildAppBar(context),
            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  _buildTankSection(context),
                  const SizedBox(height: 16),
                  _buildStatusCards(context),
                  const SizedBox(height: 16),
                  _buildChartCard(context),
                  const SizedBox(height: 16),
                  _buildStatsCard(context),
                  const SizedBox(height: 16),
                  _buildRecentLogs(context),
                  const SizedBox(height: 16),
                  _buildFooter(),
                  const SizedBox(height: 16),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return SliverAppBar(
      floating: true,
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      titleSpacing: 16,
      title: Consumer<AuthProvider>(
        builder: (_, auth, __) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Halo, ${auth.currentUser?.name.split(' ').first ?? 'Pengguna'} 👋',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppTheme.textPrimary,
              ),
            ),
          ],
        ),
      ),
      actions: [
        Container(
          margin: const EdgeInsets.only(right: 16, top: 8, bottom: 8),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: AppTheme.secondaryGreenLight,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: const BoxDecoration(
                  color: AppTheme.secondaryGreen,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 5),
              const Text(
                'Online',
                style: TextStyle(
                  fontSize: 11,
                  color: AppTheme.secondaryGreen,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
      bottom: const PreferredSize(
        preferredSize: Size.fromHeight(1),
        child: Divider(height: 1),
      ),
    );
  }

  Widget _buildTankSection(BuildContext context) {
    return Consumer<WaterTankProvider>(
      builder: (_, tank, __) => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppTheme.borderColor),
        ),
        child: Column(
          children: [
            Row(
              children: [
                const Text(
                  'Volume Air Saat Ini',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textMuted,
                    letterSpacing: 0.8,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryBlueLight,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.circle,
                        color: AppTheme.primaryBlue,
                        size: 6,
                      ),
                      const SizedBox(width: 4),
                      const Text(
                        'LIVE',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.primaryBlue,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Tank Widget
                TankWidget(
                  level: tank.waterLevel,
                  condition: tank.waterCondition,
                ),
                const SizedBox(width: 16),
                // Info column
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _infoChip(
                        label: 'Level Air',
                        value: '${tank.waterLevel.toInt()}%',
                        color: _conditionColor(tank.waterCondition),
                      ),
                      const SizedBox(height: 12),
                      _infoChip(
                        label: 'Kondisi',
                        value: tank.waterConditionLabel,
                        color: _conditionColor(tank.waterCondition),
                      ),
                      const SizedBox(height: 12),
                      _infoChip(
                        label: 'Mode',
                        value: tank.systemModeLabel,
                        color: AppTheme.primaryBlue,
                      ),
                      const SizedBox(height: 12),
                      _infoChip(
                        label: 'Pompa',
                        value: tank.pumpStatus == PumpStatus.on
                            ? 'MENYALA'
                            : 'MATI',
                        color: tank.pumpStatus == PumpStatus.on
                            ? AppTheme.secondaryGreen
                            : AppTheme.textMuted,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoChip({
    required String label,
    required String value,
    required Color color,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            color: AppTheme.textMuted,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 2),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatusCards(BuildContext context) {
    return Consumer<WaterTankProvider>(
      builder: (_, tank, __) => Row(
        children: [
          Expanded(
            child: StatusCard(
              title: 'Status Sensor',
              value: 'Normal',
              subtitle: 'Sensor ultrasonik aktif',
              icon: Icons.sensors_rounded,
              color: AppTheme.secondaryGreen,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: StatusCard(
              title: 'Koneksi IoT',
              value: 'Terhubung',
              subtitle: tank.wifiSignal,
              icon: Icons.wifi_rounded,
              color: AppTheme.primaryBlue,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChartCard(BuildContext context) {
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
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tren Volume Air',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    Text(
                      '6 pembacaan terakhir',
                      style: TextStyle(fontSize: 11, color: AppTheme.textMuted),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.secondaryGreenLight,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'REAL-TIME',
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.secondaryGreen,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Consumer<WaterTankProvider>(
            builder: (_, tank, __) => SizedBox(
              height: 160,
              child: LineChart(
                LineChartData(
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    horizontalInterval: 25,
                    getDrawingHorizontalLine: (_) =>
                        FlLine(color: AppTheme.borderColor, strokeWidth: 1),
                  ),
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        interval: 25,
                        reservedSize: 30,
                        getTitlesWidget: (v, _) => Text(
                          '${v.toInt()}%',
                          style: const TextStyle(
                            fontSize: 9,
                            color: AppTheme.textMuted,
                          ),
                        ),
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 22,
                        getTitlesWidget: (v, _) {
                          final i = v.toInt();
                          if (i < 0 || i >= tank.chartLabels.length)
                            return const SizedBox();
                          return Text(
                            tank.chartLabels[i],
                            style: const TextStyle(
                              fontSize: 9,
                              color: AppTheme.textMuted,
                            ),
                          );
                        },
                      ),
                    ),
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  minX: 0,
                  maxX: (tank.chartData.length - 1).toDouble(),
                  minY: 0,
                  maxY: 100,
                  lineBarsData: [
                    LineChartBarData(
                      spots: tank.chartData
                          .asMap()
                          .entries
                          .map((e) => FlSpot(e.key.toDouble(), e.value))
                          .toList(),
                      isCurved: true,
                      color: AppTheme.primaryBlue,
                      barWidth: 3,
                      isStrokeCapRound: true,
                      dotData: const FlDotData(show: true),
                      belowBarData: BarAreaData(
                        show: true,
                        color: AppTheme.primaryBlue.withValues(alpha: 0.07),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsCard(BuildContext context) {
    return Consumer<WaterTankProvider>(
      builder: (_, tank, __) => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppTheme.borderColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Statistik Penggunaan',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            StatRow(
              icon: Icons.water_drop_outlined,
              iconColor: AppTheme.primaryBlue,
              label: 'Estimasi Terpakai',
              value: '${tank.estimatedUsedLiters.toInt()} Liter',
            ),
            const Divider(height: 20),
            StatRow(
              icon: Icons.timer_outlined,
              iconColor: AppTheme.warningAmber,
              label: 'Durasi Pengisian Hari Ini',
              value: '${tank.fillingDurationMinutes} Menit',
            ),
            const Divider(height: 20),
            StatRow(
              icon: Icons.wifi_rounded,
              iconColor: AppTheme.secondaryGreen,
              label: 'Sinyal Wi-Fi Alat',
              value: tank.wifiSignal,
              valueColor: AppTheme.secondaryGreen,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentLogs(BuildContext context) {
    return Consumer<LogProvider>(
      builder: (_, logProvider, __) => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppTheme.borderColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Aktivitas Terakhir',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            ...logProvider.recentLogs.map(
              (log) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: _logTypeColor(log.type),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        log.message,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                    ),
                    Text(
                      log.formattedTime,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppTheme.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFooter() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      decoration: BoxDecoration(
        color: AppTheme.primaryBlueLight,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.primaryBlue.withValues(alpha: 0.15)),
      ),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              color: AppTheme.secondaryGreen,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          const Expanded(
            child: Text(
              'Sistem Monitoring IoT Aktif & Terhubung',
              style: TextStyle(
                fontSize: 11,
                color: AppTheme.primaryBlue,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const Text(
            '© 2026 SWT',
            style: TextStyle(fontSize: 10, color: AppTheme.textMuted),
          ),
        ],
      ),
    );
  }

  Color _conditionColor(WaterCondition condition) {
    switch (condition) {
      case WaterCondition.critical:
        return AppTheme.dangerRed;
      case WaterCondition.low:
        return AppTheme.warningAmber;
      case WaterCondition.normal:
        return AppTheme.secondaryGreen;
      case WaterCondition.full:
        return AppTheme.primaryBlue;
    }
  }

  Color _logTypeColor(String type) {
    switch (type) {
      case 'warning':
        return AppTheme.warningAmber;
      case 'danger':
        return AppTheme.dangerRed;
      case 'success':
        return AppTheme.secondaryGreen;
      default:
        return AppTheme.primaryBlue;
    }
  }
}

