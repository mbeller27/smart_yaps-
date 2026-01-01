import 'dart:ui';
import 'package:flutter/material.dart';
import '../../core/app_strings.dart';
import '../pages/history_page.dart';
import '../pages/settings_page.dart';
import '../pages/statistics_page.dart';
import '../pages/notifications_page.dart';
import '../pages/support_page.dart';
import '../themes/app_theme.dart';
import 'dart:async';
import '../../data/services/api_service.dart';
import '../../data/services/notification_service.dart';

class GlassSidebarDrawer extends StatefulWidget {
  final String userName;
  final String userEmail;
  final VoidCallback? onSettingsReturn; // Callback when returning from Settings

  const GlassSidebarDrawer({
    super.key,
    required this.userName,
    required this.userEmail,
    this.onSettingsReturn, // Callback when returning from Settings
  });

  @override
  State<GlassSidebarDrawer> createState() => _GlassSidebarDrawerState();
}

class _GlassSidebarDrawerState extends State<GlassSidebarDrawer> {
  int _selectedIndex = 0;
  int? _hoveredIndex; // NEW: Track which menu item is hovered

  // Badge states
  int? _historyCount;
  StreamSubscription? _notifSubscription;

  @override
  void initState() {
    super.initState();
    _loadHistoryCount();

    // Listen for new items
    _notifSubscription = NotificationService().notificationStream.listen((_) {
      _loadHistoryCount(); // Reload count on new notification
    });
  }

  @override
  void dispose() {
    _notifSubscription?.cancel();
    super.dispose();
  }

  Future<void> _loadHistoryCount() async {
    try {
      // Use unread notification count properly
      final count = await ApiService().getUnreadNotificationCount();
      if (mounted) {
        setState(() {
          _historyCount = count;
        });
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    const primaryColor = AppTheme.primary;

    final textColor = isDark ? Colors.white : Colors.black87;
    final subtitleColor = isDark ? Colors.white70 : Colors.grey.shade600;

    final drawerBg = isDark ? AppTheme.backgroundDark : Colors.white;

    return Container(
      width: 300,
      decoration: BoxDecoration(
        color: drawerBg,
        borderRadius: const BorderRadius.only(
          topRight: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
        boxShadow: AppTheme.secondaryShadow,
        border: Border.all(
          color: isDark ? Colors.white10 : Colors.grey.shade200,
          width: 1,
        ),
      ),
      child: SafeArea(
        child: Column(
          children: [
            // Header with Logo
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  // Logo
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          primaryColor,
                          primaryColor.withValues(alpha: 0.7),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: primaryColor.withValues(alpha: 0.4),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.mic_rounded,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Text(
                    'SmartYaps',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: textColor,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const Spacer(),
                  // Collapse button
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: primaryColor,
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      padding: EdgeInsets.zero,
                      icon: const Icon(
                        Icons.chevron_left,
                        color: Colors.white,
                        size: 20,
                      ),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Menu Section
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  AppStrings.get('menu_title'),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: subtitleColor,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),

            // Menu Items - MODE 1 & MODE 2 REMOVED (Access via Dashboard only)
            _buildMenuItem(
              0,
              Icons.home_rounded,
              AppStrings.get('home_menu'),
              null,
              textColor,
              primaryColor,
              isDark,
            ),

            // MODE 1 & MODE 2 - Access from Dashboard cards only
            _buildMenuItem(
              1,
              Icons.history_rounded,
              AppStrings.get('history_menu'),
              _historyCount != null && _historyCount! > 0
                  ? _historyCount?.toString()
                  : null,
              textColor,
              primaryColor,
              isDark,
            ),
            _buildMenuItem(
              2,
              Icons.bar_chart_rounded,
              AppStrings.get('stats_menu'),
              null,
              textColor,
              primaryColor,
              isDark,
            ),

            // NOTIFICATION MENU REMOVED - Only available in Dashboard

            // Animated Gradient Divider
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Container(
                height: 1.5,
                margin: const EdgeInsets.symmetric(horizontal: 20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.transparent,
                      primaryColor.withValues(alpha: isDark ? 0.3 : 0.2),
                      primaryColor.withValues(alpha: isDark ? 0.5 : 0.3),
                      primaryColor.withValues(alpha: isDark ? 0.3 : 0.2),
                      Colors.transparent,
                    ],
                    stops: const [0.0, 0.2, 0.5, 0.8, 1.0],
                  ),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Today's Progress widget REMOVED - Use Settings > Daily Goal instead

            // Animated Gradient Divider
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Container(
                height: 1.5,
                margin: const EdgeInsets.symmetric(horizontal: 20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.transparent,
                      primaryColor.withValues(alpha: isDark ? 0.3 : 0.2),
                      primaryColor.withValues(alpha: isDark ? 0.5 : 0.3),
                      primaryColor.withValues(alpha: isDark ? 0.3 : 0.2),
                      Colors.transparent,
                    ],
                    stops: const [0.0, 0.2, 0.5, 0.8, 1.0],
                  ),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),

            // Settings Section
            _buildMenuItem(
              3,
              Icons.settings_rounded,
              AppStrings.get('settings_menu'),
              null,
              textColor,
              primaryColor,
              isDark,
            ),
            _buildMenuItem(
              4,
              Icons.help_outline_rounded,
              AppStrings.get('help_menu'),
              null,
              textColor,
              primaryColor,
              isDark,
            ),

            const Spacer(),

            // User Profile & Logout REMOVED
          ],
        ),
      ),
    );
  }

  Widget _buildMenuItem(
    int index,
    IconData icon,
    String title,
    String? badge,
    Color textColor,
    Color primaryColor,
    bool isDark,
  ) {
    final isSelected = _selectedIndex == index;
    final isHovered = _hoveredIndex == index;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      child: MouseRegion(
        onEnter: (_) => setState(() => _hoveredIndex = index),
        onExit: (_) => setState(() => _hoveredIndex = null),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () {
              setState(() => _selectedIndex = index);
              _handleNavigation(index);
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOutCubic,
              height: 50,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: isSelected
                    ? (isDark ? AppTheme.deepTeal : AppTheme.softAmber)
                    : (isHovered
                          ? (isDark ? Colors.white10 : Colors.grey.shade100)
                          : Colors.transparent),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isSelected
                      ? (isDark ? Colors.white24 : AppTheme.softAmber)
                      : Colors.transparent,
                ),
                boxShadow: isSelected ? AppTheme.softShadow : null,
              ),
              child: Row(
                children: [
                  // Animated Active Indicator Bar
                  Icon(
                    icon,
                    color: isSelected
                        ? Colors.white
                        : (isDark ? Colors.white70 : Colors.grey.shade600),
                    size: 20,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      title,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: isSelected
                            ? FontWeight.w600
                            : FontWeight.w500,
                        color: isSelected
                            ? Colors.white
                            : (isDark ? Colors.white70 : textColor),
                      ),
                    ),
                  ),

                  if (badge != null)
                    AnimatedScale(
                      scale: isHovered ? 1.1 : 1.0,
                      duration: const Duration(milliseconds: 200),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Colors.redAccent, Colors.red.shade700],
                          ),
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.redAccent.withValues(alpha: 0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Text(
                          badge,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ... (imports)

  void _handleNavigation(int index) {
    Navigator.pop(context); // Close drawer first

    // Helper function for smooth page transition
    Route createRoute(Widget page) {
      return PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => page,
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          const begin = Offset(1.0, 0.0);
          const end = Offset.zero;
          const curve = Curves.easeOutCubic;

          var tween = Tween(
            begin: begin,
            end: end,
          ).chain(CurveTween(curve: curve));

          return SlideTransition(
            position: animation.drive(tween),
            child: child,
          );
        },
        transitionDuration: const Duration(milliseconds: 400),
      );
    }

    switch (index) {
      case 0: // Home - already there
        break;
      case 1: // History (was 3)
        Navigator.push(context, createRoute(const HistoryPage()));
        break;
      case 2: // Statistics (was 4)
        Navigator.push(context, createRoute(const StatisticsPage()));
        break;
      case 3: // Settings
        Navigator.pop(context); // Close drawer
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => SettingsPage(
              isDarkMode: Theme.of(context).brightness == Brightness.dark,
            ),
          ),
        ).then((_) {
          // Trigger theme reload in HomePage
          widget.onSettingsReturn?.call();
        });
        break;
      case 4: // Support (was 7)
        Navigator.push(context, createRoute(const SupportPage()));
        break;
      // MODE 1 & MODE 2 REMOVED - Access via Dashboard only
      case 5: // Notifications (kept for future, hidden from sidebar)
        Navigator.push(context, createRoute(const NotificationsPage()));
        break;
    }
  }
}
