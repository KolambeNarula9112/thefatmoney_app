import 'dart:convert';
import 'dart:io';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

import 'app/core/network/strings.dart';
import 'app/data/network/api_repo/auth_api/auth_api.dart';
import 'app/modules/loan/model/subscription_model.dart';
import 'app/modules/Notifications/controller/notification_controller.dart';
import 'app/routes/app_pages.dart';
import 'app/utils/deep_link/deep_link.dart';
import 'app/utils/storage/prefs_key.dart';
import 'app/utils/utils.dart';

@pragma('vm:entry-point')
void notificationTapBackground(
    NotificationResponse notificationResponse) async {
  if (notificationResponse.payload != null) {
    String token = await box.read(PrefsKey.userToken);

    if (token != "") {
      DeepLink.handleDeepLinkRouting(
          action: notificationResponse.payload ?? "",
          fromScreen: "notification");
    } else {
      await box.write(PrefsKey.deepLinkUri,
          (notificationResponse.payload ?? "").toString());
      Get.offAllNamed(Routes.SPLASH);
    }
  }
}

//service for handling FCM and local push notifications for ios and android
class FCMService {
  BuildContext? context = Get.key.currentContext;
  final FlutterLocalNotificationsPlugin notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  unsubscribeTopics(List<SubscriptionModel> subscriptions) async {
    FirebaseMessaging messaging = FirebaseMessaging.instance;
    subscriptions.forEach((s) async {
      try {
        await messaging.unsubscribeFromTopic(s.identifier ?? '');
      } catch (e) {
        print(e.toString());
      }
    });
  }

  subscribeToTopic(String topic) async {
    FirebaseMessaging messaging = FirebaseMessaging.instance;
    try {
      await messaging.subscribeToTopic(topic);
    } catch (e) {
      print(e.toString());
    }
  }

  fcmInit() async {
    FirebaseMessaging messaging = FirebaseMessaging.instance;
    if (!Platform.isAndroid) {
      //for apple and web need to request permissions.
      NotificationSettings settings = await messaging.requestPermission(
        alert: true,
        announcement: false,
        badge: true,
        carPlay: false,
        criticalAlert: false,
        provisional: true,
        sound: true,
      );
      print('User granted permission: ${settings.authorizationStatus}');
      // await FirebaseMessaging.instance.setAutoInitEnabled(true);
    } else {
      await messaging.requestPermission();
      // For apple platforms, ensure the APNS token is available before making any FCM plugin API calls
      final apnsToken = await FirebaseMessaging.instance.getAPNSToken();
      if (apnsToken != null) {
        // APNS token is available, make FCM plugin API requests...
      }
    }

    try {
      await messaging.subscribeToTopic(Strings.FCM_TOPIC_NAME);
    } catch (e) {
      print(e.toString());
    }

    messaging.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );

    //listening for foreground messages: works for all platforms
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      final String? title = message.notification?.title;
      final String? body = message.notification?.body;

      // Example: check for a specific title and body

      () async {
        handleRemoteMessage(message, isForeground: true);
      }();
    });

    await messaging.getInitialMessage().then((remoteMessage) {
      //if app in background (terminated) and clicked
      if (remoteMessage != null) {
        if (remoteMessage.data['deep_link'] != null) {
          handleAction(remoteMessage.data['deep_link'] ?? "");
        }
      }
    });

    FirebaseMessaging.onMessageOpenedApp.listen((remoteMessage) {
      //if app in background (paused state) and clicked

      final String? title = remoteMessage.notification?.title;
      final String? body = remoteMessage.notification?.body;

      if (remoteMessage.data['deep_link'] != null) {
        handleAction(remoteMessage.data['deep_link'] ?? "");
      }
    });

    // String? msgToken = await messaging.getToken();

    //on device token refresh
    messaging.onTokenRefresh.listen((fcmToken) async {
      debugPrint("fcmToken");
      String token = await box.read(PrefsKey.userToken);
      if (token != "") {
        bool isUpdated = await authServiceCall.updateUser(data: {
          "data": {
            "deviceToken": fcmToken,
          }
        });
        if (isUpdated) {
          print('DEVICE TOKEN UPDATED SUCCESSFULLY');
        } else {
          print('ERRROR WHILE UPDATING DEVICE TOKEN ON SERVER');
        }
      }
      // Note: This callback is fired at each app startup and whenever a new
      // token is generated.
    }).onError((err) {
      debugPrint("efdggb");
      // Error getting token.
    });
  }

  handleRemoteMessage(RemoteMessage message, {bool isForeground = false}) {
    RemoteNotification? notification = message.notification;
    // AndroidNotification? android = message.notification?.android;
    String? title = notification!.title;
    String? body = notification.body;
    String? imageUrl = message.data['image_url'];
    String? thumbnailUrl = message.data['thumbnail_url'];
    String? link = message.data['deep_link'];
    
    // Refresh notification list when a new notification arrives
    try {
      final notificationController = Get.find<NotificationController>();
      notificationController.refreshNotifications();
    } catch (e) {
      print('Error refreshing notifications: $e');
    }
    
    if (Platform.isAndroid && isForeground) {
      showNotification(
        id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
        title: title,
        body: body,
        image_url: imageUrl,
        action: link,
        thumbnailUrl: thumbnailUrl,
      );
    }
  }

  handleAction(String action) async {
    if (Get.currentRoute != Routes.SPLASH) {
      DeepLink.handleDeepLinkRouting(
          action: action, fromScreen: "notification");
    } else {
      await box.write(PrefsKey.deepLinkUri, action.toString());
      Get.offAllNamed(Routes.SPLASH);
    }
  }

  initNotifications() async {
    AndroidInitializationSettings androidInitializationSettings =
        const AndroidInitializationSettings("logo");

    var iosInitializationSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
      // onDidReceiveLocalNotification: onDidReceiveLocalNotification,
    );

    var initializationSettings = InitializationSettings(
      android: androidInitializationSettings,
      iOS: iosInitializationSettings,
    );
    await notificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (details) {
        //if app in foreground and clicked
        if (details.payload != null) {
          handleAction(details.payload ?? "");
        }
      },
      onDidReceiveBackgroundNotificationResponse: notificationTapBackground,
    );
  }

  onDidReceiveLocalNotification(
      int id, String? title, String? body, String? payload) async {
    showDialog(
      context: context!,
      builder: (BuildContext context) => CupertinoAlertDialog(
        title: Text(title!),
        content: Text(body!),
        actions: [
          CupertinoDialogAction(
            isDefaultAction: true,
            child: const Text('Ok'),
            onPressed: () async {
              // Navigator.of(context, rootNavigator: true).pop();
              // await Navigator.push(
              //   context,
              //   MaterialPageRoute(
              //     builder: (context) => SecondScreen(payload),
              //   ),
              // );
            },
          )
        ],
      ),
    );
  }

  Future<AndroidBitmap<Object>> getBitmap(
      {String? imageUrl, String? assetPath}) async {
    if (imageUrl != null) {
      http.Response response = await http.get(Uri.parse(imageUrl));
      AndroidBitmap<Object> androidBitmap =
          ByteArrayAndroidBitmap.fromBase64String(
              base64.encode(response.bodyBytes));
      return androidBitmap;
    } else {
      ByteData byteData = await rootBundle.load(assetPath!);
      Uint8List bytes = byteData.buffer.asUint8List();
      AndroidBitmap<Object> androidBitmap =
          ByteArrayAndroidBitmap.fromBase64String(base64.encode(bytes));
      return androidBitmap;
    }
  }

  notificationDetails({String? image_url, String? thumbnailUrl}) async {
    AndroidBitmap<Object>? bigImage =
        image_url != null ? await getBitmap(imageUrl: image_url) : null;
    AndroidBitmap<Object>? thumbnailImage =
        thumbnailUrl != null ? await getBitmap(imageUrl: thumbnailUrl) : null;

    AndroidNotificationDetails androidNotificationDetails =
        AndroidNotificationDetails(
      'channelId',
      'channelName',
      importance: Importance.max,
      largeIcon: thumbnailImage,
      styleInformation:
          bigImage != null ? BigPictureStyleInformation(bigImage) : null,
    );
    return NotificationDetails(
      android: androidNotificationDetails,
      iOS: const DarwinNotificationDetails(),
    );
  }

  Future showNotification(
      {int id = 0,
      String? title,
      String? body,
      String? image_url,
      String? action,
      String? payload,
      String? thumbnailUrl}) async {
    //GNotification.gShowNotification(title: title, body: body, payload: payload);
    return notificationsPlugin.show(
      id,
      title,
      body,
      await notificationDetails(
          image_url: image_url, thumbnailUrl: thumbnailUrl),
      payload: action,
    );
  }
}
