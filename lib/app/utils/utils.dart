import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:android_id/android_id.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:pagepilot/models/config_model.dart';
import 'package:pagepilot/models/styles_model.dart';
import 'package:pagepilot/pagepilot.dart';
import 'package:pagepilot/widgets/page_pilot_widgets.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:share_plus/share_plus.dart';
import 'package:thefatmoney/app/modules/accounting/controllers/new_transaction_controller.dart';
import 'package:thefatmoney/app/utils/common_widgets.dart';

import '../../main.dart';
import '../core/network/api_service.dart';
import '../data/models/users/user_model.dart';
import '../modules/Notifications/controller/notification_controller.dart';
import '../modules/accounting/controllers/accounting_controller.dart';
import '../modules/accounting/controllers/accounting_dash_board_controller.dart';
import '../modules/loan/controllers/loan_controller.dart';
import '../modules/trading/controllers/trading_controller.dart';
import '../modules/utilities/controllers/utility_controller.dart';
import '../theme/app_colors.dart';
import 'storage/prefs_key.dart';

class Utils {
  Future<String> getDeviceDetails() async {
    final DeviceInfoPlugin deviceInfoPlugin = DeviceInfoPlugin();
    const androidIdPlugin = AndroidId();
    try {
      if (Platform.isAndroid) {
        final deviceID = await androidIdPlugin.getId();
        return deviceID ?? "";
      } else if (Platform.isIOS) {
        final IosDeviceInfo build = await deviceInfoPlugin.iosInfo;
        final machine = build.identifierForVendor;
        return machine ?? "";
      } else {
        return "";
      }
    } on PlatformException {
      return "";
    } catch (e) {
      log(e.toString());
      return "";
    }
  }

  Future<Position> determinePosition(BuildContext context) async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();

    if (!serviceEnabled) {
      final shouldOpenSettings = await commonWidgets.showAlert(
        context,
        title: "Location Services Disabled",
        body:
            "Location services are turned off. Please enable them in your device settings to proceed.",
        onOKPressed: () => Navigator.of(context).pop(true),
      );

      if (shouldOpenSettings) {
        await Geolocator.openLocationSettings();
      }

      return Future.error('Location services are disabled.');
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return Future.error('Location permissions are denied');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      final shouldOpenSettings = await commonWidgets.showAlert(
        context,
        title: "Location Permission Required",
        body:
            "We need location permission to continue. Please enable it in app settings.",
        onOKPressed: () => Navigator.of(context).pop(true),
      );

      if (shouldOpenSettings) {
        await openAppSettings();
      }

      return Future.error('Location permissions are permanently denied');
    }

    // Get current position
    return await Geolocator.getCurrentPosition();
  }

  static String calculateTimePeriod(num selectedYearRange) {
    return selectedYearRange == 12
        ? "_1Y"
        : selectedYearRange == 6
            ? "_6M"
            : selectedYearRange == 3
                ? "_3M"
                : "_1M";
  }

  static String getMonthName(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    return months[month - 1];
  }

  static Future<void> loadAccountingHomeScreenData({bool force = false}) async {
    final AccountingDashboardController accountingDashboardController =
        Get.find<AccountingDashboardController>();

    final AccountingController accountingController =
        Get.find<AccountingController>();

    final NewTransactionController tController =
        Get.find<NewTransactionController>();
    final NotificationController notificationController =
        Get.find<NotificationController>();

    if (force) {
      accountingDashboardController.isLoading.value = true;
    }

    notificationController.getNotificationAPi(10);

    await accountingController.getCategories(quiet: true);

    await accountingDashboardController.getExpenseAndIncomeCategoryWise(
        force: force, accountingController: accountingController);

    await accountingDashboardController.getParentWiseSubcategory(
      accountingController: accountingController,
      force: force,
    );

    List<DateTime> dates =
        await accountingController.getSelectedGroupWiseDate();

    accountingDashboardController.checkCurrentMonth(accountingController);
    tController.getSettingsConfig();

    await accountingDashboardController.getWalletReport(
      dates,
      accountingController.selectedGroup.value,
      force: force,
      accountingController: accountingController,
    );

    await accountingController.getBudget(
        dates: dates,
        selectedGroup: accountingController.selectedGroup.value,
        force: force,
        controller: accountingDashboardController);

    await tController.getTransactionReport(dates,
        accountingController: accountingController, force: force);

    await tController.getSuspenseTransactionReport(dates,
        accountingController: accountingController, force: force);

    await tController.getIncomeTransactionReport(dates,
        accountingController: accountingController, force: force);

    await tController.getExpenseTransactionReport(dates,
        accountingController: accountingController, force: force);

    // accountingDashboardController.isMessageSyncing.value = false;
    // accountingDashboardController.isMessageSyncing.refresh();

    accountingDashboardController.isLoading.value = false;
  }

  static Future<void> loadLoanDashboardData({bool force = false}) async {
    final LoanController loanController = Get.find<LoanController>();
    loanController.getUserLoanDetails(force: force);
    await loanController.getLoanPlan(force: force);
  }

  static Future<void> loadTradingDashboardData({bool force = false}) async {
    final TradingController tradingController = Get.find<TradingController>();
    await tradingController.getUserPortFolioSummary(force: force);
    await tradingController.fetchAvailableBroker();
    await tradingController.getUserWatchList(force: force);
    await tradingController.getInstrumentTopGainer(offset: 0, force: force);
    await tradingController.getInstrumentTopLooser(offset: 0, force: force);
  }

  static Future<void> loadUtilityData({bool force = false}) async {
    UtilityController utilityController = Get.find<UtilityController>();
    await utilityController.getUtilityServiceType(force: force);
    await utilityController.getOperators(force: force);
    await utilityController.newServiceTypes(force: force);
  }

  static showLoggerFloater({required BuildContext context}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      PagePilot.showFloatingWidget(context,
          isVisible: true,
          position: "bottomleft",
          isDraggable: true, onTap: () {
        ApiService.alice.showInspector();
      },
          customWidget: Container(
            height: 40.h,
            width: 40.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: colors.buttonGradient1,
            ),
            child: Center(
              child: Icon(
                Icons.bug_report,
                size: 20,
                color: colors.white,
              ),
            ),
          ));
    });
  }

  static refferalCodeShare(String refCode) async {
    Share.share(
      "🌟 Empower your financial journey with \nThe FAT Money app! \n\nI've been using it to manage my investments and it's been a game changer! 🚀 It's intuitive, efficient, and designed with you in mind. I'm sure you'll find it invaluable! 💼\n\n👉 Use my referral code $refCode or click the link to join now and receive exclusive benefits! 💰\n\nhttps://deeplink.thefatmoney.com/sign_up?referrer=$refCode",
    );
  }

  static initPagePilot(Pagepilot pagepilotPlugin) async {
    //   Map keys = {
    //     '#dialog': keyDialog,
    //     '#tooltip': keyTooltip,
    //     '#beacon': keyBeacon,
    //     '#keyDashboardProfileIcon': keyDashboardProfileIcon,
    //     '#dashboardAccounting': keyDashboardAccounting,
    //     '#dashboardLoan': keyDashboardLoan,
    //     '#dashboardTrading': keyDashboardTrading,
    //     '#dashboardInsurance': keyDashboardInsurance,
    //     '#dashboardBanner': keyDashboardBanner,
    //     "#keyAccTransaction": keyAccTransaction,
    //     "#keyAccBudget": keyAccBudget,
    //     "#keyAccStats": keyAccStats,
    //     "#keyAccAccounts": keyAccAccounts,
    //     "#keyAccChatbot": keyAccChatbot,
    //     "#addAccountKey": addAccountKey,
    //     "#addTransactionKey": addTransactionKey,
    //     "#addBudgetKey": addBudgetKey,
    //     "#addCreditCard": addCreditCard,
    //     "#addBankAccount": addBankAccount,
    //     "#addStatsKey": addStatsKey
    //   };

    Config config = Config(
      credentials: {
        "applicationId": applicationId,
      },
      // keys: keys,
      styles: Styles(
          shadowColor: Colors.black, shadowOpacity: 0.5, textSkip: "Close"),
    );
    try {
      var currentUserStr = box.read(PrefsKey.currentUser);
      if (currentUserStr != null) {
        dynamic currentUserJson = jsonDecode(currentUserStr);
        UserModel user = UserModel.fromJson(currentUserJson);
        final langCode = Get.locale?.languageCode ?? 'en';
        pagepilotPlugin.setUserIdentifier(
            userId: user.id ?? "", tenantId: tenantId, language: langCode);
        await pagepilotPlugin.init(config); // initialize the library
        pagepilotPlugin.loadTour();
      } else {
        final langCode = Get.locale?.languageCode ?? 'en';
        pagepilotPlugin.setUserIdentifier(
            userId: "", tenantId: tenantId, language: langCode);
        await pagepilotPlugin.init(config); // initialize the library
        pagepilotPlugin.loadTour();
      }
    } on PlatformException {
      // Log exception and report studio@gameolive.com
    }
  }
}
