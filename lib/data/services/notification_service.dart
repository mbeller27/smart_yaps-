import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:pocketbase/pocketbase.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/constants.dart';

import 'dart:async';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();

  factory NotificationService() => _instance;

  NotificationService._internal();

  // Stream for app-wide events
  final _notificationStreamController =
      StreamController<Map<String, dynamic>>.broadcast();
  Stream<Map<String, dynamic>> get notificationStream =>
      _notificationStreamController.stream;

  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();
  PocketBase? _pb;
  bool _isSubscribed = false;

  Future<void> init() async {
    // 1. Setup Local Notifications
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    // Note: iOS settings omitted for now
    const InitializationSettings initializationSettings =
        InitializationSettings(android: initializationSettingsAndroid);

    await flutterLocalNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse details) {
        // Handle notification tap
      },
    );

    // Request permissions (Android 13+)
    await flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();

    await _initPocketBase();
  }

  Future<void> _initPocketBase() async {
    // Initialize PB client
    // Ensure we use the public URL if set, but PB is usually on 8090
    // If using ngrok, port 8090 might not be exposed on the same domain unless mapped.
    // For now we rely on Constants.pocketBaseUrl
    _pb = PocketBase(Constants.pocketBaseUrl);

    // Load token
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    final userId = prefs.getString('user_id');

    if (token != null && userId != null) {
      // We assume the token from Python is valid for PB
      _pb?.authStore.save(token, null);
      _subscribeToNotifications(userId);
    }
  }

  // Call this after successful login
  Future<void> paramsUpdate() async {
    await _initPocketBase();
  }

  void _subscribeToNotifications(String userId) {
    if (_isSubscribed) return;

    try {
      // Subscribe to 'notifications' collection
      // We filter by user_id to ensure we only alert for our own notifs
      // Note: This requires the collection to be publicly readable or the user to have read access
      _pb?.collection('notifications').subscribe('*', (e) {
        if (e.action == 'create') {
          final data = e.record?.data;
          // Check if this notification belongs to the current user
          if (data != null && data['user_id'] == userId) {
            showNotification(
              title: data['title'] ?? 'SmartYaps Notification',
              body:
                  data['message'] ?? data['content'] ?? 'You have a new update',
            );

            // Notify listeners (UI)
            _notificationStreamController.add(data);
          }
        }
      });
      _isSubscribed = true;
      print("Subscribed to Realtime Notifications service");
    } catch (e) {
      print("Realtime subscription error: $e");
    }
  }

  Future<void> showNotification({
    required String title,
    required String body,
  }) async {
    const AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
          'smartyaps_channel_id',
          'General Notifications',
          channelDescription: 'SmartYaps Alerts',
          importance: Importance.max,
          priority: Priority.high,
          showWhen: true,
        );
    const NotificationDetails platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
    );

    await flutterLocalNotificationsPlugin.show(
      DateTime.now().millisecond, // Unique ID
      title,
      body,
      platformChannelSpecifics,
    );
  }
}
