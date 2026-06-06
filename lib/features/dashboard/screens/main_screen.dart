import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/providers/water_tank_provider.dart';
import '../../../core/providers/notification_provider.dart';
import '../../../core/providers/log_provider.dart';
import 'dashboard_screen.dart';
import '../../control/screens/control_screen.dart';
import '../../history/screens/history_screen.dart';
import '../../notifications/screens/notification_screen.dart';
import '../../settings/screens/settings_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [
    DashboardScreen(),
    ControlScreen(),
    HistoryScreen(),
    NotificationScreen(),
    SettingsScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _setupCallbacks();
  }

  void _setupCallbacks() {
    final tank = context.read<WaterTankProvider>();
    final notif = context.read<NotificationProvider>();
    final log = context.read<LogProvider>();

    tank.onLowWater = (level) {
      notif.addNotification(
        type: 'warning',
        title: 'Peringatan Air Hampir Habis',
        message:
            '⚠️ Air menyentuh batas bawah ${level.toInt()}%. Pompa dinyalakan otomatis.',
      );
      log.addLog(
        'Otomatis: Air kritis (${level.toInt()}%), pompa dinyalakan',
        type: 'warning',
      );
    };

    tank.onFullWater = (level) {
      notif.addNotification(
        type: 'success',
        title: 'Tandon Penuh',
        message:
            '✅ Air mencapai batas atas ${level.toInt()}%. Pompa dimatikan otomatis.',
      );
      log.addLog(
        'Otomatis: Air penuh (${level.toInt()}%), pompa dimatikan',
        type: 'success',
      );
    };

    tank.onPumpAction = (action) {
      log.addLog(action, type: 'info');
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildBottomNav() {
    return Consumer<NotificationProvider>(
      builder: (_, notif, __) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(top: BorderSide(color: AppTheme.borderColor)),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _navItem(0, Icons.dashboard_rounded, 'Dashboard'),
                  _navItem(1, Icons.power_settings_new_rounded, 'Kontrol'),
                  _navItem(2, Icons.history_rounded, 'Riwayat'),
                  _navItemWithBadge(
                    3,
                    Icons.notifications_rounded,
                    'Notifikasi',
                    notif.unreadCount,
                  ),
                  _navItem(4, Icons.settings_rounded, 'Pengaturan'),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _navItem(int index, IconData icon, String label) {
    final isActive = _currentIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _currentIndex = index),
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: isActive
            ? BoxDecoration(
                color: AppTheme.primaryBlueLight,
                borderRadius: BorderRadius.circular(12),
              )
            : null,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isActive ? AppTheme.primaryBlue : AppTheme.textMuted,
              size: 22,
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                color: isActive ? AppTheme.primaryBlue : AppTheme.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _navItemWithBadge(
    int index,
    IconData icon,
    String label,
    int badgeCount,
  ) {
    final isActive = _currentIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _currentIndex = index),
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: isActive
            ? BoxDecoration(
                color: AppTheme.primaryBlueLight,
                borderRadius: BorderRadius.circular(12),
              )
            : null,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(
                  icon,
                  color: isActive ? AppTheme.primaryBlue : AppTheme.textMuted,
                  size: 22,
                ),
                if (badgeCount > 0)
                  Positioned(
                    top: -4,
                    right: -6,
                    child: Container(
                      padding: const EdgeInsets.all(3),
                      constraints: const BoxConstraints(
                        minWidth: 16,
                        minHeight: 16,
                      ),
                      decoration: const BoxDecoration(
                        color: AppTheme.dangerRed,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        badgeCount > 9 ? '9+' : '$badgeCount',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                color: isActive ? AppTheme.primaryBlue : AppTheme.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

