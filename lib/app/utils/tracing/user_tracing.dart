import 'dart:convert';

import 'package:fab_analytics/fab_analytics.dart';
import 'package:facebook_app_events/facebook_app_events.dart';
import 'package:firebase_analytics/firebase_analytics.dart';

import '../../data/models/users/user_model.dart';
import '../storage/prefs_key.dart';
import 'user_tracing_screens_name.dart';

class UserTracing {
  static final facebookAppEvents = FacebookAppEvents();
  List<String> stackOfScreens = [];
  
  static Future<void> logEvent({
    required String name,
    Map<String, Object>? parameters,
  }) async {
    try {
      await FirebaseAnalytics.instance.logEvent(
        name: name,
        parameters: parameters,
      );
      await facebookAppEvents.logEvent(
        name: name,
        parameters: parameters,
      );
    } catch (e) {
      print("Error logging event: $e");
    }
  }

  Future trace(String fromScreen, String toScreen, String action,
      {Map? params}) async {
    try {
      final fabAnalyticsPlugin = FabAnalytics();
      String previousScreen =
          stackOfScreens.isNotEmpty && fromScreen != ScreensTracing.splash.name
              ? stackOfScreens.last
              : fromScreen;
      fromScreen == "background" && toScreen != ScreensTracing.splash.name
          ? toScreen = previousScreen
          : toScreen = toScreen;
      if (action == "back_button" || action == "close") {
        toScreen = stackOfScreens[stackOfScreens.length - 2];
        previousScreen = stackOfScreens[stackOfScreens.length - 1];
        stackOfScreens.removeLast();
        stackOfScreens.removeLast();
      }

      if ((previousScreen == ScreensTracing.razorPayScreen.name ||
              previousScreen == ScreensTracing.digioEsignScreen.name) &&
          action == "minimize" &&
          toScreen == "background") {
      } else {
        if (toScreen != previousScreen && toScreen != "background") {
          stackOfScreens.add(toScreen);
        }
        var currentUserStr = box.read(PrefsKey.currentUser);
        dynamic currentUserJson = jsonDecode(currentUserStr);
        var currentUser = UserModel.fromJson(currentUserJson);
        await fabAnalyticsPlugin.trace(
          userId: currentUser.id,
          fromScreen: previousScreen,
          toScreen: toScreen,
          action: action,
          params: params,
        );

        await logEvent(name: "app_navigation", parameters: {
          "userId": currentUser.id ?? "",
          "fromScreen": previousScreen,
          "toScreen": toScreen,
          "action": action,
          "params": jsonEncode(params),
          "page_id": fromScreen,
        });
      }
    } catch (e) {
      throw Exception(e.toString());
    }
  }
}
