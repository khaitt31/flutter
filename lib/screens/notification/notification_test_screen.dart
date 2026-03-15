import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import '../../models/user_model.dart';
import '../../services/notification_service.dart';

class NotificationTestScreen extends StatefulWidget {
  final UserModel? user;
  const NotificationTestScreen({super.key, this.user});

  @override
  State<NotificationTestScreen> createState() => _NotificationTestScreenState();
}

class _NotificationTestScreenState extends State<NotificationTestScreen> {
  String _fcmToken = '';
  bool _isLoadingToken = true;
  final List<_NotificationLog> _receivedNotifications = [];

  @override
  void initState() {
    super.initState();
    _loadFcmToken();
    _listenForNotifications();
  }

  Future<void> _loadFcmToken() async {
    final token = await NotificationService().getFcmToken();
    if (mounted) {
      setState(() {
        _fcmToken = token ?? 'Không thể lấy token';
        _isLoadingToken = false;
      });
    }
  }

  void _listenForNotifications() {
    // Listen for foreground notifications
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      if (mounted) {
        setState(() {
          _receivedNotifications.insert(
            0,
            _NotificationLog(
              title: message.notification?.title ?? '(Không có tiêu đề)',
              body: message.notification?.body ?? '(Không có nội dung)',
              data: message.data.toString(),
              time: DateTime.now(),
              source: 'Foreground',
            ),
          );
        });
      }
    });
  }

  void _copyToken() {
    Clipboard.setData(ClipboardData(text: _fcmToken));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Đã sao chép FCM token!'),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _subscribeToTopic() async {
    await NotificationService().subscribeToTopic('all_users');
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Đã đăng ký topic "all_users"'),
          backgroundColor: Colors.green.shade600,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: const Text('Push Notification',
            style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ─── FCM Token Card ───────────────────────────────────────────
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 2)),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.key_rounded, color: theme.colorScheme.primary),
                      const SizedBox(width: 8),
                      Text(
                        'FCM Token của bạn',
                        style: theme.textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _isLoadingToken
                      ? const Center(child: CircularProgressIndicator())
                      : Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _fcmToken,
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey.shade700,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.copy_rounded, size: 18),
                      label: const Text('Sao chép Token'),
                      onPressed: _isLoadingToken ? null : _copyToken,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // ─── FCM Info Card ────────────────────────────────────────────
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.orange.shade50,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.orange.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.info_outline, color: Colors.orange.shade700),
                      const SizedBox(width: 8),
                      Text(
                        'Cách gửi push notification',
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.orange.shade800),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '1. Sao chép FCM Token ở trên\n'
                        '2. Vào Firebase Console → Cloud Messaging\n'
                        '3. Nhấn "Send your first message"\n'
                        '4. Nhập tiêu đề và nội dung\n'
                        '5. Chọn "Send test message"\n'
                        '6. Dán FCM Token và gửi\n\n'
                        'Hoặc dùng topic "all_users" để gửi cho tất cả.',
                    style: TextStyle(
                        fontSize: 13,
                        color: Colors.orange.shade800,
                        height: 1.6),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // ─── Topic Subscribe ──────────────────────────────────────────
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.group_add_outlined),
                label: const Text('Đăng ký Topic "all_users"',
                    style:
                    TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                onPressed: _subscribeToTopic,
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.colorScheme.primary,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 24),

            // ─── Received Notifications ───────────────────────────────────
            Text(
              'Notifications nhận được (${_receivedNotifications.length})',
              style: theme.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            if (_receivedNotifications.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 40),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    Icon(Icons.notifications_none_rounded,
                        size: 48, color: Colors.grey.shade300),
                    const SizedBox(height: 8),
                    Text(
                      'Chưa nhận được notification nào',
                      style: TextStyle(color: Colors.grey.shade400),
                    ),
                  ],
                ),
              )
            else
              ..._receivedNotifications.map(
                    (notif) => _NotificationCard(notification: notif),
              ),
          ],
        ),
      ),
    );
  }
}

class _NotificationLog {
  final String title;
  final String body;
  final String data;
  final DateTime time;
  final String source;

  _NotificationLog({
    required this.title,
    required this.body,
    required this.data,
    required this.time,
    required this.source,
  });
}

class _NotificationCard extends StatelessWidget {
  final _NotificationLog notification;
  const _NotificationCard({required this.notification});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 2)),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.green.shade50,
              borderRadius: BorderRadius.circular(10),
            ),
            child:
            Icon(Icons.notifications_active, color: Colors.green.shade600),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        notification.title,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        notification.source,
                        style: TextStyle(
                            fontSize: 10, color: Colors.blue.shade700),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(notification.body,
                    style: TextStyle(color: Colors.grey.shade600)),
                const SizedBox(height: 4),
                Text(
                  '${notification.time.hour}:${notification.time.minute.toString().padLeft(2, '0')}',
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade400),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}