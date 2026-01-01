import 'dart:ui';
import 'package:flutter/material.dart';
import '../../data/services/api_service.dart';
import '../../data/models/notification_model.dart';
import '../../core/app_strings.dart';
import '../themes/app_theme.dart';
import 'package:shimmer/shimmer.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  final ApiService _apiService = ApiService();
  List<NotificationModel> _notifications = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  Future<void> _loadNotifications() async {
    try {
      final data = await _apiService.getNotifications();
      setState(() {
        _notifications = data
            .map((json) => NotificationModel.fromJson(json))
            .toList();
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      debugPrint('Error loading notifications: $e');
    }
  }

  Future<void> _markAsRead(int id) async {
    // Optimistic update
    setState(() {
      final index = _notifications.indexWhere((n) => n.id == id);
      if (index != -1) {
        _notifications[index] = NotificationModel(
          id: _notifications[index].id,
          type: _notifications[index].type,
          title: _notifications[index].title,
          message: _notifications[index].message,
          icon: _notifications[index].icon,
          isRead: true,
          createdAt: _notifications[index].createdAt,
          metadata: _notifications[index].metadata,
        );
      }
    });
    // Background call
    await _apiService.markNotificationAsRead(id);
  }

  Future<void> _deleteNotification(int id) async {
    // Optimistic remove
    final removed = _notifications.firstWhere((n) => n.id == id);
    setState(() {
      _notifications.removeWhere((n) => n.id == id);
    });

    try {
      await _apiService.deleteNotification(id);
    } catch (e) {
      // Revert if failed (optional, usually delete is safe to fail silently in UI)
      if (mounted) {
        setState(() {
          _notifications.add(removed);
          _notifications.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(AppStrings.get('notifications')),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          if (_notifications.any((n) => !n.isRead))
            TextButton(
              onPressed: () async {
                setState(() {
                  // Optimistic mark all
                  _notifications = _notifications
                      .map(
                        (n) => NotificationModel(
                          id: n.id,
                          type: n.type,
                          title: n.title,
                          message: n.message,
                          icon: n.icon,
                          isRead: true,
                          createdAt: n.createdAt,
                          metadata: n.metadata,
                        ),
                      )
                      .toList();
                });
                await _apiService.markAllNotificationsAsRead();
              },
              child: Text(
                AppStrings.get('mark_all_read'),
                style: const TextStyle(
                  color: AppTheme.secondary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
      ),
      body: Stack(
        children: [
          // Background
          Container(
            decoration: BoxDecoration(
              gradient: isDarkMode
                  ? const LinearGradient(
                      colors: [AppTheme.backgroundDark, AppTheme.deepTeal],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    )
                  : const LinearGradient(
                      colors: [Color(0xFFF0F4F8), Colors.white],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
            ),
          ),

          // Content
          SafeArea(
            child: _isLoading
                ? _buildShimmerList(isDarkMode)
                : _notifications.isEmpty
                ? _buildEmptyState(isDarkMode)
                : RefreshIndicator(
                    onRefresh: _loadNotifications,
                    child: ListView.separated(
                      padding: const EdgeInsets.all(20),
                      itemCount: _notifications.length,
                      separatorBuilder: (c, i) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        return _buildNotificationCard(
                          _notifications[index],
                          isDarkMode,
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationCard(NotificationModel notif, bool isDarkMode) {
    return Dismissible(
      key: Key('notif_${notif.id}'),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => _deleteNotification(notif.id),
      background: Container(
        decoration: BoxDecoration(
          color: Colors.red.withOpacity(0.8),
          borderRadius: BorderRadius.circular(16),
        ),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete_outline, color: Colors.white, size: 28),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            decoration: BoxDecoration(
              color: isDarkMode
                  ? (notif.isRead
                        ? Colors.white.withOpacity(0.05)
                        : AppTheme.primary.withOpacity(0.2))
                  : (notif.isRead ? Colors.white : Colors.white),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isDarkMode
                    ? Colors.white.withOpacity(notif.isRead ? 0.05 : 0.2)
                    : Colors.grey.withOpacity(0.1),
              ),
              boxShadow: notif.isRead
                  ? []
                  : [
                      BoxShadow(
                        color: isDarkMode
                            ? Colors.black26
                            : Colors.grey.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => _markAsRead(notif.id),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Icon
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: notif.isRead
                              ? Colors.grey.withOpacity(0.1)
                              : AppTheme.secondary.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            notif.icon ?? (notif.type == 'alert' ? '⚠️' : '🔔'),
                            style: const TextStyle(fontSize: 20),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),

                      // Text
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    notif.title,
                                    style: TextStyle(
                                      fontWeight: notif.isRead
                                          ? FontWeight.normal
                                          : FontWeight.bold,
                                      fontSize: 16,
                                      color: isDarkMode
                                          ? Colors.white
                                          : Colors.black87,
                                    ),
                                  ),
                                ),
                                if (!notif.isRead)
                                  Container(
                                    width: 8,
                                    height: 8,
                                    decoration: const BoxDecoration(
                                      color: AppTheme.secondary,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              notif.message,
                              style: TextStyle(
                                fontSize: 14,
                                color: isDarkMode
                                    ? Colors.white70
                                    : Colors.black54,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _formatTime(notif.createdAt),
                              style: TextStyle(
                                fontSize: 12,
                                color: isDarkMode
                                    ? Colors.white30
                                    : Colors.black38,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(bool isDarkMode) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: isDarkMode
                  ? Colors.white.withOpacity(0.05)
                  : Colors.grey.shade100,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.notifications_off_outlined,
              size: 60,
              color: isDarkMode ? Colors.white24 : Colors.grey.shade300,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            AppStrings.get('no_notifications'),
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: isDarkMode ? Colors.white : Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            AppStrings.get('notifications_desc'),
            style: TextStyle(
              fontSize: 14,
              color: isDarkMode ? Colors.white54 : Colors.grey.shade500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShimmerList(bool isDarkMode) {
    return ListView.separated(
      padding: const EdgeInsets.all(20),
      itemCount: 5,
      separatorBuilder: (c, i) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        return Shimmer.fromColors(
          baseColor: isDarkMode ? Colors.white10 : Colors.grey.shade300,
          highlightColor: isDarkMode ? Colors.white24 : Colors.grey.shade100,
          child: Container(
            height: 100,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        );
      },
    );
  }

  String _formatTime(DateTime time) {
    final diff = DateTime.now().difference(time);
    if (diff.inMinutes < 1) {
      return AppStrings.get('just_now');
    } else if (diff.inMinutes < 60) {
      return '${diff.inMinutes} ${AppStrings.get('minutes_ago')}';
    } else if (diff.inHours < 24) {
      return '${diff.inHours} ${AppStrings.get('hours_ago')}';
    } else {
      return '${diff.inDays} ${AppStrings.get('days_ago')}';
    }
  }
}
