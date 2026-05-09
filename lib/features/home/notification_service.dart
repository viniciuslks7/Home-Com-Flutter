import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';

class NotificationService {
  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;

  Future<void> initNotifications() async {
    try {
      // Solicita permissão para receber notificações (especialmente para iOS)
      NotificationSettings settings = await _firebaseMessaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

      if (settings.authorizationStatus == AuthorizationStatus.authorized) {
        debugPrint('Usuário concedeu permissão para notificações.');
      } else {
        debugPrint('Usuário negou permissão para notificações.');
      }

      // Pega o token FCM para este dispositivo (vapidKey necessário para web)
      final fcmToken = await _firebaseMessaging.getToken(
        vapidKey: 'BMVJ-00dfLPq5HVxIBwrNegbjfwwfLAsNLOP-7MGtI5FaWuDqEzcFJ8tbtn8zuAMVFnZ625cDprF-Xkz1H6yOuM',
      );
      debugPrint('FCM Token: $fcmToken');

      // Configura os handlers de mensagens quando o app estiver em foreground
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        debugPrint('Recebeu uma mensagem em foreground!');
        if (message.notification != null) {
          debugPrint('Título: ${message.notification?.title}');
          debugPrint('Corpo: ${message.notification?.body}');
        }
      });

      // Quando o usuário clica na notificação e o app está em background
      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        debugPrint('Mensagem clicada!');
      });
    } catch (e) {
      debugPrint('Erro ao inicializar notificações (provavelmente web sem suporte ou permissão bloqueada): $e');
    }
  }
}

// Para tratar mensagens quando o app está terminado ou em background
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  debugPrint("Manuseando mensagem em background: ${message.messageId}");
}
