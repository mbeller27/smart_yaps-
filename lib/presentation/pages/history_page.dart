import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:smart_yaps/data/models/session_model.dart';
import 'package:smart_yaps/data/services/api_service.dart';
import 'package:intl/intl.dart';
import '../themes/app_theme.dart';
import '../../core/app_strings.dart';
import 'dart:async';
import 'package:smart_yaps/data/services/notification_service.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  final ApiService _apiService = ApiService();
  // Use lightweight list instead of full SessionModel
  late Future<List<Map<String, dynamic>>> _historyFuture;
  StreamSubscription? _notifSubscription;

  // Filter state: 'all', 'mode1', 'mode2'
  String _selectedFilter = 'all';

  @override
  void initState() {
    super.initState();
    _historyFuture = _apiService.getHistoryList();

    // Subscribe to realtime notifications to auto-refresh history
    _notifSubscription = NotificationService().notificationStream.listen((
      data,
    ) {
      if (mounted) {
        // Check if the notification is about a completed analysis
        // Ideally checking 'type' or message content, but refreshing for any relevant notif is safer
        print("HistoryPage received realtime update, refreshing list...");
        _refreshHistory();

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(data['title'] ?? 'New data available'),
            backgroundColor: AppTheme.secondary,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    });

    // Auto-mark notifications as read when viewing history
    // This clears the sidebar badge
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _apiService.markAllNotificationsAsRead();
    });
  }

  @override
  void dispose() {
    _notifSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? AppTheme.backgroundDark : Colors.white;
    final cardColor = isDark ? AppTheme.backgroundDarkAlt : Colors.white;
    final textColor = isDark ? Colors.white : Colors.black87;
    final subtitleColor = isDark ? Colors.white70 : Colors.grey.shade600;
    final borderColor = isDark
        ? Colors.white.withValues(alpha: 0.1)
        : Colors.grey.shade200;

    // Badge colors (theme-aware)
    final greenBg = isDark
        ? Colors.green.withValues(alpha: 0.15)
        : Colors.green.shade50;
    final greenBorder = isDark
        ? Colors.green.withValues(alpha: 0.3)
        : Colors.green.shade200;
    final greenText = isDark ? Colors.green.shade300 : Colors.green.shade800;
    final blueBg = isDark
        ? Colors.blue.withValues(alpha: 0.15)
        : Colors.blue.shade50;
    final blueBorder = isDark
        ? Colors.blue.withValues(alpha: 0.3)
        : Colors.blue.shade200;
    final blueText = isDark ? Colors.blue.shade300 : Colors.blue.shade800;
    final orangeBg = isDark
        ? Colors.orange.withValues(alpha: 0.15)
        : Colors.orange.shade50;
    final orangeBorder = isDark
        ? Colors.orange.withValues(alpha: 0.3)
        : Colors.orange.shade200;
    final orangeText = isDark ? Colors.orange.shade300 : Colors.orange.shade800;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: Text(AppStrings.get('history_title')),
        backgroundColor: bgColor,
        elevation: 0,
        foregroundColor: textColor,
        centerTitle: true,
        scrolledUnderElevation: 2.0,
        surfaceTintColor: bgColor,
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Filter Chips
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: BoxDecoration(
                color: cardColor,
                border: Border(bottom: BorderSide(color: borderColor)),
              ),
              child: Row(
                children: [
                  _buildFilterChip(
                    'all',
                    AppStrings.get('filter_all'),
                    Icons.view_list,
                    isDark,
                  ),
                  const SizedBox(width: 8),
                  _buildFilterChip(
                    'mode1',
                    AppStrings.get('filter_voice'),
                    Icons.mic_none_outlined,
                    isDark,
                  ),
                  const SizedBox(width: 8),
                  _buildFilterChip(
                    'mode2',
                    AppStrings.get('filter_visual'),
                    Icons.videocam_outlined,
                    isDark,
                  ),
                ],
              ),
            ),

            // History List
            Expanded(
              child: RefreshIndicator(
                onRefresh: _refreshHistory,
                color: AppTheme.primary,
                backgroundColor: cardColor,
                child: FutureBuilder<List<Map<String, dynamic>>>(
                  future: _historyFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(
                        child: CircularProgressIndicator(
                          color: AppTheme.primary,
                        ),
                      );
                    } else if (snapshot.hasError) {
                      return LayoutBuilder(
                        builder: (context, constraints) => SingleChildScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          child: Container(
                            height: constraints.maxHeight,
                            alignment: Alignment.center,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(24),
                                  decoration: BoxDecoration(
                                    color: Colors.red.shade50,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.error_outline,
                                    color: Colors.redAccent,
                                    size: 48,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  '${AppStrings.get('failed_load_data')}\n${snapshot.error}',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(color: Colors.grey),
                                ),
                                const SizedBox(height: 24),
                                ElevatedButton.icon(
                                  onPressed: _refreshHistory,
                                  icon: const Icon(Icons.refresh),
                                  label: Text(AppStrings.get('try_again')),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.red.shade50,
                                    foregroundColor: Colors.redAccent,
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                      return LayoutBuilder(
                        builder: (context, constraints) =>
                            SingleChildScrollView(
                              physics: const AlwaysScrollableScrollPhysics(),
                              child: Container(
                                height: constraints.maxHeight,
                                alignment: Alignment.center,
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.history_toggle_off,
                                      color: Colors.grey.withOpacity(0.3),
                                      size: 80,
                                    ),
                                    const SizedBox(height: 16),
                                    Text(
                                      AppStrings.get('no_history'),
                                      style: TextStyle(
                                        color: Colors.grey,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      AppStrings.get('pull_refresh'),
                                      style: TextStyle(
                                        color: Colors.grey,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                      );
                    }

                    // Filter sessions based on selected mode
                    final allSessions = snapshot.data!;
                    final filteredSessions = _selectedFilter == 'all'
                        ? allSessions
                        : allSessions
                              .where((s) => s['mode'] == _selectedFilter)
                              .toList();

                    // Show empty state if filter results in no items
                    if (filteredSessions.isEmpty) {
                      return LayoutBuilder(
                        builder: (context, constraints) =>
                            SingleChildScrollView(
                              physics: const AlwaysScrollableScrollPhysics(),
                              child: Container(
                                height: constraints.maxHeight,
                                alignment: Alignment.center,
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.filter_list_off,
                                      color: Colors.grey.withOpacity(0.3),
                                      size: 64,
                                    ),
                                    const SizedBox(height: 16),
                                    Text(
                                      AppStrings.get('no_filter_sessions'),
                                      style: TextStyle(
                                        color: Colors.grey,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                      );
                    }

                    return ListView.builder(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 20,
                      ),
                      physics: const AlwaysScrollableScrollPhysics(),
                      itemCount: filteredSessions.length,
                      itemBuilder: (context, index) {
                        final session = filteredSessions[index];
                        return _buildFluentHistoryCard(
                          session,
                          cardColor,
                          textColor,
                          subtitleColor,
                          borderColor,
                          greenBg,
                          greenBorder,
                          greenText,
                          blueBg,
                          blueBorder,
                          blueText,
                          orangeBg,
                          orangeBorder,
                          orangeText,
                        );
                      },
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(
    String value,
    String label,
    IconData icon,
    bool isDark,
  ) {
    final isSelected = _selectedFilter == value;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedFilter = value;
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected
                ? AppTheme.softAmber
                : (isDark ? AppTheme.backgroundDarkAlt : Colors.grey.shade100),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 18,
                color: isSelected
                    ? Colors.white
                    : (isDark ? Colors.white70 : Colors.grey.shade600),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: isSelected
                        ? Colors.white
                        : (isDark ? Colors.white70 : Colors.grey.shade700),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _refreshHistory() async {
    setState(() {
      _historyFuture = _apiService.getHistoryList();
    });
    await _historyFuture;
  }

  Widget _buildFluentHistoryCard(
    Map<String, dynamic> session,
    Color cardColor,
    Color textColor,
    Color subtitleColor,
    Color borderColor,
    Color greenBg,
    Color greenBorder,
    Color greenText,
    Color blueBg,
    Color blueBorder,
    Color blueText,
    Color orangeBg,
    Color orangeBorder,
    Color orangeText,
  ) {
    final String mode = session['mode'] ?? '';

    // Safe datetime parsing with fallback
    DateTime createdAt;
    try {
      final createdAtStr = session['created_at'];
      if (createdAtStr == null) {
        createdAt = DateTime.now();
      } else if (createdAtStr is String) {
        createdAt = DateTime.parse(createdAtStr);
      } else if (createdAtStr is DateTime) {
        createdAt = createdAtStr;
      } else {
        createdAt = DateTime.now();
      }
    } catch (e) {
      print('Error parsing created_at: $e, value: ${session['created_at']}');
      createdAt = DateTime.now();
    }

    final double? overallScore = (session['overall_score'] as num?)?.toDouble();
    final int sessionId = session['id'] ?? 0;
    // stats is available for future use if needed in list view

    Color themeColor;
    IconData icon;
    String modeTitle;

    switch (mode) {
      case 'mode1':
        themeColor = AppTheme.secondary;
        icon = Icons.mic_none_outlined;
        modeTitle = AppStrings.get('voice_practice');
        break;
      case 'mode2':
      case 'mode3': // Setup backward compatibility just in case
        themeColor = AppTheme.primary;
        icon = Icons.videocam_outlined;
        modeTitle = AppStrings.get('visual_analysis');
        break;
      default:
        themeColor = Colors.grey;
        icon = Icons.circle;
        modeTitle = AppStrings.get('other_session');
    }

    final isDark = cardColor != Colors.white; // Simple heuristic for dark mode
    final iconColor = isDark ? Colors.white : Colors.white; // Solid icon color
    final iconBgColor = isDark ? AppTheme.deepTeal : themeColor;

    return GestureDetector(
      onTap: () => _loadAndShowDetail(
        sessionId,
        themeColor,
        modeTitle,
        cardColor,
        textColor,
        subtitleColor,
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
          border: Border.all(color: borderColor),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              // Icon Container (Solid Background)
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: iconBgColor,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Icon(icon, color: iconColor, size: 28),
              ),
              const SizedBox(width: 16),

              // Text Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      modeTitle,
                      style: TextStyle(
                        color: textColor,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      DateFormat('d MMM y • HH:mm').format(createdAt),
                      style: TextStyle(
                        color: subtitleColor,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    // Big Data Insight Badge
                    if (overallScore != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: overallScore > 80
                              ? greenBg
                              : (overallScore > 60 ? blueBg : orangeBg),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: overallScore > 80
                                ? greenBorder
                                : (overallScore > 60
                                      ? blueBorder
                                      : orangeBorder),
                            width: 0.5,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              overallScore > 80
                                  ? Icons.emoji_events
                                  : Icons.trending_up,
                              size: 12,
                              color: overallScore > 80 ? greenText : blueText,
                            ),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                overallScore > 90
                                    ? AppStrings.get('best_performance')
                                    : (overallScore > 75
                                          ? AppStrings.get('stable_performance')
                                          : AppStrings.get(
                                              'improve_consistency',
                                            )),
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: overallScore > 80
                                      ? greenText
                                      : blueText,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),

              // Score Badge
              if (overallScore != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: themeColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.star_rounded, color: themeColor, size: 16),
                      const SizedBox(width: 4),
                      Text(
                        overallScore.toStringAsFixed(0),
                        style: TextStyle(
                          color: themeColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// Lazy load session detail when user taps a card
  Future<void> _loadAndShowDetail(
    int sessionId,
    Color themeColor,
    String title,
    Color cardColor,
    Color textColor,
    Color subtitleColor,
  ) async {
    // Show loading indicator
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(color: Colors.deepPurpleAccent),
      ),
    );

    try {
      // Fetch full session detail
      final session = await _apiService.getSessionDetail(sessionId);

      // Resolve related notification (Mark as read explicitly)
      // This clears the "Unread" status for the result notification
      _apiService.resolveNotificationBySession(sessionId);

      if (!mounted) return;
      Navigator.pop(context); // Close loading

      _showSessionDetail(
        session,
        themeColor,
        title,
        cardColor,
        textColor,
        subtitleColor,
      );
    } catch (e) {
      if (!mounted) return;
      Navigator.pop(context); // Close loading
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${AppStrings.get('error_loading_detail')}: $e'),
        ),
      );
    }
  }

  void _showSessionDetail(
    SessionModel session,
    Color themeColor,
    String title,
    Color cardColor,
    Color textColor,
    Color subtitleColor,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.9,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (context, scrollController) {
          return Container(
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(32),
              ),
            ),
            child: Column(
              children: [
                const SizedBox(height: 12),
                // Drag Handle
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 12),

                // Expanded List
                Expanded(
                  child: ListView(
                    controller: scrollController,
                    padding: const EdgeInsets.all(24),
                    children: [
                      // Header Section
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  title,
                                  style: TextStyle(
                                    color: textColor,
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  DateFormat(
                                    'EEEE, d MMMM yyyy, HH:mm',
                                  ).format(session.createdAt),
                                  style: TextStyle(
                                    color: Colors.grey.shade600,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Row(
                            children: [
                              IconButton(
                                onPressed: () =>
                                    _handleDeleteSession(session.id),
                                icon: const Icon(
                                  Icons.delete_outline,
                                  color: AppTheme.error,
                                ),
                                tooltip: AppStrings.get('delete_session'),
                              ),
                              const SizedBox(width: 8),
                              if (session.overallScore != null)
                                Container(
                                  width: 60,
                                  height: 60,
                                  decoration: BoxDecoration(
                                    color: themeColor.withValues(alpha: 0.05),
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: themeColor.withValues(alpha: 0.2),
                                      width: 2,
                                    ),
                                  ),
                                  child: Center(
                                    child: Text(
                                      session.overallScore!.toStringAsFixed(0),
                                      style: TextStyle(
                                        color: themeColor,
                                        fontSize: 22,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),

                      const SizedBox(height: 32),

                      // Stats Grid
                      if (session.stats != null && session.stats!.isNotEmpty)
                        _buildStatsGrid(session.stats!, themeColor),

                      if (session.transcript != null) ...[
                        const SizedBox(height: 32),
                        _buildSectionTitle(
                          AppStrings.get('transcript'),
                          Icons.notes,
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade50,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.grey.shade200),
                          ),
                          child: Text(
                            session.transcript!,
                            style: const TextStyle(
                              color: Colors.black87,
                              height: 1.6,
                              fontSize: 15,
                            ),
                          ),
                        ),
                      ],

                      if (session.feedback != null) ...[
                        const SizedBox(height: 32),
                        _buildSectionTitle(
                          AppStrings.get('ai_analysis'),
                          Icons.auto_awesome,
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: themeColor.withValues(alpha: 0.05),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: themeColor.withValues(alpha: 0.15),
                            ),
                          ),
                          child: MarkdownBody(
                            data: session.feedback!,
                            styleSheet: MarkdownStyleSheet(
                              p: const TextStyle(
                                color: Colors.black87,
                                height: 1.6,
                                fontSize: 15,
                              ),
                              strong: const TextStyle(
                                fontWeight: FontWeight.w700,
                                color: Colors.black,
                              ),
                              h1: TextStyle(
                                color: themeColor,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                              h2: const TextStyle(
                                color: Colors.black87,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                              listBullet: TextStyle(color: themeColor),
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 40),

                      // Close Button
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () => Navigator.pop(context),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.grey.shade100,
                            foregroundColor: Colors.black87,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: Text(AppStrings.get('close')),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 18, color: Colors.grey.shade600),
        const SizedBox(width: 8),
        Text(
          title,
          style: TextStyle(
            color: Colors.grey.shade600,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.0,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildStatsGrid(Map<String, dynamic> stats, Color color) {
    final List<Widget> statItems = [];

    // Map stats to widgets
    if (stats.containsKey('filler_word_count')) {
      statItems.add(
        _buildStatItem(
          "Filler Words",
          "${stats['filler_word_count']}",
          Icons.graphic_eq,
          color,
        ),
      );
    }
    if (stats.containsKey('duration_seconds')) {
      final dur = stats['duration_seconds'];
      final val = dur is num ? "${dur.toStringAsFixed(0)}s" : "$dur";
      statItems.add(_buildStatItem("Duration", val, Icons.timer, color));
    }
    if (stats.containsKey('wpm')) {
      statItems.add(
        _buildStatItem(
          "Speed",
          "${stats['wpm'].toStringAsFixed(0)} WPM",
          Icons.speed,
          color,
        ),
      );
    }

    // Check for Face Detect Percentage (Mode 3)
    if (stats.containsKey('face_detected_percentage')) {
      final val = (stats['face_detected_percentage'] as num? ?? 0) * 100;
      statItems.add(
        _buildStatItem(
          "Face Detect",
          "${val.toStringAsFixed(0)}%",
          Icons.face_retouching_natural,
          color,
        ),
      );
    }

    if (statItems.isEmpty) return const SizedBox.shrink();

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      childAspectRatio: 2.2,
      children: statItems,
    );
  }

  Widget _buildStatItem(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    color: Colors.black87,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                Text(
                  label.toUpperCase(),
                  style: TextStyle(
                    color: Colors.grey.shade500,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handleDeleteSession(int sessionId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Hapus Sesi?"),
        content: const Text("Sesi ini akan dihapus secara permanen."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Batal"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppTheme.error),
            child: const Text("Hapus"),
          ),
        ],
      ),
    );

    if (confirm == true) {
      if (!mounted) return;
      try {
        // Show loading or just close?
        // Let's close details first to avoid stuck state if loading
        Navigator.pop(context); // Close details sheet

        await _apiService.deleteSession(sessionId);
        _refreshHistory(); // Refresh list

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Sesi berhasil dihapus"),
              backgroundColor: AppTheme.success,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("Gagal menghapus: $e"),
              backgroundColor: AppTheme.error,
            ),
          );
        }
      }
    }
  }
}
