import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import '../../data/services/api_service.dart';
import 'package:shimmer/shimmer.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../../core/app_strings.dart';

import 'mode_1_page.dart';
import 'mode_2_page.dart';
import 'history_page.dart';
import 'notifications_page.dart';
import '../widgets/glass_sidebar_drawer.dart';
import '../widgets/premium_buttons.dart';
import '../themes/app_theme.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.title});

  final String title;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with TickerProviderStateMixin {
  final ApiService _apiService = ApiService();

  // Stats State
  bool _isLoading = true;
  String? _errorMessage;

  // Per-mode detailed stats
  int _mode1Count = 0;
  int _mode2Count = 0;
  double _mode1AvgScore = 0.0;
  double _mode2AvgScore = 0.0;
  double? _mode1LastScore;
  double? _mode2LastScore;
  int _unreadNotificationCount = 0;

  // Carousel State
  final PageController _carouselController = PageController();
  int _currentCarouselPage = 0;

  // Scaffold key for drawer
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  // User profile state
  String _userName = 'Speaker';
  String _userEmail = 'user@smartyaps.com';

  // Animation Controllers
  late AnimationController _auroraController;
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();

    _auroraController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat();

    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOut,
    );

    _loadUserProfile();
    _loadDashboardData();
  }

  Future<void> _loadUserProfile() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final username = prefs.getString('user_name');
      final email = prefs.getString('user_email');

      if (mounted) {
        setState(() {
          if (username != null && username.isNotEmpty) {
            _userName = username;
          }
          if (email != null && email.isNotEmpty) {
            _userEmail = email;
          }
        });
      }
    } catch (e) {
      debugPrint('Error loading user profile: $e');
    }
  }

  String _getTimeBasedGreeting() {
    final hour = DateTime.now().hour;

    if (hour >= 5 && hour < 11) {
      return AppStrings.get('good_morning');
    } else if (hour >= 11 && hour < 15) {
      return AppStrings.get('good_day');
    } else if (hour >= 15 && hour < 18) {
      return AppStrings.get('good_afternoon');
    } else {
      return AppStrings.get('good_night');
    }
  }

  Future<void> _loadDashboardData() async {
    // TEMP DEBUG: Clear cache on every load to ensure fresh data
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('dashboard_stats_cache');

    try {
      setState(() => _isLoading = true);

      final stats = await _apiService.getDashboardStats();
      final notifCount = await _apiService.getUnreadNotificationCount();

      if (mounted) {
        setState(() {
          _applyStatsData(stats);
          _unreadNotificationCount = notifCount;
          _isLoading = false;
        });
        _fadeController
            .forward(); // Start fade-in animation after data is loaded
      }

      // Save for next time
      await _saveCachedStats(stats);
    } catch (e) {
      debugPrint('Dashboard load error: $e');
      if (mounted) {
        setState(() {
          _errorMessage = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  void _applyStatsData(Map<String, dynamic> stats) {
    _mode1Count = stats['mode1_count'] ?? 0;
    _mode2Count = stats['mode2_count'] ?? 0;
    _mode1AvgScore = (stats['mode1_avg_score'] as num?)?.toDouble() ?? 0.0;
    _mode2AvgScore = (stats['mode2_avg_score'] as num?)?.toDouble() ?? 0.0;
    _mode1LastScore = (stats['mode1_last_score'] as num?)?.toDouble();
    _mode2LastScore = (stats['mode2_last_score'] as num?)?.toDouble();
  }

  Future<void> _saveCachedStats(Map<String, dynamic> stats) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final toCache = {
        'timestamp': DateTime.now().toIso8601String(),
        'data': stats,
      };
      await prefs.setString('dashboard_stats_cache', jsonEncode(toCache));
    } catch (e) {
      debugPrint("Cache save error: $e");
    }
  }

  /// Force refresh dashboard by clearing cache
  Future<void> refreshDashboard() async {
    try {
      // Clear cache first
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('dashboard_stats_cache');

      // Reload with fresh data
      if (mounted) {
        setState(() => _isLoading = true);
      }
      await _loadDashboardData();
    } catch (e) {
      debugPrint("Refresh error: $e");
    }
  }

  @override
  void dispose() {
    _auroraController.dispose();
    _fadeController.dispose();
    _carouselController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Determine theme from system
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      key: _scaffoldKey,
      drawer: GlassSidebarDrawer(
        userName: _userName,
        userEmail: _userEmail,
        onSettingsReturn: refreshDashboard,
      ),
      body: Stack(
        children: [
          // Aurora Background
          _buildAuroraBackground(isDarkMode),

          // Main Content
          _isLoading
              ? _buildLoadingShimmer(isDarkMode)
              : _errorMessage != null
              ? _buildErrorState(isDarkMode)
              : FadeTransition(
                  opacity: _fadeAnimation,
                  child: _buildMainContent(isDarkMode),
                ),
        ],
      ),
    );
  }

  Widget _buildAuroraBackground(bool isDarkMode) {
    // Light Mode: Clean Off-White Background (No Aurora)
    if (!isDarkMode) {
      return Container(color: AppTheme.neutralWhite);
    }

    // Dark Mode: Navy Aurora
    return AnimatedBuilder(
      animation: _auroraController,
      builder: (context, child) {
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment(
                math.cos(_auroraController.value * 2 * math.pi),
                math.sin(_auroraController.value * 2 * math.pi),
              ),
              end: Alignment(
                math.cos((_auroraController.value + 0.5) * 2 * math.pi),
                math.sin((_auroraController.value + 0.5) * 2 * math.pi),
              ),
              colors: [
                AppTheme.deepTeal,
                AppTheme.backgroundDarkAlt,
                Color(0xFF0F172A), // Slate 900
                AppTheme.deepTeal,
              ],
            ),
          ),
          child: Stack(
            children: [
              // Subtle Glow 1
              Positioned(
                top: -50 + math.sin(_auroraController.value * 2 * math.pi) * 30,
                right: -100,
                child: Container(
                  width: 350,
                  height: 350,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        AppTheme.softAmber.withValues(alpha: 0.15),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
              // Subtle Glow 2
              Positioned(
                bottom:
                    -100 + math.cos(_auroraController.value * 2 * math.pi) * 20,
                left: -50,
                child: Container(
                  width: 400,
                  height: 400,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        AppTheme.deepTeal.withValues(alpha: 0.2),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildLoadingShimmer(bool isDarkMode) {
    final baseColor = isDarkMode ? Colors.grey.shade800 : Colors.grey.shade300;
    final highlightColor = isDarkMode
        ? Colors.grey.shade700
        : Colors.grey.shade100;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Shimmer.fromColors(
          baseColor: baseColor,
          highlightColor: highlightColor,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              Container(
                width: 200,
                height: 32,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              const SizedBox(height: 12),
              Container(
                width: 150,
                height: 24,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              const SizedBox(height: 32),
              Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 120,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Container(
                      height: 120,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Container(
                height: 140,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                ),
              ),
              const SizedBox(height: 24),
              Container(
                height: 160,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildErrorState(bool isDarkMode) {
    return SafeArea(
      child: Center(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(32),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: Container(
              margin: const EdgeInsets.all(32),
              padding: const EdgeInsets.all(40),
              decoration: BoxDecoration(
                color: (isDarkMode ? Colors.white : Colors.black).withValues(
                  alpha: 0.1,
                ),
                borderRadius: BorderRadius.circular(32),
                border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.cloud_off_outlined,
                    size: 80,
                    color: isDarkMode ? Colors.white54 : Colors.grey.shade400,
                  ),
                  const SizedBox(height: 24),
                  Text(
                    AppStrings.get('connection_error'),
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: isDarkMode ? Colors.white : Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    AppStrings.get('failed_load_dashboard'),
                    style: TextStyle(
                      color: isDarkMode ? Colors.white60 : Colors.grey.shade600,
                    ),
                  ),
                  const SizedBox(height: 32),
                  ElevatedButton.icon(
                    onPressed: () {
                      setState(() {
                        _isLoading = true;
                        _errorMessage = null;
                      });
                      _loadDashboardData();
                    },
                    icon: const Icon(Icons.refresh),
                    label: Text(AppStrings.get('try_again')),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 32,
                        vertical: 16,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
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

  Widget _buildMainContent(bool isDarkMode) {
    final textColor = isDarkMode ? Colors.white : Colors.black87;
    final subtitleColor = isDarkMode ? Colors.white70 : Colors.grey.shade600;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Bar
            _buildTopBar(textColor, isDarkMode),
            const SizedBox(height: 32),

            // Greeting
            _buildGreeting(textColor, subtitleColor),
            const SizedBox(height: 32),

            // Stats Cards
            _buildStatsRow(isDarkMode),
            const SizedBox(height: 24),

            // Carousel Section
            _buildCarouselSection(isDarkMode),
            const SizedBox(height: 28),

            // Training Modes
            _buildSectionHeader(
              AppStrings.get('training_modes'),
              AppStrings.get('modes_count'),
              textColor,
            ),
            const SizedBox(height: 16),
            _buildModeCard(
              icon: Icons.mic_rounded,
              title: AppStrings.get('voice_training'),
              subtitle: AppStrings.get('voice_desc'),
              gradient: AppTheme.primaryGradient.colors,
              sessionCount: _mode1Count,
              lastScore: _mode1LastScore,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const Mode1Page()),
              ).then((_) => refreshDashboard()), // Force refresh after Mode 1
              isDarkMode: isDarkMode,
            ),
            const SizedBox(height: 16),
            _buildModeCard(
              icon: Icons.videocam_rounded,
              title: AppStrings.get('visual_analysis'),
              subtitle: AppStrings.get('visual_desc'),
              gradient: const [AppTheme.secondary, AppTheme.secondaryDark],
              sessionCount: _mode2Count,
              lastScore: _mode2LastScore,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const Mode2Page()),
              ).then((_) => refreshDashboard()), // Force refresh after Mode 2
              isDarkMode: isDarkMode,
            ),
            const SizedBox(height: 28),

            // Recent History Section
            _buildSectionHeader(
              AppStrings.get('recent_history'),
              null,
              textColor,
            ),
            const SizedBox(height: 16),
            _buildRecentSessionCard(isDarkMode),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar(Color textColor, bool isDarkMode) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        GlassIconButton(
          icon: Icons.menu_rounded,
          size: 54,
          onPressed: () => _scaffoldKey.currentState?.openDrawer(),
          isDarkMode: isDarkMode,
          transparent: true,
        ),
        Row(
          children: [
            GlassIconButton(
              icon: Icons.notifications_none_rounded,
              size: 54,
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const NotificationsPage()),
              ),
              isDarkMode: isDarkMode,
              badge: _unreadNotificationCount > 0
                  ? _unreadNotificationCount.toString()
                  : null,
              transparent: true,
            ),
            const SizedBox(width: 12),
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: AppTheme.primaryGradient,
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primary.withValues(alpha: 0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Center(
                child: Text(
                  'S',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildGreeting(Color textColor, Color subtitleColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "${_getTimeBasedGreeting()}, $_userName! 👋",
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: textColor,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          AppStrings.get('lets_practice'),
          style: TextStyle(fontSize: 16, color: subtitleColor),
        ),
      ],
    );
  }

  Widget _buildStatsRow(bool isDarkMode) {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            icon: Icons.mic_rounded,
            value: _mode1Count > 0 ? _mode1AvgScore.toStringAsFixed(0) : "-",
            label: AppStrings.get('avg_voice'),
            color: AppTheme.primary,
            isDarkMode: isDarkMode,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildStatCard(
            icon: Icons.videocam_rounded,
            value: _mode2Count > 0 ? _mode2AvgScore.toStringAsFixed(0) : "-",
            label: AppStrings.get('avg_visual'),
            color: AppTheme.secondary,
            isDarkMode: isDarkMode,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String value,
    required String label,
    required Color color,
    required bool isDarkMode,
  }) {
    // Light Mode: Clean Flat Card
    if (!isDarkMode) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.grey.shade100),
          boxShadow: AppTheme.softShadow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: color, // Solid color
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: Colors.white,
                size: 24,
              ), // White icon for contrast
            ),
            const SizedBox(height: 16),
            Text(
              value,
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: AppTheme.deepTeal,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(fontSize: 14, color: AppTheme.textSecondary),
            ),
          ],
        ),
      );
    }

    // Dark Mode: Glass Navy Card
    // Dark Mode: Solid Navy Card (No Glass)
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.backgroundDarkAlt, // Solid
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white10), // Minimal solid border
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color, // Solid
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: Colors.white, size: 24),
          ),
          const SizedBox(height: 16),
          Text(
            value,
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(fontSize: 14, color: Colors.white70),
          ),
        ],
      ),
    );
  }

  Widget _buildCarouselSection(bool isDarkMode) {
    final tips = [
      {
        'icon': Icons.lightbulb_outline,
        'title': AppStrings.get('tip_title'),
        'text': AppStrings.get('tip_content_1'),
      },
      {
        'icon': Icons.trending_up,
        'title': AppStrings.get('progress_title'),
        'text': AppStrings.get('tip_content_2'),
      },
      {
        'icon': Icons.star_outline,
        'title': AppStrings.get('motivation_title'),
        'text': AppStrings.get('tip_content_3'),
      },
      {
        'icon': Icons.mic,
        'title': AppStrings.get('tip_title'),
        'text': AppStrings.get('tip_content_4'),
      },
    ];

    return Column(
      children: [
        SizedBox(
          height: 120,
          child: PageView.builder(
            controller: _carouselController,
            onPageChanged: (index) =>
                setState(() => _currentCarouselPage = index),
            itemCount: tips.length,
            itemBuilder: (context, index) {
              final tip = tips[index];

              if (!isDarkMode) {
                // Light Mode Card
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: AppTheme.softShadow,
                    border: Border.all(color: Colors.grey.shade100),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: AppTheme.softAmber.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(
                          tip['icon'] as IconData,
                          color: AppTheme.softAmber,
                          size: 26,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              tip['title'] as String,
                              style: const TextStyle(
                                color: AppTheme.deepTeal,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              tip['text'] as String,
                              style: const TextStyle(
                                color: AppTheme.textSecondary,
                                fontSize: 12,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }

              // Dark Mode Card
              // Dark Mode Card
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 4),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppTheme.backgroundDarkAlt, // Solid
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white10),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color:
                            AppTheme.deepTeal, // Dark background for white icon
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        tip['icon'] as IconData,
                        color: Colors.white, // White Icon
                        size: 26,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            tip['title'] as String,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            tip['text'] as String,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),

        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(tips.length, (index) {
            return AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: _currentCarouselPage == index ? 24 : 8,
              height: 8,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                color: _currentCarouselPage == index
                    ? AppTheme.primary
                    : (isDarkMode ? Colors.white24 : Colors.grey.shade300),
                borderRadius: BorderRadius.circular(4),
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildSectionHeader(String title, String? badge, Color textColor) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: textColor,
          ),
        ),
        if (badge != null)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppTheme.primary.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              badge,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: AppTheme.primary,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildModeCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required List<Color> gradient,
    required int sessionCount,
    double? lastScore,
    required VoidCallback onTap,
    required bool isDarkMode,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  gradient[0].withValues(alpha: 0.3),
                  gradient[1].withValues(alpha: 0.15),
                ],
              ),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: gradient[0].withValues(alpha: 0.3)),
            ),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: gradient),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: gradient[0].withValues(alpha: 0.4),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Icon(icon, color: Colors.white, size: 28),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: isDarkMode ? Colors.white : Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 13,
                          color: isDarkMode
                              ? Colors.white60
                              : Colors.grey.shade600,
                        ),
                      ),
                      if (sessionCount > 0) ...[
                        const SizedBox(height: 8),
                        Text(
                          "$sessionCount ${AppStrings.get('sessions')} • ${AppStrings.get('last')}: ${lastScore != null ? lastScore.toStringAsFixed(0) : '-'}",
                          style: TextStyle(
                            fontSize: 12,
                            color: gradient[0],
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  color: isDarkMode ? Colors.white38 : Colors.grey.shade400,
                  size: 18,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRecentSessionCard(bool isDarkMode) {
    final hasRecentSession = _mode1Count > 0 || _mode2Count > 0;

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const HistoryPage()),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: (isDarkMode ? Colors.white : Colors.black).withValues(
                alpha: 0.08,
              ),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: (isDarkMode ? Colors.white : Colors.black).withValues(
                  alpha: 0.1,
                ),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: AppTheme.primary.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    hasRecentSession
                        ? Icons.history_rounded
                        : Icons.play_circle_outline_rounded,
                    color: AppTheme.primary,
                    size: 26,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        hasRecentSession
                            ? AppStrings.get('see_all_history')
                            : AppStrings.get('no_history_yet'),
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: isDarkMode ? Colors.white : Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 7),
                      Text(
                        hasRecentSession
                            ? "${_mode1Count + _mode2Count} ${AppStrings.get('sessions_recorded')}"
                            : AppStrings.get('start_first_session'),
                        style: TextStyle(
                          fontSize: 13,
                          color: isDarkMode
                              ? Colors.white60
                              : Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  color: isDarkMode ? Colors.white38 : Colors.grey.shade400,
                  size: 18,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
