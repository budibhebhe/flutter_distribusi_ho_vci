import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:get/get.dart';
import 'package:vci_001_flutter/Page.dart';

class MyHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return super.createHttpClient(context)
      ..badCertificateCallback = (X509Certificate cert, String host, int port) => true;
  }
}

late FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  await Permission.notification.request();
  
  HttpOverrides.global = MyHttpOverrides();
  
  configureFirebaseMessaging();
  runApp(MyApp());
}

void configureFirebaseMessaging() {
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();
  const AndroidInitializationSettings initializationSettingsAndroid =
      AndroidInitializationSettings('launch_background');
  final InitializationSettings initializationSettings =
      InitializationSettings(android: initializationSettingsAndroid);
  flutterLocalNotificationsPlugin.initialize(initializationSettings);

  FirebaseMessaging.instance.getInitialMessage().then((RemoteMessage? message) {
    if (message != null) {
      handleNotification(message);
    }
  });

  FirebaseMessaging.onMessage.listen((RemoteMessage message) {
    showFlutterNotification(message);
  });

  FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
    handleNotification(message);
  });
}

void handleNotification(RemoteMessage message) {
  final String payload = message.data['route'] ?? '';

  if (payload.isNotEmpty) {
    if (payload == '/OtorisasiFaktur') {
      Get.offAllNamed('/OtorisasiFaktur');
    } else if (payload == '/NewOtorisasiList') {
      final String id_new = message.data['id_new'] ?? '';
      final String idtrans_new = message.data['idtrans_new'] ?? '';
      if (id_new.isNotEmpty && idtrans_new.isNotEmpty) {
        Get.offAllNamed(
          "/DetailDataOtorisasi",
          arguments: {
            'id': id_new,
            'idtrans': idtrans_new,
          },
        );
      } else {
        Get.offAllNamed('/SplashScreen');
      }
    } else if (payload == '/DetailDataPermintaanGoCorp') {
      final String id_gocorp = message.data['id_new'] ?? '';
      if (id_gocorp.isNotEmpty) {
        Get.offAllNamed(
          "/DetailDataPermintaanGoCorp",
          arguments: {
            'id': id_gocorp,
          }
        );
      } else {
        Get.offAllNamed('/SplashScreen');
      }
    }
  } else {
    showFlutterNotification(message);
  }
}


void showFlutterNotification(RemoteMessage message) {
  const AndroidNotificationDetails androidPlatformChannelSpecifics =
      AndroidNotificationDetails(
    'distribusi_ho_default_channel',
    'Distribusi HO Notifications',
    channelDescription: '....',
    largeIcon: DrawableResourceAndroidBitmap('drawable/icon'),
    priority: Priority.high,
    icon: 'mipmap/ic_launcher',
    playSound: true,
    importance: Importance.max,
    sound: RawResourceAndroidNotificationSound('notif'),
  );

  const NotificationDetails platformChannelSpecifics =
      NotificationDetails(android: androidPlatformChannelSpecifics);
  flutterLocalNotificationsPlugin.show(
    0,
    message.notification?.title ?? '',
    message.notification?.body ?? '',
    platformChannelSpecifics,
    payload: '',
  );
}

Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  handleNotification(message);
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      theme: ThemeData(
        primaryColor: Colors.white,
      ),
      getPages: RoutePages,
      initialRoute: '/SplashScreen',
    );
  }
}
