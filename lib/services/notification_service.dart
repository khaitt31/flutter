import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/material.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications =
  FlutterLocalNotificationsPlugin();

  // Android notification channel
  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    'high_importance_channel',
    'High Importance Notifications',
    description: 'This channel is used for important notifications.',
    importance: Importance.high,
    playSound: true,
  );

  // ─── INITIALIZE ───────────────────────────────────────────────────────────
  Future<void> initialize() async {
    // 1. Request permission
    await _requestPermission();

    // 2. Setup local notifications
    await _setupLocalNotifications();

    // 3. Handle foreground messages
    _handleForegroundMessages();

    // 4. Handle notification tap (app opened from notification)
    _handleNotificationTap();

    // 5. Handle notification when app is terminated
    await _handleTerminatedAppNotification();
  }

  // ─── REQUEST PERMISSION ───────────────────────────────────────────────────
  Future<void> _requestPermission() async {
    final settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );
    print('Notification permission: ${settings.authorizationStatus}');
  }

  // ─── SETUP LOCAL NOTIFICATIONS ────────────────────────────────────────────
  Future<void> _setupLocalNotifications() async {
    // Create Android notification channel
    await _localNotifications
        .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(_channel);

    // Initialize settings
    const androidSettings =
    AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _localNotifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        // Handle notification tap from local notification
        print('Local notification tapped: ${response.payload}');
      },
    );
  }

  // ─── FOREGROUND MESSAGES ──────────────────────────────────────────────────
  void _handleForegroundMessages() {
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print('Foreground message received: ${message.messageId}');
      _showLocalNotification(message);
    });
  }

  // ─── SHOW LOCAL NOTIFICATION ──────────────────────────────────────────────
  Future<void> _showLocalNotification(RemoteMessage message) async {
    final notification = message.notification;
    final android = message.notification?.android;

    if (notification == null) return;

    await _localNotifications.show(
      notification.hashCode,
      notification.title,
      notification.body,
      NotificationDetails(
        android: AndroidNotificationDetails(
          _channel.id,
          _channel.name,
          channelDescription: _channel.description,
          importance: Importance.high,
          priority: Priority.high,
          icon: android?.smallIcon ?? '@mipmap/ic_launcher',
          color: const Color(0xFF6C63FF),
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      payload: message.data.toString(),
    );
  }

  // ─── HANDLE NOTIFICATION TAP (background → opened) ────────────────────────
  void _handleNotificationTap() {
    // App opened from background via notification
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      print('Notification opened app from background: ${message.data}');
      // Navigate based on message.data if needed
    });
  }

  // ─── HANDLE TERMINATED APP ───────────────────────────────────────────────
  Future<void> _handleTerminatedAppNotification() async {
    final initialMessage = await _messaging.getInitialMessage();
    if (initialMessage != null) {
      print('App opened from terminated via notification: ${initialMessage.data}');
    }
  }

  // ─── GET FCM TOKEN ────────────────────────────────────────────────────────
  Future<String?> getFcmToken() async {
    return await _messaging.getToken();
  }

  // ─── LISTEN FOR TOKEN REFRESH ─────────────────────────────────────────────
  void listenForTokenRefresh(Function(String) onTokenRefresh) {
    _messaging.onTokenRefresh.listen(onTokenRefresh);
  }

  // ─── SUBSCRIBE TO TOPIC ───────────────────────────────────────────────────
  Future<void> subscribeToTopic(String topic) async {
    await _messaging.subscribeToTopic(topic);
    print('Subscribed to topic: $topic');
  }

  // ─── UNSUBSCRIBE FROM TOPIC ───────────────────────────────────────────────
  Future<void> unsubscribeFromTopic(String topic) async {
    await _messaging.unsubscribeFromTopic(topic);
  }
}