import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../di/di.dart';
import '../../data/services/auth_service.dart';
import '../../modules/new_acc_dashboard/controller/acc_bottom_bar_controller.dart';
import '../../routes/app_pages.dart';
import '../common_widgets/loader.dart';
import '../storage/prefs_key.dart';
import '../tracing/user_tracing.dart';
import '../tracing/user_tracing_screens_name.dart';

class DeepLink {
  static Future<void> handleDeepLinkRouting(
      {String? action, String fromScreen = "", dynamic controller}) async {
    String uri = "";
    if (action == null) {
      uri = box.read(PrefsKey.deepLinkUri) ?? "";
    } else {
      uri = action;
    }

    await box.remove(PrefsKey.deepLinkUri);
    // if (uri.startsWith("https://www.youtube.com/") ||
    //     uri.startsWith("https://webinar.zoho.")) {
    //   launchUrl(Uri.parse(uri), mode: LaunchMode.externalApplication);
    // }
    Uri initialUri = Uri.parse(uri);
    String path = initialUri.path;
    Map? query = initialUri.queryParameters;
    debugPrint("path: $path");
    debugPrint("query: $query");
    if (path == '/settings') {
      locator<UserTracing>()
          .trace("", ScreensTracing.settingsScreen.name, "DeepLink Tapped");
      Get.toNamed(Routes.SETTINGS);
    } else if (path == '/budget') {
      locator<UserTracing>()
          .trace("", ScreensTracing.budgetScreen.name, "DeepLink Tapped");
      if (Get.currentRoute == Routes.NEW_BOTTOM_BAR) {
        final controller = Get.find<AccBottomBarController>();
        controller.changeSelectedIndex(3);
      } else {
        locator<UserTracing>().trace(
            "", ScreensTracing.accDashboardScreen.name, "DeepLink Tapped");
        Get.offAllNamed(Routes.NEW_BOTTOM_BAR, parameters: {"tabIndex": "3"});
      }
    } else if (path == '/transactions') {
      locator<UserTracing>()
          .trace("", ScreensTracing.transactionScreen.name, "DeepLink Tapped");
      if (Get.currentRoute == Routes.NEW_BOTTOM_BAR) {
        final controller = Get.find<AccBottomBarController>();
        controller.changeSelectedIndex(0);
      } else {
        locator<UserTracing>().trace(
            "", ScreensTracing.accDashboardScreen.name, "DeepLink Tapped");
        Get.offAllNamed(Routes.NEW_BOTTOM_BAR, parameters: {"tabIndex": "0"});
      }
    } else if (path == '/account') {
      locator<UserTracing>()
          .trace("", ScreensTracing.accountScreen.name, "DeepLink Tapped");
      if (Get.currentRoute == Routes.NEW_BOTTOM_BAR) {
        final controller = Get.find<AccBottomBarController>();
        controller.changeSelectedIndex(4);
      } else {
        locator<UserTracing>().trace(
            "", ScreensTracing.accDashboardScreen.name, "DeepLink Tapped");
        Get.offAllNamed(Routes.NEW_BOTTOM_BAR, parameters: {"tabIndex": "4"});
      }
    } else if (path == '/stats') {
      locator<UserTracing>()
          .trace("", ScreensTracing.statsScreen.name, "DeepLink Tapped");
      if (Get.currentRoute == Routes.NEW_BOTTOM_BAR) {
        final controller = Get.find<AccBottomBarController>();
        controller.changeSelectedIndex(1);
      } else {
        locator<UserTracing>().trace(
            "", ScreensTracing.accDashboardScreen.name, "DeepLink Tapped");
        Get.offAllNamed(Routes.NEW_BOTTOM_BAR, parameters: {"tabIndex": "1"});
      }
    } else if (path == "/accounting") {
      String accountingTabIndex(String tab) {
        switch (tab) {
          case "dashboard":
            return "0";
          case "transaction":
            return "1";
          case "stats":
            return "2";
          case "accounts":
            return "3";
          default:
            return "0";
        }
      }

      String transactionTabIndex(String tab) {
        switch (tab) {
          case "budget":
            return "1";
          case "suspense":
            return "3";
          default:
            return "0";
        }
      }

      String statsTabIndex(String tab) {
        switch (tab) {
          case "expenses":
            return "0";
          case "income":
            return "1";
          default:
            return "0";
        }
      }

      Map<String, String>? parameters = {
        "tabIndex": "5",
        if (query.containsKey("accountingTabIndex"))
          "accountingTabIndex": accountingTabIndex(query["accountingTabIndex"]),
        if (query.containsKey("transactionTabIndex"))
          "transactionTabIndex":
              transactionTabIndex(query["transactionTabIndex"]),
        if (query.containsKey("statsTabIndex"))
          "statsTabIndex": statsTabIndex(query["statsTabIndex"]),
        if (query.containsKey("id")) "id": query["id"],
      };
      Get.offAllNamed(Routes.BOTTOM_BAR, parameters: parameters);
    } else if (path == "/congratulations") {
      locator<UserTracing>()
          .trace("", ScreensTracing.congratulationScreen, "DeepLink Tapped");
      String? loanId = query["loanId"];
      Get.toNamed(Routes.CONGRATULATIONS, parameters: {"loanId": loanId ?? ""});
    } else if (path == "/loan") {
      locator<UserTracing>()
          .trace("", ScreensTracing.loanScreen, "DeepLink Tapped");
      Get.offAllNamed(Routes.BOTTOM_BAR, parameters: {
        "tabIndex": "1",
        if (query.containsKey("loanTabIndex"))
          "loanTabIndex": query["loanTabIndex"],
      });
    } else if (path == "/home") {
      locator<UserTracing>()
          .trace("", ScreensTracing.accDashboardScreen.name, "DeepLink Tapped");
      Get.offAllNamed(Routes.BOTTOM_BAR, parameters: {"tabIndex": "0"});
    } else if (path == "/trading") {
      locator<UserTracing>()
          .trace("", ScreensTracing.tradingScreen, "DeepLink Tapped");
      Get.offAllNamed(Routes.TRADING_SCREEN, parameters: {
        if (query.containsKey("tradingTabIndex"))
          "tradingTabIndex": query["tradingTabIndex"],
      });
    } else if (path == "/insurance") {
      locator<UserTracing>()
          .trace("", ScreensTracing.insuranceScreen, "DeepLink Tapped");
      Get.offAllNamed(Routes.BOTTOM_BAR, parameters: {"tabIndex": "4"});
    } else if (path == "/connect_broker") {
      locator<UserTracing>()
          .trace("", ScreensTracing.addBrokerScreen.name, "DeepLink Tapped");
      Get.toNamed(Routes.CONNECT_BROKER, parameters: {
        if (query.containsKey("broker")) "broker": query["broker"],
        if (query.containsKey("url")) "url": query["url"],
        if (query.containsKey("direction")) "direction": query["direction"],
      });
    } else if (path == "/portfolio") {
      locator<UserTracing>()
          .trace("", ScreensTracing.portfolioDetailScreen, "DeepLink Tapped");
      Get.toNamed(Routes.PORTFOLIO_DETAILS_SCREEN,
          parameters: {"broker": query["broker"]});
    } else if (path == "/add_loan") {
      locator<UserTracing>()
          .trace("", ScreensTracing.addLoanScreen, "DeepLink Tapped");
      Get.offAllNamed(Routes.BOTTOM_BAR, parameters: {
        "tabIndex": "1",
        "addLoan": "true",
      });
    } else if (path == "/utilities") {
      locator<UserTracing>()
          .trace("", ScreensTracing.utilitiesScreen, "DeepLink Tapped");
      Get.toNamed(Routes.UTILITIES);
    } else if (path == "/chat") {
      locator<UserTracing>()
          .trace("", ScreensTracing.chatBotScreen.name, "DeepLink Tapped");
      Get.toNamed(Routes.CHAT_BOT_VIEW);
    } else if (path == "/add_account") {
      locator<UserTracing>()
          .trace("", ScreensTracing.addAccountScreen, "DeepLink Tapped");
      Get.toNamed(Routes.ADD_ACCOUNT_VIEW);
    } else if (path == "/add_budget") {
      locator<UserTracing>()
          .trace("", ScreensTracing.addBudgetScreen, "DeepLink Tapped");
      Get.toNamed(Routes.ADD_BUDGET_VIEW);
    } else if (path == "/personal_loan_screen") {
      locator<UserTracing>()
          .trace("", ScreensTracing.personalLoanScreen, "DeepLink Tapped");
      Get.toNamed(Routes.PERSONAL_LOAN_SCREEN);
    } else if (path == "/auth/google/callback") {
      if (query.containsKey("code")) {
        if (Platform.isIOS) {
          customLoader.stopLoader();
        }
        AuthService.getEmailConsent(data: {"code": query["code"] ?? ""});
      }
    } else if (path == "/sign_up") {
      var token = box.read(PrefsKey.userToken);
      if (token != "" && token != null) {
        // Get.offAllNamed(Routes.BOTTOM_BAR);
        if (query.isNotEmpty && query.containsKey("referrer")) {
          box.write(PrefsKey.referredBy, query["referrer"]);
        }
      } else {
        if (query.isNotEmpty && query.containsKey("referrer")) {
          box.write(PrefsKey.referredBy, query["referrer"]);
        }
        // Get.offAllNamed(Routes.SPLASH);
      }
    } else if (path == "/provider/aliceblue/login") {
      locator<UserTracing>().trace(ScreensTracing.aliceBlueScreen,
          ScreensTracing.aliceBlueScreen, "deep_link");
      Get.toNamed(Routes.ALICEBLUE_CONNECTION,
          parameters: query.isNotEmpty
              ? {
                  "authCode": query["authCode"] ?? "",
                  if (query.containsKey("userId"))
                    "userId": query["userId"] ?? "",
                }
              : null);
    }
  }
}
