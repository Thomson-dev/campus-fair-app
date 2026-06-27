import 'dart:convert';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import '../core/colors.dart';
import 'api_service.dart';

// Must be top-level — called when app is terminated/backgrounded
@pragma('vm:entry-point')
Future<void> fcmBackgroundHandler(RemoteMessage _) async {}

// Android high-importance channel (created once on first launch)
const _channel = AndroidNotificationChannel(
  'campus_fair_alerts',
  'Campus Fair Alerts',
  description: 'Order updates, vendor saves, and announcements.',
  importance: Importance.high,
);

final _localNotifications = FlutterLocalNotificationsPlugin();

class NotificationService extends GetxService {
  final _fcm = FirebaseMessaging.instance;

  Future<NotificationService> init() async {
    // Request OS permission
    final settings = await _fcm.requestPermission(
      alert: true, badge: true, sound: true, provisional: false,
    );
    if (settings.authorizationStatus == AuthorizationStatus.denied) return this;

    // Create the Android channel so notifications appear in the tray
    await _localNotifications
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(_channel);

    // Initialise flutter_local_notifications
    const initSettings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(),
    );
    await _localNotifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (details) {
        if (details.payload == null) return;
        try {
          final data = (jsonDecode(details.payload!) as Map).cast<String, dynamic>();
          _route(data);
        } catch (_) {}
      },
    );

    // Stop FCM from showing its own (silent) foreground heads-up on Android
    await _fcm.setForegroundNotificationPresentationOptions(
      alert: false, badge: false, sound: false,
    );

    FirebaseMessaging.onMessage.listen(_onForeground);
    FirebaseMessaging.onMessageOpenedApp.listen(_onTap);

    final initial = await _fcm.getInitialMessage();
    if (initial != null) _onTap(initial);

    await registerToken();
    _fcm.onTokenRefresh.listen(_sendTokenToBackend);

    return this;
  }

  Future<void> registerToken() async {
    try {
      final token = await _fcm.getToken();
      // ignore: avoid_print
      print('[FCM] device token: $token');
      if (token != null) await _sendTokenToBackend(token);
    } catch (_) {}
  }

  Future<void> _sendTokenToBackend(String token) async {
    try {
      await Get.find<ApiService>().post('/auth/fcm-token', {'fcmToken': token});
    } catch (_) {}
  }

  // Android won't auto-show a banner in foreground — show it ourselves
  void _onForeground(RemoteMessage msg) {
    final title = msg.notification?.title ?? 'Campus Fair';
    final body  = msg.notification?.body  ?? '';

    _localNotifications.show(
      msg.hashCode,
      title,
      body,
      NotificationDetails(
        android: AndroidNotificationDetails(
          _channel.id,
          _channel.name,
          channelDescription: _channel.description,
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
          color: AppColors.orange,
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentSound: true,
        ),
      ),
      payload: jsonEncode(msg.data),
    );
  }

  void _onTap(RemoteMessage msg) => _route(msg.data);

  void _route(Map<String, dynamic> data) {
    if (data['type'] == 'announcement') {
      pendingAnnouncement.value = data.cast<String, String>();
    } else {
      pendingOrderId.value = data['orderId'] as String? ?? '';
    }
  }

  final pendingOrderId = ''.obs;
  final pendingAnnouncement = Rxn<Map<String, String>>();
}
