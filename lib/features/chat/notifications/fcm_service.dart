import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/material.dart';

class FCMService {
  static final FCMService _instance = FCMService._internal();
  factory FCMService() => _instance;
  FCMService._internal();

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotificationsPlugin =
  FlutterLocalNotificationsPlugin();

  /// Initialisation du service FCM
  Future<void> init() async {
    // Demander la permission de recevoir des notifications
    NotificationSettings settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      debugPrint('Notifications autorisées');
    } else {
      debugPrint('Notifications refusées');
    }

    // Initialisation des notifications locales
    const AndroidInitializationSettings androidSettings =
    AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initSettings = InitializationSettings(
      android: androidSettings,
      iOS: null,
      macOS: null,
    );

    await _localNotificationsPlugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (details) {
        // Ici tu peux gérer le clic sur la notification
        debugPrint('Notification cliquée: ${details.payload}');
      },
    );

    // Gérer les notifications reçues lorsque l'app est en foreground
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      _showNotification(message);
    });
  }

  /// Affiche une notification locale
  Future<void> _showNotification(RemoteMessage message) async {
    RemoteNotification? notification = message.notification;
    AndroidNotification? android = message.notification?.android;

    if (notification != null && android != null) {
      const AndroidNotificationDetails androidDetails =
      AndroidNotificationDetails(
        'blood_bank_channel', // ID du canal
        'Blood Bank Notifications', // Nom du canal
        channelDescription: 'Notifications pour Blood Bank BF',
        importance: Importance.max,
        priority: Priority.high,
      );

      const NotificationDetails platformDetails =
      NotificationDetails(android: androidDetails);

      await _localNotificationsPlugin.show(
        notification.hashCode,
        notification.title,
        notification.body,
        platformDetails,
        payload: 'Blood Bank Notification',
      );
    }
  }

  /// Récupérer le token FCM actuel pour cet utilisateur
  Future<String?> getDeviceToken() async {
    return await _messaging.getToken();
  }
}
